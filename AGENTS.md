# AGENTS.md — install the ui-ux-dynamic-learning skill

This repo **is** a Claude Code skill (plus a fetch/slice helper). When a user asks
to "install this skill" / "add ui-ux-dynamic-learning", an agent should perform the
install below directly.

## What gets installed

A skill folder `ui-ux-dynamic-learning/` containing:
- `SKILL.md` — the skill definition + the gather-and-learn pipeline.
- `scripts/fetch-refs.sh` — Behance/Pinterest: gallery-dl download + ffmpeg slice + shuffle.
- `scripts/slice-dir.sh` — slice a folder of curl'd images (Dribbble) + shuffle.

## Where

Default **global** (all projects): `~/.claude/skills/ui-ux-dynamic-learning/`
Project-local: `<project>/.claude/skills/ui-ux-dynamic-learning/`

## Install steps

```bash
DEST=~/.claude/skills/ui-ux-dynamic-learning        # or ./.claude/skills/ui-ux-dynamic-learning
mkdir -p "$DEST/scripts"
cp SKILL.md "$DEST/SKILL.md"
cp scripts/*.sh "$DEST/scripts/"
ls "$DEST" "$DEST/scripts"
```

If a `ui-ux-dynamic-learning` skill already exists at the destination, confirm with
the user before overwriting.

## One-line install

```bash
git clone https://github.com/arielfikru/ui-ux-dynamic-learning /tmp/ui-ux-dynamic-learning && \
mkdir -p ~/.claude/skills/ui-ux-dynamic-learning/scripts && \
cp /tmp/ui-ux-dynamic-learning/SKILL.md ~/.claude/skills/ui-ux-dynamic-learning/ && \
cp /tmp/ui-ux-dynamic-learning/scripts/*.sh ~/.claude/skills/ui-ux-dynamic-learning/scripts/ && \
echo "installed -> ~/.claude/skills/ui-ux-dynamic-learning"
```

## Runtime prerequisites

Needed when the skill actually fetches references:
- Playwright MCP (browser) for searching.
- `gallery-dl`, `ffmpeg` (+`ffprobe`), `python3`:
  ```bash
  ffmpeg -version || brew install ffmpeg
  command -v gallery-dl || brew install gallery-dl
  ```

## Notes

- The skill is **greenfield-only**: if the project already has an existing UI /
  design system, the agent should follow that instead of fetching references.
- It studies real screens for inspiration/structure — not 1:1 copying.
- Source of truth: https://github.com/arielfikru/ui-ux-dynamic-learning
