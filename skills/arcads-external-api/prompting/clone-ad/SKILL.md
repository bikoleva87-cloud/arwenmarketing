# Clone Ad — Adapt an Existing Video Ad for a New Product

Generate a new Seedance 2.0 video ad by analyzing an existing ad and adapting its structure, dialogue, and style for a different product. Delivers a finished video, not a reusable template.

## Workflow (12 steps)

### Step 1 — Gather inputs
- Source video file (the ad to clone)
- Product image and description (what the new ad is for)
- Optional: brand voice preferences

### Step 2 — Extract frames & audio
```bash
bash skills/arcads-external-api/prompting/analyze-video/scripts/extract-frames.sh \
  <source_video> ./tmp/clone-analysis 20
```

### Step 3 — Transcribe dialogue
Use Whisper on `audio.wav` to capture exact wording and timing:
```bash
whisper ./tmp/clone-analysis/audio.wav --model base --output_format txt
```

### Step 4 — Analyze visually
Document:
- Beat structure (timing and what happens in each segment)
- Camera work (angles, movement, proximity)
- Dialogue pattern (word count, rhythm, line placement relative to visuals)
- Pacing (cut frequency, pauses, energy arc)
- Tone (emotional register, humor, authenticity signals)
- Distinctive traits (what makes this ad immediately recognizable)

### Step 5 — Present analysis to user
Show your findings before proceeding. Confirm the user wants to proceed with this style.

### Step 6 — Choose generation mode
- **Single clip** (≤15 seconds): one Seedance 2.0 call
- **Multi-clip chain** (>15 seconds): sequential calls, each 15s, chained via v2v

### Step 7 — Adapt dialogue for the new product
Rewrite the dialogue preserving the original:
- Pattern (statement / question / reaction structure)
- Word count per line (±20%)
- Energy level and line placement
- Adjust only what is product-specific

### Step 8 — Confirm dialogue (mandatory gate)
**Show the adapted script to the user. Do not generate video until explicitly approved.**

### Step 9 — Set audio options
- Audio on or off?
- Clone source voice? (requires audio reference upload)

### Step 10 — Estimate credits
Show cost based on duration and model before generating.

### Step 11 — Generate video
For single clip:
```json
{
  "model": "seedance-2.0",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{ADAPTED_PROMPT}}",
  "aspectRatio": "9:16",
  "duration": 15
}
```

For multi-clip chains: generate sequentially; use output of each clip as `referenceVideos` input for the next (v2v).

**v2v constraint:** Use v2v only for product-only footage. Do NOT use v2v when human faces are present.

### Step 12 — Deliver results
- Assign assets to session project
- Provide download links
- Offer to stitch multi-clip videos with ffmpeg if needed
- Log to `logs/arcads-api.jsonl`

## Prompt rules for Seedance 2.0

- Length: 100–260 words
- No forbidden terms: "cinematic," "studio," "professional," "perfect," "stunning"
- Use degree adverbs for motion: "slowly picks up" not "picks up"
- Include `[timestamp]` markers for multi-beat pacing
- Use `@(img1)` tokens for reference image mapping

## Mutually exclusive modes

Cannot use `referenceVideos` AND `referenceImages` in the same Seedance 2.0 request. Choose one:
- `referenceImages` — for i2v (image-to-video)
- `referenceVideos` — for v2v (video-to-video)
