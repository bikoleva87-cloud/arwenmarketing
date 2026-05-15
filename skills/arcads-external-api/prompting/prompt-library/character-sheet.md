# Character Sheet — AI Influencer Reference Set

Generate a 10-image reference set establishing visual consistency for an AI influencer character.

**Cost:** 0.30 credits total (10 × 0.03)

## Required flow (6 steps)

### Step 1 — User description
Get plain English influencer details: age, ethnicity, hair, build, distinguishing features, vibe/personality.

### Step 2 — Prompt expansion
Convert to a detailed visual specification covering:
- Face shape, skin tone, complexion texture
- Hair color, texture, length, style
- Eye color and shape
- Body type and proportions
- Signature outfit style
- Expression/energy

### Step 3 — Generate hero image (full-body front)
```json
{
  "model": "nano-banana-2",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{HERO_PROMPT}} Full body shot, head to toe, 9:16 framing.",
  "aspectRatio": "9:16"
}
```
QA for anatomical accuracy (hands, feet, proportions). Retry up to 2× if defective.

### Step 4 — User approval gate
Show hero image. Do not proceed to the remaining 9 images until explicitly approved.

### Step 5 — Generate 9 angle variations

Use hero image as primary `referenceImages` for all 9 subsequent calls:

| # | Shot type |
|---|-----------|
| 02 | Close-up face, front |
| 03 | Three-quarter face, left |
| 04 | Three-quarter face, right |
| 05 | Profile, left |
| 06 | Waist-up, front |
| 07 | Waist-up, three-quarter |
| 08 | Full body, three-quarter |
| 09 | Full body, rear three-quarter |
| 10 | Sitting, casual pose |

### Step 6 — Save & organize
```
references/influencers/{name}-{hair_color}-{hair_style}-{feature}-{eye_color}-{skin_tone}/
  01-hero-front.jpg
  02-face-front.jpg
  ...
  10-sitting.jpg
```

Update `MASTER_CONTEXT.md` with the influencer alias, folder path, and hero prompt for future sessions.
