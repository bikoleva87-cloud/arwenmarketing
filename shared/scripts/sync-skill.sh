#!/usr/bin/env bash
# Syncs canonical skills from skills/ to .claude/skills/ and .cursor/skills/.
set -euo pipefail

# Resolve project root whether invoked as scripts/sync-skill.sh or shared/scripts/sync-skill.sh
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
if [[ "$SCRIPT_DIR" == */shared/scripts ]]; then
  ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
else
  ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
fi

SRC="$ROOT/skills"
DESTINATIONS=(".claude/skills" ".cursor/skills")

if [[ ! -d "$SRC" ]]; then
  echo "skills/ directory not found at $SRC — nothing to sync." >&2
  exit 1
fi

for dest_rel in "${DESTINATIONS[@]}"; do
  dest="$ROOT/$dest_rel"
  mkdir -p "$dest"

  for skill_dir in "$SRC"/*/; do
    skill_name="$(basename "$skill_dir")"
    # Only sync directories that contain a SKILL.md
    if [[ ! -f "$skill_dir/SKILL.md" ]]; then
      echo "Skipping $skill_name (no SKILL.md found)"
      continue
    fi

    target="$dest/$skill_name"
    rm -rf "$target"
    cp -r "$skill_dir" "$target"
    echo "Synced $skill_name → $dest_rel/$skill_name"
  done
done

echo "Skill sync complete."
