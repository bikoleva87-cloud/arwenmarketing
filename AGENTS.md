# Agent Instructions

This repository enables AI coding agents to generate video and image assets via the Arcads API.

## Initial setup

If `.env` or `MASTER_CONTEXT.md` are missing, direct the user to run `./scripts/setup.sh`.

## Session workflow

1. Read `MASTER_CONTEXT.md` for brand guidelines, credit expenses, and prior learnings.
2. Reference the skill files at `.claude/skills/` or `.cursor/skills/`.
3. Complete any blank fields in `MASTER_CONTEXT.md` — ask the user once and write the values back for future sessions.
4. Document significant changes with dated entries in the changelog.

## Technical details

- **API base:** `https://external-api.arcads.ai`
- **Auth:** HTTP Basic via `ARCADS_BASIC_AUTH` (pre-encoded `Basic ...` header) or `ARCADS_API_KEY` as Basic username
- Values in `.env` must be **single-quoted** (special chars: `{`, `[`, `*`)
- Verify setup: `./scripts/check-arcads-env.sh`

## Available skills

- `arcads-external-api` — main API reference (endpoints, auth, polling, asset routing, model guides)
- `generate-youtube-thumbnail` — YouTube thumbnail batch generation via Nano Banana 2

## This repo specifically

- **API:** Arcads external API (`https://external-api.arcads.ai`)
- **Auth:** HTTP Basic via `ARCADS_BASIC_AUTH` or `ARCADS_API_KEY`
- **Skills:**
  - `arcads-external-api` — main API reference
  - `generate-youtube-thumbnail` — YouTube thumbnail batch workflow
- **Setup check:** `./scripts/check-arcads-env.sh`
