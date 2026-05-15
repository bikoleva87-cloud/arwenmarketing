# Kling 3.0 Prompt Guide

**Endpoint:** `POST /v2/videos/generate` with `"model": "kling-3.0"`

## Required JSON fields

```json
{
  "model": "kling-3.0",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "aspectRatio": "9:16",
  "duration": 8
}
```

## Key rules

- Duration: 3–15 seconds (continuous)
- **Silent only** — no audio, no speech
- `startFrame` supported (pass presigned file path)
- Do **NOT** use `endFrame` on kling-3.0 — causes validation failures
- If generations aren't routing through Kling as expected, confirm workspace config with Arcads support

## Prompt template

```
{{SUBJECT}}. {{ACTION_MOTION}}. Environment: {{ENV}}.
Camera: {{CAM}}. Mood: {{MOOD}}. Avoid: {{NEGATIVE}}.
```

## Checklist before submitting

- [ ] Subject, setting, and motion path described clearly
- [ ] Style separated from content where appropriate
- [ ] No dialogue or audio references (silent model)
- [ ] `endFrame` NOT used
- [ ] Duration is between 3 and 15 seconds
- [ ] "No subtitles, no captions, no text overlays." appended

## Example prompt

```
Coffee pours in slow motion into a ceramic mug on a wooden counter, steam rising.
Soft window light from the left, shallow depth of field, calm ASMR pacing.
Camera: static macro, slight rack focus from liquid to mug rim.
Mood: quiet morning ritual, warm and unhurried.
No text overlays.
```
