# Nano Banana Image Generation Guide

**Endpoint:** `POST /V2/images/generate` (uppercase V2)

Ask user once per session which model they prefer: `nano-banana-2` (default) or `nano-banana` (Pro).

## Required JSON fields

```json
{
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "model": "nano-banana-2",
  "aspectRatio": "9:16"
}
```

**Valid aspect ratios:** `1:1`, `16:9`, `9:16`

**Optional:** `referenceImages` (array of presigned file paths), `projectId`

## Prompt template

```
{{SUBJECT}}. Style: {{STYLE}}. Composition: {{COMPOSITION}}.
Lighting: {{LIGHT}}. Background: {{BG}}. Avoid: {{AVOID}}.
```

## Generation time & cost

- Typical generation: ~35 seconds
- Cost: 0.03 credits per image (Nano Banana 2)
- Poll via `GET /v1/assets/{id}` until `status: "generated"`
- Final image at `url` field (`.png`)

## QA after generation

Inspect for:
- Extra fingers, bad hands, fused limbs
- Text artifacts or garbled labels
- Merged objects or floating elements
- Face distortion

Up to **2 retries** (3 total attempts) per deliverable. Each attempt bills separately.

## Example prompts

**Product hero:**
```
Minimal product hero: matte black earbuds on brushed concrete, soft studio three-point
lighting, subtle reflection beneath, clean negative space. No people, no extra props.
Style: commercial photography. Composition: centered, 1/3 height from bottom.
Lighting: soft key from upper-left, fill from right. Background: light grey gradient.
Avoid: busy backgrounds, shadows too dark, reflections that obscure branding.
```

**UGC selfie (with reference image):**
```
22-year-old woman with freckles and auburn hair in a casual apartment kitchen, holding
a green smoothie bottle toward the camera and smiling. Natural skin with visible pores,
slight unevenness in skin tone, minor undereye shadows. Style: iPhone selfie, slightly
off-center. Lighting: overcast window light from the left. Background: lived-in kitchen
with plants and mugs. Camera: f/2.2, soft focus background, slight grain.
```
