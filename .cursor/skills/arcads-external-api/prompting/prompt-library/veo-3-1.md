# Veo 3.1 Prompt Guide

**Endpoint:** `POST /v2/videos/generate` with `"model": "veo31"`

**Reference:** Google Cloud's official Veo prompting guide for vendor-specific optimization.

## Required JSON fields

```json
{
  "model": "veo31",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{PROMPT}}",
  "resolution": "720p",
  "aspectRatio": "9:16"
}
```

## Key rules

- `startFrame` and `referenceImages` are **mutually exclusive**
  - `startFrame` = video animates from this exact image (preserves face, pose, scene)
  - `referenceImages` = style/mood inspiration only (does NOT preserve face)
- Default to `startFrame` when user provides a person photo
- Default resolution: `720p` (4K/1080p produce 3–8× larger files with no visible UGC quality gain)
- Auto-determines duration (~8 seconds typical)
- **Append to every prompt:** "No subtitles, no captions, no text overlays."

## Prompt template

```
{{OPENING_SCENE_DESCRIPTION}}.
{{SUBJECT}} {{ACTION}} at {{TIME_MARK}}.
Setting: {{SPECIFIC_LOCATION_DETAILS}}.
Camera: {{CAMERA_MOVEMENT_AND_FRAMING}}.
Style: {{VISUAL_AESTHETIC}}.
Lighting: {{LIGHT_SOURCE_AND_QUALITY}}.
Audio: {{AMBIENT_OR_DIALOGUE_NOTES}}.
No subtitles, no captions, no text overlays.
```

## Checklist before submitting

- [ ] Scene progression described from opening frame through key moments
- [ ] Visual style named explicitly (documentary, UGC selfie, product reveal, etc.)
- [ ] `startFrame` OR `referenceImages` used — never both
- [ ] Resolution set to `720p` unless 4K specifically requested
- [ ] "No subtitles, no captions, no text overlays." appended
- [ ] Credit estimate shown (~1 credit)

## Example prompt

```
A woman in her mid-20s in a sunlit kitchen opens her morning routine.
She picks up a small amber glass bottle from the counter and holds it up toward the window,
examining the label with a slight smile. [00:04] She unscrews the cap, applies two drops
to her palm, and massages it into her cheek. Natural morning light from a window to the left,
warm golden tones, slight lens softness. Camera: slow handheld drift inward, slightly
off-center framing. Style: authentic home video, no filters. Audio: ambient kitchen hum,
faint street noise. No subtitles, no captions, no text overlays.
```
