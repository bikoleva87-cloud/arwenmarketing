# Creative Brief Playbook

A structured workflow for translating user intent into high-quality Arcads API prompts.

## Step 1 — Capture intent

Ask the user about:
- **Audience:** Who is this for? What do they already know about the product?
- **Desired outcome:** What should the viewer feel or do after watching?
- **Product offer:** What specific feature, benefit, or CTA is the focus?
- **Opening hook:** What grabs attention in the first 2 seconds?
- **Call-to-action:** Link in bio, swipe up, promo code, etc.
- **Constraints:** Platform (TikTok/YouTube/Instagram), aspect ratio, duration, no-go topics.

## Step 2 — Synthesize into one coherent prompt

Do NOT scatter keywords. Write one integrated description that includes:
- Subject (person or product)
- Setting (specific location, not just "outdoors")
- Camera movement (slow push-in, handheld shake, orbit)
- Lighting (morning window light, studio three-point, golden hour)
- Visual style (documentary, UGC selfie, premium product reveal)
- Audio mood (ambient room tone, upbeat lo-fi, no music)

Translate vague adjectives into concrete visual choices:
- "Premium" → dark background, sharp specular highlights, slow reveal
- "Authentic" → handheld, slightly off-center, natural skin texture
- "Energetic" → fast cuts, motion blur, bright even lighting

## Step 3 — Select the right model and open its prompt guide

Use the decision tree in `SKILL.md`, then open the corresponding guide:
- `prompt-library/veo-3-1.md` — animating a specific person from a still
- `prompt-library/sora-2.md` — text-to-video with dialogue
- `prompt-library/kling-3.md` — fast silent b-roll
- `prompt-library/seedance-2.md` — reference-video style matching
- `prompt-library/nano-banana.md` — product hero images
- `prompt-library/ugc-selfie-style.md` — UGC phone-camera aesthetic
- `prompt-library/seedance-2-ugc.md` — UGC video via Seedance 2.0

## Step 4 — Apply brand guidelines

Check `MASTER_CONTEXT.md` for:
- Brand tone and audience
- Words to use / avoid
- Previously successful prompts (note dates and results)
- Proven CTR formulas

## Step 5 — Validate before submission

Before calling the API, confirm:
- [ ] JSON fields match the model's DTO (no missing required fields)
- [ ] `startFrame` and `referenceImages` not used simultaneously (Veo 3.1)
- [ ] Duration is valid for the chosen model
- [ ] No exposed API keys in prompts or logs
- [ ] User has approved aspect ratio, duration, and dialogue
- [ ] Credit estimate shown and acknowledged
