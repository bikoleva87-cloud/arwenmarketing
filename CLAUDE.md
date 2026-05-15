# Arcads-specific session rules

## First-time setup

If `.env` is absent, run `./scripts/setup.sh` (or walk through the manual steps in `shared/CLAUDE.md`).
If `MASTER_CONTEXT.md` is absent, copy `MASTER_CONTEXT.template.md` to `MASTER_CONTEXT.md`.

## Authentication

- **API base:** `https://external-api.arcads.ai`
- **Auth:** HTTP Basic via `ARCADS_BASIC_AUTH` (pre-encoded `Basic ...` header) or `ARCADS_API_KEY` as Basic username
- Validate setup: `./scripts/check-arcads-env.sh`

## Every session

1. Read `MASTER_CONTEXT.md` for brand guidelines, credit costs, and accumulated learnings.
2. Use the skills in `.claude/skills/`:
   - `arcads-external-api` — API calls, prompts, and polling
   - `generate-youtube-thumbnail` — YouTube thumbnail batch generation via Nano Banana 2
3. If `MASTER_CONTEXT.md` has empty fields, ask the user once and write the values back.

## Generation rules

- Always present credit cost estimates before generating (approximations only; direct users to the Arcads platform for exact pricing).
- Log all generation calls to `logs/arcads-api.jsonl`.
- Never skip the approval gate when dialogue or expensive video models are involved.

## After significant changes

Append a dated entry to `MASTER_CONTEXT.md` under Changelog.

## Skill edits

Edit canonical source under `skills/`. Run `./scripts/sync-skill.sh` to propagate to `.claude/skills/` and `.cursor/skills/`.
