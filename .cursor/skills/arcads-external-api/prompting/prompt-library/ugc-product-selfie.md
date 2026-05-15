# UGC Product Selfie — AI Influencer with Product

Generates UGC-style selfie images featuring an AI influencer holding or using a product.

**Cost:** ~0.09 credits for 3 variations

## Required reference images

- `references/influencers/{name}/01-hero-front.jpg` — character identity anchor
- `references/products/{product}.png` — what's being held/used
- `references/aesthetics/{style}/` — 2–4 style reference images

## Prompt template

```
{{INFLUENCER_DESCRIPTION}}. Natural skin with visible pores, slight unevenness in skin tone,
minor undereye shadows, hint of shine on the nose and forehead from natural oils.
She is holding @(img2) {{PRODUCT_INTERACTION}}.
Setting: {{LIVED_IN_ENVIRONMENT_WITH_3_CLUTTER_OBJECTS}}.
Camera: iPhone selfie, f/2.2, slight off-center framing, autofocus micro-pulses,
motion blur on {{SPECIFIC_GESTURE}}, visible grain in shadows.
Lighting: {{NATURAL_LIGHT_SOURCE}}.
Style: authentic UGC, not retouched, not studio.
Avoid: studio lighting, perfect skin, cinematic color grading.
```

## Generation

```json
{
  "model": "nano-banana-2",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "aspectRatio": "9:16",
  "referenceImages": [
    "{{CHARACTER_HERO_FILE_PATH}}",
    "{{PRODUCT_FILE_PATH}}",
    "{{STYLE_REF_1_FILE_PATH}}",
    "{{STYLE_REF_2_FILE_PATH}}"
  ]
}
```

Reference image order: **character hero first** (strongest identity signal), then product, then style refs.

Generate 3 variations by firing 3 separate API calls in parallel.

## The imperfection block (critical)

This is what separates convincing UGC from obvious AI output. Include all of:
- Motion blur on fast gestures
- Overexposure in bright areas
- Visible grain
- Lens softness or slight distortion
- Off-center or imperfect framing

Do NOT use: acne, pimples, blemishes — aim for "real person, not retouched."

## Video from approved still

Once a still is approved, animate it with Veo 3.1 `startFrame`:
```json
{
  "model": "veo31",
  "startFrame": "{{APPROVED_STILL_FILE_PATH}}",
  "prompt": "{{MOTION_PROMPT_WITH_3_4_NATURAL_MOTION_CUES}}. No subtitles, no captions, no text overlays."
}
```
