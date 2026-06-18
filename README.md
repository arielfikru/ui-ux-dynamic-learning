# ui-ux-dynamic-learning skill

A [Claude Code](https://claude.com/claude-code) **skill**: when asked to build a
UI/UX **from scratch** with no reference, the agent pulls **real references from the
web** (Behance / Dribbble / Pinterest), studies actual screens, and designs informed
by them — instead of inventing generic layouts from imagination.

Two guardrails baked in:

- **Only greenfield.** If the project already has an existing UI (design system,
  component library, theme tokens, established screens), the agent **follows and
  extends that** instead of fetching references.
- **Random + curated projects.** The set is ~2 random picks (anti-top-bias) plus
  up to 3 the agent curates after scanning the results — max 5 total.
- **Skip presentation slides.** Behance case-study boards interleave real mockups
  with non-UI graphics (covers, color-palette specs, typography specs, user-flow
  diagrams, text blurbs). Those are **discarded, not counted** — the agent reads
  another piece until it has enough real UI screens.

## What's inside

- **`SKILL.md`** — the gather-and-learn pipeline: search → pick (not the top, random)
  → download → slice → shuffled sample → read + filter slides → synthesize patterns.
- **`scripts/fetch-refs.sh`** — Behance/Pinterest: gallery-dl download, slice tall
  boards (ffmpeg), emit a shuffled `queue.txt`.
- **`scripts/slice-dir.sh`** — slice a folder of already-downloaded images (Dribbble
  shots fetched via Playwright + curl, since gallery-dl has no Dribbble extractor).

Sources: **Behance** (gallery-dl, tall boards), **Pinterest** (gallery-dl search/board),
**Dribbble** (Playwright collects image URLs → curl → `slice-dir.sh`).

## Prerequisites

- Browser via the **Playwright MCP** (for searching Behance/Dribbble).
- `gallery-dl`, `ffmpeg` (+`ffprobe`), `python3`.

```bash
brew install gallery-dl ffmpeg          # macOS
# pipx install gallery-dl; apt-get install ffmpeg   # Linux
```

## Install

```bash
git clone https://github.com/arielfikru/ui-ux-dynamic-learning
mkdir -p ~/.claude/skills/ui-ux-dynamic-learning/scripts
cp ui-ux-dynamic-learning/SKILL.md ~/.claude/skills/ui-ux-dynamic-learning/
cp ui-ux-dynamic-learning/scripts/*.sh ~/.claude/skills/ui-ux-dynamic-learning/scripts/
# or per-project: copy into <project>/.claude/skills/ui-ux-dynamic-learning/
```

See `AGENTS.md` for the agent-driven install runbook.

## License

MIT
