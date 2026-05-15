#!/usr/bin/env bash
# Extract evenly-spaced frames and audio from a video file for style analysis.
# Usage: extract-frames.sh <video_path> <output_dir> [num_frames=12]
set -euo pipefail

FFMPEG="${FFMPEG:-ffmpeg}"
FFPROBE="${FFPROBE:-ffprobe}"

VIDEO="$1"
OUT_DIR="$2"
NUM_FRAMES="${3:-12}"

if [[ ! -f "$VIDEO" ]]; then
  echo "Error: video file not found: $VIDEO" >&2
  exit 1
fi

mkdir -p "$OUT_DIR"

# Get video duration in seconds
DURATION=$("$FFPROBE" -v error -select_streams v:0 \
  -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$VIDEO")

# Get video resolution and frame rate for metadata
RESOLUTION=$("$FFPROBE" -v error -select_streams v:0 \
  -show_entries stream=width,height -of csv=s=x:p=0 "$VIDEO")
FPS=$("$FFPROBE" -v error -select_streams v:0 \
  -show_entries stream=r_frame_rate -of default=noprint_wrappers=1:nokey=1 "$VIDEO")

echo "Duration: ${DURATION}s | Resolution: ${RESOLUTION} | FPS: ${FPS}"

# Extract evenly-spaced frames
INTERVAL=$(echo "$DURATION $NUM_FRAMES" | awk '{printf "%.4f", $1 / $2}')
"$FFMPEG" -i "$VIDEO" -vf "fps=1/${INTERVAL}" -q:v 2 \
  "$OUT_DIR/frame_%03d.jpg" -y -loglevel error

# Extract audio as 16kHz mono WAV for Whisper transcription
"$FFMPEG" -i "$VIDEO" -vn -ar 16000 -ac 1 -c:a pcm_s16le \
  "$OUT_DIR/audio.wav" -y -loglevel error

# Write metadata
cat > "$OUT_DIR/metadata.txt" <<EOF
source: $VIDEO
duration_seconds: $DURATION
resolution: $RESOLUTION
frame_rate: $FPS
frames_extracted: $NUM_FRAMES
frame_interval_seconds: $INTERVAL
EOF

echo "Extracted $NUM_FRAMES frames → $OUT_DIR"
echo "Audio → $OUT_DIR/audio.wav"
echo "Metadata → $OUT_DIR/metadata.txt"
