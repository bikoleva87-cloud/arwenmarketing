# Influencer Recreation from Reference Image

Create a new AI influencer still from a reference photo, then optionally animate it.

**Mandatory flow:** Analyze image → Write prompt → Get approval → Generate still → User approves → Generate video

## Step 1 — Analyze the reference image

Systematically document:
- **Face/features:** face shape, jaw, nose, lips, skin tone
- **Hair:** color, texture, length, style
- **Eyes/brows:** color, shape, thickness, spacing
- **Makeup/skin:** coverage level, any notable features
- **Body/pose:** build, posture, framing
- **Clothing/accessories:** specific items visible
- **Lighting/environment:** direction, quality, background
- **Overall vibe:** energy, expression, mood

Describe only what is visible. Do not invent or assume.

## Step 2 — Write the generation prompt

Consolidate into a single dense paragraph (80–150 words):
- Specific visual language, not vague descriptors
- Describe lighting as physics: "directional golden-hour light creating long shadows to the left"
- No celebrity names
- Include texture cues: "visible pores, natural skin texture, slight unevenness in tone"
- Avoid airbrushing language

## Step 3 — User approval gate

Show the written prompt to the user. Do not generate until approved.

## Step 4 — Generate still (Nano Banana 2)

```json
{
  "model": "nano-banana-2",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "aspectRatio": "9:16",
  "referenceImages": ["{{UPLOADED_FILE_PATH}}"]
}
```

Poll until `status: "generated"`. Retrieve URL from `url` field.

## Step 5 — Internal QA

Inspect for:
- Extra or missing fingers
- Face distortion or artifacts
- Unnatural limb positions
- Text bleeding through

Retry up to 2 times with refined prompt (3 total). Failed QA assets still get assigned to project.

## Step 6 — Present to user

Show the generated still. Wait for explicit approval before proceeding to video.

## Step 7 — Generate video (Veo 3.1 or Sora 2)

Upload approved still via presigned URL, then use as `startFrame`:

```json
{
  "model": "veo31",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{VIDEO_PROMPT}}",
  "aspectRatio": "9:16",
  "resolution": "720p",
  "startFrame": "{{UPLOADED_STILL_FILE_PATH}}"
}
```

## Consistency across sessions

Save the approved prompt under the influencer's alias in `MASTER_CONTEXT.md`. Keep the core description frozen to prevent face drift in future generations.

Naming convention for reference folders:
`references/influencers/{name}-{hair_color}-{hair_style}-{feature}-{eye_color}-{skin_tone}/`
