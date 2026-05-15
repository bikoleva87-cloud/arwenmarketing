# Analyze Video → Reusable Prompting Template

Deconstruct a reference video into a reusable Seedance 2.0 prompting template — a formula that captures structure, pacing, camera work, editing style, and tone so the aesthetic can be recreated with any product, person, or setting.

## Workflow (7 steps)

### Step 1 — Extract frames & audio
```bash
bash skills/arcads-external-api/prompting/analyze-video/scripts/extract-frames.sh \
  <video_path> <output_dir> [num_frames=12]
```
Produces: `frame_001.jpg` … `frame_NNN.jpg`, `audio.wav`, `metadata.txt`

### Step 2 — Transcribe audio
Run Whisper (or equivalent) on `audio.wav` to capture exact dialogue, timing, and speech rhythm:
```bash
whisper audio.wav --model base --output_format txt
```

### Step 3 — Study existing templates
Review the prompt library in `skills/arcads-external-api/prompting/prompt-library/` to understand structural conventions (UGC, product hero, studio lookbook) before writing a new template.

### Step 4 — Analyze the frames
Identify transferable style patterns across:
- **Structure:** how many beats, how they're separated, where dialogue falls
- **Camera work:** static vs. handheld, proximity to subject, angle changes
- **Editing:** cut frequency, jump cuts vs. smooth transitions
- **Dialogue:** line count, word rhythm, when dialogue starts relative to visuals
- **Tone:** energy level, humor or seriousness, product placement style
- **Lighting:** source, direction, intensity
- **Distinctive trait:** the one thing that makes this style immediately recognizable

### Step 5 — Build the template
Write a markdown file with:
- **Style name** (descriptive, memorable)
- **Beat structure** (what happens in each segment with timing)
- **Variable banks** (subject, setting, product, CTA — swap-in fields)
- **Prompt pattern** (the actual template string with `{{VARIABLES}}`)
- **Multi-clip strategy** (if style is longer than 15 seconds — Seedance 2.0 maximum)
- **Two worked examples** using different products than the source video

### Step 6 — Save and present
- Save template to `skills/arcads-external-api/prompting/prompt-library/<style-name>.md`
- Summarize: what makes this style work, when to use it, known limitations
- Optionally generate a test video to validate reusability

### Step 7 — Generate via Arcads API
Use the Seedance 2.0 skill to fire the API call:
```json
{
  "model": "seedance-2.0",
  "productId": "{{PRODUCT_ID}}",
  "prompt": "{{FILLED_TEMPLATE}}",
  "aspectRatio": "9:16",
  "duration": 15
}
```

## Critical constraint

Seedance 2.0 has a **15-second maximum per clip**. Templates for longer styles must use a multi-clip strategy: break into 2–3 sequential clips, each 15 seconds, chained via v2v for visual continuity.

Typical beat budget per clip: 3 beats, 2–3 dialogue lines.
