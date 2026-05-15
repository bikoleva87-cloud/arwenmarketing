# Seedance 2.0 Prompt Guide

**Endpoint:** `POST /v2/videos/generate` with `"model": "seedance-2.0"`

## Required JSON fields

```json
{
  "model": "seedance-2.0",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "aspectRatio": "9:16",
  "duration": 15
}
```

**Optional:** `referenceImages` OR `referenceVideos` (mutually exclusive), `referenceAudios`, `resolution`

## Key rules

- Prompt length: **100–260 words**
- Duration: 4–15 seconds (15s default for maximum content)
- `referenceImages` and `referenceVideos` are **mutually exclusive** — cannot combine in one request
- Credits charged at **create time** before content check — validate prompts before submitting
- Only 1 reference video currently functional despite spec saying max 3
- Supports speech in prompt

## Prompt structure

**Order matters:** Subject → Action → Camera → Style → Constraints

```
{{CHARACTER_DESCRIPTION_WITH_3_SKIN_CUES}}. {{SPECIFIC_ACTION_WITH_DEGREE_ADVERBS}}.
[00:00] {{BEAT_1_DESCRIPTION}}.
[00:05] {{BEAT_2_DESCRIPTION}}.
[00:10] {{BEAT_3_DESCRIPTION}}.
Environment: {{SPECIFIC_SETTING_WITH_3_CLUTTER_OBJECTS}}.
Camera: {{MOVEMENT_AND_FRAMING}}.
Style: documentary / photorealistic (never: cinematic, professional, studio, perfect, stunning).
{{TONE_AND_PACING_NOTES}}.
No subtitles, no captions, no text overlays.
```

## Motion specificity (critical)

Use degree adverbs. Instead of "she picks up the bottle" write:
"she slowly picks up the bottle with her right hand, turning it toward the camera"

## Reference image mapping

Include `@(img1)` tokens inline with uploaded images:
"She holds @(img1) up toward the window, consistency: the product must remain visually unchanged."

## Duration by word count

| Dialogue word count | Duration |
|---------------------|----------|
| 1–8 words | 4–5s |
| 9–20 words | 6–8s |
| 21–35 words | 9–12s |
| 36+ words | Split into multiple 15s clips |

## Forbidden words

Never use: cinematic, professional, stunning, 8k, studio, perfect

## Checklist

- [ ] Prompt is 100–260 words
- [ ] Timestamp markers `[00:XX]` for multi-beat pacing
- [ ] Degree adverbs on all motion descriptions
- [ ] `referenceImages` XOR `referenceVideos` (not both)
- [ ] Credits estimated and shown before generating
- [ ] Dialogue approved by user before submitting
