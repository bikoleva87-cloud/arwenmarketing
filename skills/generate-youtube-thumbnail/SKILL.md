# Generate YouTube Thumbnail — Skill

High-conversion YouTube thumbnails using Arcads' Nano Banana 2 image generator. Handles reference uploads, character likeness alignment, and batch generation with proven CTR formulas.

**Cost:** ~0.03 credits per generation (~0.18 credits for 6 variations)

## Step 1 — Gather requirements

Collect from user:
- Concept and emotional hook
- Subject (who appears in the thumbnail)
- Brand assets: logos, colors, products
- Text overlay copy
- Whether comparison/reaction variants are needed
- Number of variations (default: 6)

## Step 2 — Verify references

Confirm all reference files exist on disk before uploading. Reject chat-pasted images — they're inaccessible to the API.

Required for accurate likeness: **5+ reference photos** per character.

```
references/youtube thumbnail/{creator-name}/01.jpg
references/youtube thumbnail/{creator-name}/02.jpg
...
```

## Step 3 — Estimate cost

Present as estimate (e.g., "~0.18 credits for 6 variations"). Direct user to Arcads platform for exact pricing.

## Step 4 — Select CTR formula

Choose based on user intent:

| Formula | When to use |
|---------|-------------|
| Peace-sign / branding | Personal brand, channel identity |
| Real vs AI | Comparison, before/after |
| Terminal flow | Tech/code/tutorial content |
| Reaction shock | High-emotion hook |
| Before/after split | Transformation content |

## Step 5 — Compose prompts

Each prompt must include:
- **Likeness block:** character description anchored to reference images
- **Expression:** specific emotion, not generic ("eyebrows raised, mouth slightly open" not just "surprised")
- **Visual elements:** background, props, colors
- **Text styling:** font weight, color, placement ("bold red Impact, top-right corner")
- **Background:** specific, not vague

## Step 6 — Generate via batch script

```bash
bash skills/generate-youtube-thumbnail/scripts/generate-batch.sh
```

Edit the script to set:
- `REF_BASE` — path to reference images
- `COMMON_REFS` — array of character reference file names
- `PROMPTS` — array of prompt strings
- `PRODUCT_ID` — from `.env` or MASTER_CONTEXT

Script handles:
- Image preprocessing (upscale to 1080px if smaller, Lanczos filter, RGB JPEG conversion)
- Presigned URL generation and S3 upload (fresh upload per generation)
- Parallel generation (up to 10 concurrent)
- Polling every 5 seconds, 300s timeout
- Retry once on failure (15s wait)
- Download and metadata JSON storage

Outputs organized in `logs/thumbnails-{timestamp}/`.

## Step 7 — Review and present

Evaluate outputs for:
- Character likeness accuracy
- Text readability
- Emotional impact
- CTR potential

Rank top 3 with brief CTR reasoning for each.

## Critical constraints

- Requires 5+ reference photos per character for accurate likeness
- Brand-specific items need actual asset files, not text descriptions
- Must upload fresh references per generation (reusing filePaths causes 500 errors)
- Images under 1080px longest side must be upscaled before upload
- Nano Banana 2 outputs `.png` at the `url` field (no `thumbnailUrl`)
