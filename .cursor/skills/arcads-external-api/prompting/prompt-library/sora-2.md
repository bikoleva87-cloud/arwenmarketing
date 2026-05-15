# Sora 2 Prompt Guide

**Endpoint:** `POST /v2/videos/generate` with `"model": "sora2"`

**Reference:** OpenAI's official Sora prompting guide for vendor-specific optimization.

## Required JSON fields

```json
{
  "model": "sora2",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "aspectRatio": "9:16",
  "duration": 8
}
```

## Key rules

- Duration enum: 4, 8, 12, 16, 20 seconds
- `refImageAsBase64` is **style/mood reference only** — does NOT preserve face, pose, or scene
- Best for: text-only video, or product video without a specific starting frame
- Supports speech in prompt (characters can speak)
- Multiple generations: 1–10 via `nbGenerations`

## Prompt template

```
{{HOOK_OPEN}}. {{SUBJECT}} in {{SETTING}}.
Camera: {{CAMERA_MOVE}}.
Lighting: {{LIGHTING}}.
Style: {{STYLE}}.
Audio mood: {{AUDIO_MOOD}}.
End on {{ENDING_IMAGE}}.
```

## Checklist before submitting

- [ ] Subject, setting, and camera movement clearly defined
- [ ] Specific motion named (not just "moving" — name what moves and how)
- [ ] Lighting conditions and visual style explicit
- [ ] Duration set to valid enum: 4, 8, 12, 16, or 20
- [ ] If using reference image, noted as style-only (not face/pose preservation)
- [ ] Credit estimate shown

## Example prompt

```
A woman in her late 20s in a bathroom holds up a skincare serum bottle and examines it.
She turns it slowly toward the camera. Setting: clean modern bathroom, morning.
Camera: slow push-in from medium to close-up on the bottle.
Lighting: soft morning light through frosted glass blinds, warm and diffused.
Style: natural, unfiltered, slightly desaturated.
Audio mood: quiet ambient bathroom — faint fan hum, no music.
End on the bottle label filling the frame.
```
