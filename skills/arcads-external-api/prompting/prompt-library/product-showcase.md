# Product Showcase — AI Person Demonstrating a Product

Multi-stage workflow combining image generation (Nano Banana) with video generation (Veo 3.1, Sora 2, or Kling 3.0).

## Inputs needed

- Product images (from `references/products/`)
- Product context: name, description, key features, target audience
- Desired AI person: age, appearance, energy
- Video style preference

## Stage 1 — Image generation (Nano Banana 2)

### Prompt template
```
{{PERSON_DESCRIPTION_WITH_SKIN_CUES}}. They are {{INTERACTION_VERB}} a {{PRODUCT_DESCRIPTION}}.
Setting: {{ENVIRONMENT}}. Camera: {{ANGLE_AND_FRAMING}}.
Product placement: {{HOW_PRODUCT_IS_HELD_OR_USED}}.
Style: {{AESTHETIC}}.
Natural skin with visible pores, slight unevenness in skin tone, minor undereye shadows.
```

```json
{
  "model": "nano-banana-2",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "aspectRatio": "9:16",
  "referenceImages": ["{{PRODUCT_FILE_PATH}}"]
}
```

### QA focus
- Natural hand positioning (no fused fingers, correct grip)
- Product label visible and legible
- No floating objects
- Person doesn't look AI-generated

Up to 2 retries. Show result to user only after internal QA passes.

## Stage 2 — User approval gate

Show the generated still. Do not proceed to video until explicitly approved.

## Stage 3 — Video generation

Upload approved still as `startFrame`, then generate with Veo 3.1:

```json
{
  "model": "veo31",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{VIDEO_PROMPT}}",
  "aspectRatio": "9:16",
  "resolution": "720p",
  "startFrame": "{{STILL_FILE_PATH}}"
}
```

Use product `description`, `targetAudience`, `mainFeatures`, and `painPoint` fields to inform video dialogue.

## Checklist

- [ ] Product images are in `references/products/`
- [ ] Still approved by user before video generation
- [ ] Dialogue approved if video includes speech
- [ ] Credits estimated before each generation step
- [ ] Both assets assigned to session project
