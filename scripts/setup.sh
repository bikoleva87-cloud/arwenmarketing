#!/usr/bin/env bash
# First-run setup for the Arcads skill pack.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

echo "=== Arcads Skill Pack Setup ==="
echo ""
echo "Need an Arcads account? Sign up at: https://arcads.ai/?via=caleb"
echo "Find your API credentials at: https://app.arcads.ai/settings/api"
echo ""

# ── Step 1: Environment configuration ────────────────────────────────────────
ENV_FILE="$ROOT/.env"

validate_auth() {
  local base="${ARCADS_BASE_URL:-https://external-api.arcads.ai}"
  local header="$1"
  local code
  code="$(curl -sS -o /dev/null -w "%{http_code}" -H "Authorization: $header" "$base/v1/products" 2>/dev/null || echo "000")"
  [[ "$code" == "200" ]]
}

if [[ ! -f "$ENV_FILE" ]]; then
  echo "No .env file found. Let's create one."
  echo ""
  echo "Paste your Basic auth header from https://app.arcads.ai/settings/api"
  echo "(It looks like: Basic ODQxMTg4ODQxMWQ2NTQ0NDJiZA==...)"
  echo ""

  ATTEMPTS=0
  AUTH_VALID=false
  while [[ $ATTEMPTS -lt 3 ]] && [[ "$AUTH_VALID" == "false" ]]; do
    read -rp "ARCADS_BASIC_AUTH: " RAW_AUTH
    ATTEMPTS=$((ATTEMPTS + 1))

    # Normalize: ensure it starts with "Basic "
    if [[ "$RAW_AUTH" != Basic\ * ]]; then
      RAW_AUTH="Basic $RAW_AUTH"
    fi

    MASKED="${RAW_AUTH: -4}"
    echo "Testing credentials (...${MASKED})..."

    if validate_auth "$RAW_AUTH"; then
      AUTH_VALID=true
      echo "ARCADS_BASIC_AUTH='${RAW_AUTH}'" > "$ENV_FILE"
      chmod 600 "$ENV_FILE"
      echo "Credentials saved to .env"
    else
      echo "Auth failed. Please check your credentials and try again."
      if [[ $ATTEMPTS -lt 3 ]]; then
        echo "Attempt $ATTEMPTS of 3."
      fi
    fi
  done

  if [[ "$AUTH_VALID" == "false" ]]; then
    echo ""
    echo "Could not validate credentials after 3 attempts."
    echo "Writing placeholder .env — edit it manually and re-run this script."
    cp "$ROOT/.env.example" "$ENV_FILE"
    chmod 600 "$ENV_FILE"
  fi
else
  echo ".env already exists — skipping credential setup."
fi

# ── Step 2: Context template ──────────────────────────────────────────────────
CONTEXT_FILE="$ROOT/MASTER_CONTEXT.md"
TEMPLATE_FILE="$ROOT/MASTER_CONTEXT.template.md"

if [[ ! -f "$CONTEXT_FILE" ]] && [[ -f "$TEMPLATE_FILE" ]]; then
  cp "$TEMPLATE_FILE" "$CONTEXT_FILE"
  echo "Created MASTER_CONTEXT.md from template."
elif [[ -f "$CONTEXT_FILE" ]]; then
  echo "MASTER_CONTEXT.md already exists — skipping."
else
  echo "Warning: MASTER_CONTEXT.template.md not found. Skipping context setup."
fi

# ── Step 3: Skill synchronization ────────────────────────────────────────────
echo ""
echo "Syncing skills to .claude/ and .cursor/..."
bash "$ROOT/shared/scripts/sync-skill.sh"

# ── Step 4: Connectivity verification ────────────────────────────────────────
if [[ -f "$ENV_FILE" ]]; then
  set -a
  # shellcheck disable=SC1090
  source "$ENV_FILE"
  set +a

  if [[ -n "${ARCADS_BASIC_AUTH:-}" ]] && [[ "$ARCADS_BASIC_AUTH" != *"your_base64_encoded_credentials_here"* ]]; then
    echo ""
    echo "Verifying API connectivity..."
    bash "$ROOT/scripts/check-arcads-env.sh"
  fi
fi

echo ""
echo "=== Setup complete ==="
echo "Open this folder in Claude Code to start creating AI marketing videos."
