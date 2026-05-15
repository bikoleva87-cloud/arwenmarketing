#!/usr/bin/env bash
# YouTube Thumbnail Batch Generator — Arcads Nano Banana 2
# Edit the configuration section below, then run: bash generate-batch.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"

# ── Load .env ─────────────────────────────────────────────────────────────────
if [[ -f "$ROOT/.env" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ROOT/.env"
  set +a
fi

BASE="${ARCADS_BASE_URL:-https://external-api.arcads.ai}"

if [[ -n "${ARCADS_BASIC_AUTH:-}" ]] && [[ "$ARCADS_BASIC_AUTH" != *"your_base64"* ]]; then
  AUTH_HEADER="Authorization: $ARCADS_BASIC_AUTH"
elif [[ -n "${ARCADS_API_KEY:-}" ]] && [[ "$ARCADS_API_KEY" != "your_key_here" ]]; then
  AUTH_HEADER="Authorization: Basic $(printf '%s:' "$ARCADS_API_KEY" | base64)"
else
  echo "No valid Arcads credentials in .env" >&2
  exit 1
fi

# ── Configuration — EDIT THESE ───────────────────────────────────────────────
PRODUCT_ID="your-product-id-here"

REF_BASE="$ROOT/references/youtube thumbnail/your-creator-name"
COMMON_REFS=("01.jpg" "02.jpg" "03.jpg" "04.jpg" "05.jpg")

PROMPTS=(
  "PROMPT 1: Replace this with your actual thumbnail prompt."
  "PROMPT 2: Replace this with your second thumbnail prompt."
  "PROMPT 3: Replace this with your third thumbnail prompt."
)
# ── End configuration ─────────────────────────────────────────────────────────

TIMESTAMP="$(date +%Y%m%d-%H%M%S)"
OUT_DIR="$ROOT/logs/thumbnails-$TIMESTAMP"
mkdir -p "$OUT_DIR"

# ── Image preparation (upscale + convert) ────────────────────────────────────
prepare_image() {
  local input="$1"
  local output="$2"
  python3 - "$input" "$output" <<'PYEOF'
import sys
from PIL import Image

src, dst = sys.argv[1], sys.argv[2]
img = Image.open(src).convert("RGB")
w, h = img.size
long_side = max(w, h)
if long_side < 1080:
    scale = 1080 / long_side
    new_w, new_h = int(w * scale), int(h * scale)
    img = img.resize((new_w, new_h), Image.LANCZOS)
img.save(dst, "JPEG", quality=92)
PYEOF
}

# ── Upload a single file, return filePath ────────────────────────────────────
upload_file() {
  local file="$1"
  local mime="${2:-image/jpeg}"

  local presign
  presign="$(curl -sS -X POST \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "{\"fileType\":\"$mime\"}" \
    "$BASE/v1/file-upload/get-presigned-url")"

  local presigned_url file_path
  presigned_url="$(echo "$presign" | python3 -c "import sys,json; print(json.load(sys.stdin)['presignedUrl'])")"
  file_path="$(echo "$presign" | python3 -c "import sys,json; print(json.load(sys.stdin)['filePath'])")"

  curl -sS -X PUT -H "Content-Type: $mime" --data-binary "@$file" "$presigned_url" > /dev/null
  echo "$file_path"
}

# ── Poll asset until generated ────────────────────────────────────────────────
poll_asset() {
  local asset_id="$1"
  local elapsed=0
  local max=300
  while [[ $elapsed -lt $max ]]; do
    local resp status
    resp="$(curl -sS -H "$AUTH_HEADER" "$BASE/v1/assets/$asset_id")"
    status="$(echo "$resp" | python3 -c "import sys,json; print(json.load(sys.stdin).get('status',''))")"
    if [[ "$status" == "generated" ]]; then
      echo "$resp"
      return 0
    fi
    [[ "$status" == "failed" ]] && return 1
    sleep 5
    elapsed=$((elapsed + 5))
  done
  return 1
}

# ── Prepare common reference images ──────────────────────────────────────────
echo "Preparing reference images..."
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT

COMMON_FILE_PATHS=()
for ref in "${COMMON_REFS[@]}"; do
  src="$REF_BASE/$ref"
  if [[ ! -f "$src" ]]; then
    echo "Reference not found: $src" >&2
    exit 1
  fi
  prepared="$TMP_DIR/$(basename "$src" .jpg).prepared.jpg"
  prepare_image "$src" "$prepared"
  # Fresh upload per generation round (done per-prompt below)
  COMMON_FILE_PATHS+=("$prepared")
done

# ── Generate thumbnails ───────────────────────────────────────────────────────
echo "Generating ${#PROMPTS[@]} thumbnails..."

declare -A ASSET_IDS

for i in "${!PROMPTS[@]}"; do
  PROMPT="${PROMPTS[$i]}"
  LABEL="$(printf "thumb_%02d" "$((i+1))")"

  # Upload fresh references for this generation
  REF_PATHS=()
  for prepared in "${COMMON_FILE_PATHS[@]}"; do
    fp="$(upload_file "$prepared")"
    REF_PATHS+=("\"$fp\"")
  done
  REFS_JSON="[$(IFS=,; echo "${REF_PATHS[*]}")]"

  PAYLOAD="$(python3 -c "
import json, sys
print(json.dumps({
  'productId': '$PRODUCT_ID',
  'model': 'nano-banana-2',
  'aspectRatio': '16:9',
  'prompt': sys.argv[1],
  'referenceImages': json.loads(sys.argv[2])
}))" "$PROMPT" "$REFS_JSON")"

  RESP="$(curl -sS -X POST \
    -H "$AUTH_HEADER" \
    -H "Content-Type: application/json" \
    -d "$PAYLOAD" \
    "$BASE/V2/images/generate")"

  ASSET_ID="$(echo "$RESP" | python3 -c "import sys,json; print(json.load(sys.stdin).get('id',''))" 2>/dev/null || echo "")"

  if [[ -z "$ASSET_ID" ]]; then
    echo "[$LABEL] Failed to submit — response: $RESP" | tee -a "$OUT_DIR/errors.log"
    continue
  fi

  ASSET_IDS["$LABEL"]="$ASSET_ID"
  echo "[$LABEL] Submitted → asset $ASSET_ID"
  sleep 1
done

# ── Poll and download ─────────────────────────────────────────────────────────
echo ""
echo "Polling for results..."

for LABEL in "${!ASSET_IDS[@]}"; do
  ASSET_ID="${ASSET_IDS[$LABEL]}"
  echo "Polling $LABEL ($ASSET_ID)..."

  if result="$(poll_asset "$ASSET_ID")"; then
    url="$(echo "$result" | python3 -c "import sys,json; print(json.load(sys.stdin).get('url',''))")"
    if [[ -n "$url" ]]; then
      curl -sS -L -o "$OUT_DIR/$LABEL.png" "$url"
      echo "$result" > "$OUT_DIR/$LABEL.json"
      echo "[$LABEL] Downloaded → $OUT_DIR/$LABEL.png"
    else
      echo "[$LABEL] Generated but no URL in response" | tee -a "$OUT_DIR/errors.log"
    fi
  else
    # Retry once
    echo "[$LABEL] First attempt failed, retrying in 15s..."
    sleep 15
    if result="$(poll_asset "$ASSET_ID")"; then
      url="$(echo "$result" | python3 -c "import sys,json; print(json.load(sys.stdin).get('url',''))")"
      [[ -n "$url" ]] && curl -sS -L -o "$OUT_DIR/$LABEL.png" "$url"
      echo "[$LABEL] Retry succeeded → $OUT_DIR/$LABEL.png"
    else
      echo "[$LABEL] Failed after retry" | tee -a "$OUT_DIR/errors.log"
    fi
  fi
done

echo ""
echo "Done. Results in: $OUT_DIR"
