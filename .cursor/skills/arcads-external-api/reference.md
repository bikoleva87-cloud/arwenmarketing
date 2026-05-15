# Arcads External API — Reference

## Overview

The Arcads external API enables programmatic video and image generation through HTTP endpoints using Basic authentication with an API key.

**Base URL:** `https://external-api.arcads.ai`

**Documentation:** Official Swagger UI at https://external-api.arcads.ai/docs; machine-readable OpenAPI JSON via `GET https://external-api.arcads.ai/docs-json`

## Authentication

The API uses HTTP Basic authentication where the Arcads API key serves as the Basic auth username with an empty password. Load credentials from the `ARCADS_BASIC_AUTH` or `ARCADS_API_KEY` environment variable and never commit to version control.

```bash
# Option A — pre-encoded header (recommended)
curl -sS -H "Authorization: $ARCADS_BASIC_AUTH" "https://external-api.arcads.ai/v1/products"

# Option B — API key as Basic username
curl -sS -u "$ARCADS_API_KEY:" "https://external-api.arcads.ai/v1/products"
```

Failed authentication returns 401/403 status codes.

## Video Generation — Unified v2 Endpoint

All video models route through `POST /v2/videos/generate` using the `CreateVideoDto` request body structure.

**Available models and identifiers:**
- Sora 2 (`sora2`)
- Sora 2 Pro (`sora2-pro`)
- Veo 3.1 (`veo31`)
- Kling 2.6 (`kling-2.6`)
- Kling 3.0 (`kling-3.0`)
- Grok Video (`grok-video`)
- Seedance 2.0 (`seedance-2.0`)

**Core request fields:**
- `model` (required) — model identifier
- `productId` (required) — UUID
- `prompt` (required) — video description
- `aspectRatio` (optional) — varies by model (1:1, 16:9, 9:16 typically)
- `duration` (optional) — continuous or enumerated seconds depending on model
- `resolution` (optional) — 480p, 720p, 1080p, or 4K where supported
- `referenceImages` (optional) — array of presigned file paths
- `referenceVideos` (optional) — Seedance 2.0 only, max 3
- `referenceAudios` (optional) — Seedance 2.0 only, max 3
- `startFrame` / `endFrame` (optional) — presigned paths for certain models

## Key Model Specifications

### Sora 2 & Sora 2 Pro
- Duration: 4, 8, 12, 16, 20 seconds (enumerated)
- Supports speech in prompt text
- Multiple generations: 1–10 via `nbGenerations`
- Reference images: max 1

### Veo 3.1
- Auto-determined duration (~8 seconds typical)
- Supports speech in prompt
- Reference images: max 3
- Start/end frame support available
- `startFrame` and `referenceImages` are **mutually exclusive**

### Kling 3.0
- Duration: 3–15 seconds (continuous)
- Silent only; no audio
- Start frame supported; do **not** use `endFrame` on kling-3.0 — causes validation failures

### Grok Video
- Duration: 1–15 seconds (continuous)
- Silent only
- Fastest generation time (~5 seconds for 3-second output)
- Most cost-effective per second (0.027 credits/sec)

### Seedance 2.0
- Duration: 4–15 seconds
- Supports speech via prompt
- Mutually exclusive modes: cannot combine `referenceVideos` and `referenceImages` in one request
- Audio references compatible with either image or video mode
- Reference videos: only 1 currently functional (despite OpenAPI declaring max 3)

## Image Generation

**Endpoint:** `POST /V2/images/generate` (note uppercase V2)

**DTO:** `CreateImageDto`

**Nano Banana models:**
- `nano-banana-2` (default)
- `nano-banana` (Nano Banana Pro)
- `gpt-image`, `soul`, `grok_image`, `seedream`, `seedream_5_lite`

**Required fields:**
- `productId`
- `prompt`
- `model`
- `aspectRatio` (1:1, 16:9, 9:16)

**Response:** Asset object with `status: "pending"` initially; poll via `GET /v1/assets/{id}` until `generated`. Typical generation time: ~35 seconds. Final URL in `url` field.

## Polling Asset Status

**Videos:** `GET /v1/videos/{videoId}` returns `videoUrl` and `videoStatus`

**Assets (including Nano Banana images):** `GET /v1/assets/{id}` returns `status` enum:
- `created`
- `pending`
- `generated`
- `failed`
- `uploaded`

Poll every few seconds; back off on rate-limit responses.

## File Uploads

**Presigned URL generation:** `POST /v1/file-upload/get-presigned-url`

Request format: `{"fileType": "image/jpeg"}` (note the field name is `fileType`, not `contentType`)

Response includes `presignedUrl`, `filePath` (use in video/image requests), `fileId`, `expiresIn`, and `maxFileSize`

**Supported file types:** JPEG, PNG, GIF, WebP, HEIC/HEIF for images; MP4, MOV, AVI, WebM for video; MP3, WAV, M4A, AAC, OGG, FLAC, WebM, OPUS for audio

**Upload:** `curl -X PUT -H "Content-Type: image/jpeg" --data-binary @file.jpg "$presignedUrl"`

## Image Size Requirements

Images below minimum resolution trigger a "422 — The provided image is too small" error. Prevent this by:

1. Checking image dimensions before submission
2. Upscaling to 1080 pixels on longest side if smaller (preserve aspect ratio, use Lanczos resampling)
3. Converting to RGB JPEG (quality 90–95)

## Pricing (as of 2026-04-09)

| Model | Rate/sec | 3s | 8s | 15s | Audio | Gen time |
|-------|----------|----|----|-----|-------|----------|
| Grok Video | 0.027 | 0.08 | ~0.22 | ~0.41 | No | ~5s |
| Sora 2 | 0.05 | — | ~0.4 | — | Yes | ~98s |
| Seedance i2v | 0.06 | ~0.18 | ~0.48 | 0.9 | Yes | 2–6 min |
| Kling 3.0 (3s) | 0.073 | 0.22 | — | — | No | ~30s |
| Kling 3.0 (15s) | 0.047 | — | — | 0.7 | No | ~250s |
| Seedance v2v | 0.10 | — | — | 1.5 | Yes | ~4.5 min |
| Veo 3.1 | ~0.125 | — | 1.0 flat | — | Yes | ~67s |

## Known Issues & Workarounds

**Image-input regression (v2 endpoint):**
Several models fail with HTTP 500 when using image inputs. Currently functional: Kling 3.0 with `startFrame` or Seedance 2.0 with `referenceImages` (audio disabled). For other models, use text-only prompts until resolved.

**Seedance 2.0 content checking:**
Credits are charged at **create time**, BEFORE the content checker runs. Failed content checks are not refunded. Validate prompts before submission.

**Seedance 2.0 reference video count:**
Only single reference videos work despite spec declaring max 3. Workaround: chain v2v calls sequentially.

## Other Endpoints

- **B-roll:** `POST /v1/b-roll` with `CreateBRollDto` (5 or 10 seconds, wordless)
- **Scene:** `POST /v1/scene` with `CreateSceneDto` (auto duration, supports dialogue via `script` field)
- **Sora 2 Remix:** `POST /v1/sora2/remix/video` with `RemixSora2Dto`
- **Legacy Sora 2:** `POST /v1/sora2/generate/video` with `StartSora2Dto` (backward compatible, not preferred)
- **Legacy Veo 3.1:** `POST /v1/veo31/generate/video` with `StartVeo31Dto` (backward compatible, not preferred)

## Project Organization

**Create folder:** `POST /v1/folders` — `{"productId": "...", "name": "..."}`

**Create project:** `POST /v1/projects` — `{"productId": "...", "folderId": "...", "name": "..."}`

**Assign asset:** `POST /v1/assets/add-to-project` — `{"assetId": "...", "projectId": "..."}`

**Remove asset:** `POST /v1/assets/remove-from-project` — `{"assetId": "...", "projectId": "..."}`

## Health & Error Codes

**Health check:** `GET /health` — no authentication required

**Common HTTP codes:**
- 401/403 — Authentication or permission failure
- 404 — Resource not found
- 422 — Validation or content moderation block
- 500 — Server error; retry later
