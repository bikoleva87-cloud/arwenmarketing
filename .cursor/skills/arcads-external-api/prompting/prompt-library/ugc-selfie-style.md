# UGC Selfie-Style Prompt Guide

Authentic user-generated content across Veo 3.1, Sora 2, and Kling 3.0. Simulates smartphone aesthetics and natural human behavior rather than polished cinematic output.

## Core principle: deliberate imperfection

AI defaults to static, polished subjects. Every UGC prompt must actively fight this.

### Camera physics (use these exact terms)
- "iPhone 15 Pro front camera, f/2.2 aperture"
- "autofocus micro-pulses, slight hunting"
- "motion blur on fast gestures"
- "slight overexposure in highlights"
- "visible grain in shadows"

### Composition
- Deliberately slightly off-center framing
- Cluttered authentic backgrounds (dishes, plants, cords, etc.)
- Imperfect cropping — top of head sometimes cut off
- Visible selfie arm holding phone

### Natural motion (mandatory — include at least 3–4)
- Eye behavior: breaking eye contact, glancing away, blinking naturally
- Head movement: subtle tilts, nods, micro-adjustments
- Body: weight shifts, shoulder drops, fidgeting
- Hands: grip adjustments, re-positioning phone

### Skin realism (include in character description)
"Natural skin with visible pores, slight unevenness in skin tone, minor undereye shadows, hint of shine on the nose and forehead from natural oils."

Do NOT use: acne, pimples, breakouts, blemishes, redness.

### Negative prompt (append to all)
"No studio lighting, no professional photography, no perfect skin, no cinematic color grading, no stabilization, no subtitles, no captions, no text overlays."

## Model-specific guidance

### Veo 3.1
- Target: 75–125 words
- Use `(thats where the camera is)` syntax to position the viewer
- Structure: scene description → person description → action → camera physics → negative prompt

### Sora 2
- Structure by second-by-second narrative beats
- Specify raw audio: "room hum, auto-gain fluctuation, slight breath sounds"
- Be explicit about what moves vs. what's static

### Kling 3.0
- Describe motion as physics: "phone rocks slightly as she re-grips"
- Anchor hands to physical objects: "left thumb hooked on phone case edge"
- Keep compact: 50–80 words

## Final checklist

- [ ] Aspect ratio: 9:16
- [ ] Strong hook in first 2 seconds
- [ ] Natural (not studio) lighting specified
- [ ] Handheld camera designated
- [ ] 3–4 natural motion cues included
- [ ] Skin realism block included
- [ ] Visible imperfection: grain, focus hunting, or motion blur
- [ ] Negative prompt appended
