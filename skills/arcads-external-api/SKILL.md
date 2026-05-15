# Arcads External API — Skill

This skill provides everything needed to generate AI video and image assets via the Arcads platform.

## Core workflows

- Video generation: Seedance 2.0, Sora 2, Veo 3.1, Kling 3.0, Grok Video
- Image generation: Nano Banana 2 / Nano Banana Pro
- B-roll and scene generation
- File upload via presigned URLs
- Asset polling and project organization

## Quick start

1. Ensure `.env` exists with `ARCADS_BASIC_AUTH` or `ARCADS_API_KEY` set.
2. Read `MASTER_CONTEXT.md` for brand defaults and credit costs.
3. Create a dated session folder: `POST /v1/folders` → `POST /v1/projects` (name: `Arcads API - YYYY-MM-DD`).
4. Generate assets; poll until `generated`; assign to project.
5. Log every call to `logs/arcads-api.jsonl`.

## Decision tree — which model?

| Goal | Model |
|------|-------|
| Animate a specific person/face from a still | Veo 3.1 (`startFrame`) |
| Text-to-video with dialogue | Sora 2 or Seedance 2.0 |
| Fast silent b-roll | Grok Video or Kling 3.0 |
| Recreate an ad from reference video | Seedance 2.0 (`referenceVideos`) |
| Product hero image | Nano Banana 2 |
| YouTube thumbnail | See `generate-youtube-thumbnail` skill |

## Key operational rules

- **Credit gate:** Always show estimated credits before generating. Use `MASTER_CONTEXT.md` costs table; if empty, ask user once and write back.
- **Dialogue gate:** For any video with spoken words, user must approve the script before generation.
- **Image QA:** Inspect generated stills; retry up to 2 times (3 total attempts) for defects.
- **Two-step influencer flow:** Generate still → user approves → generate video. Never skip.
- **No subtitles:** Append "No subtitles, no captions, no text overlays." to every video prompt.
- **Human motion cues:** Include 3–4 natural motion cues per person-on-screen prompt.

## Prompt guides (in `prompting/`)

- `guide.md` — creative brief playbook
- `brand-voice-starter.md` — brand voice template
- `prompt-library/` — model-specific prompt templates
- `analyze-video/` — deconstruct reference videos into reusable templates
- `clone-ad/` — clone an existing ad for a new product

## API reference

See `reference.md` for full endpoint documentation, request/response schemas, and known issues.

## Session workflow detail

### Setup
```bash
# Load env
source .env

# Create dated folder/project (check for existing first)
FOLDER_ID=$(curl -sS -H "Authorization: $ARCADS_BASIC_AUTH" \
  -H "Content-Type: application/json" \
  -d "{\"productId\":\"$PRODUCT_ID\",\"name\":\"Arcads API - $(date +%Y-%m-%d)\"}" \
  https://external-api.arcads.ai/v1/folders | jq -r '.id')
```

### File upload (for reference images / start frames)
```bash
# 1. Get presigned URL
PRESIGN=$(curl -sS -X POST \
  -H "Authorization: $ARCADS_BASIC_AUTH" \
  -H "Content-Type: application/json" \
  -d '{"fileType":"image/jpeg"}' \
  https://external-api.arcads.ai/v1/file-upload/get-presigned-url)

PRESIGNED_URL=$(echo "$PRESIGN" | jq -r '.presignedUrl')
FILE_PATH=$(echo "$PRESIGN" | jq -r '.filePath')

# 2. Upload
curl -X PUT -H "Content-Type: image/jpeg" --data-binary @reference.jpg "$PRESIGNED_URL"

# 3. Use $FILE_PATH in startFrame / referenceImages
```

### Poll until generated
```bash
poll_asset() {
  local asset_id="$1"
  local max_wait=300
  local elapsed=0
  while [[ $elapsed -lt $max_wait ]]; do
    status=$(curl -sS -H "Authorization: $ARCADS_BASIC_AUTH" \
      "https://external-api.arcads.ai/v1/assets/$asset_id" | jq -r '.status')
    [[ "$status" == "generated" ]] && return 0
    [[ "$status" == "failed" ]] && return 1
    sleep 5
    elapsed=$((elapsed + 5))
  done
  return 1
}
```

### Logging
Append to `logs/arcads-api.jsonl` after every generation:
```json
{"timestamp":"2026-05-15T00:00:00Z","model":"veo31","credits":1,"assetId":"...","prompt":"..."}
```
