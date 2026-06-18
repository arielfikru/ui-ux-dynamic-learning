---
name: ui-ux-dynamic-learning
description: >-
  When asked to design or build a UI/UX (an app screen, dashboard, landing page,
  onboarding flow, component layout, etc.) and the user gives NO reference,
  mockup, or "use my style" instruction, do NOT design from imagination alone —
  first pull REAL references from the web (Behance, Dribbble) for the relevant
  product type, study actual UI screens, then design informed by them. Use this
  whenever a UI/UX build/redesign request lacks any provided visual reference.
  It searches, downloads (gallery-dl), slices long case-study boards into pieces,
  randomly samples them, READS the screens — and crucially SKIPS presentation /
  explanation slides (covers, color-palette specs, typography specs, user-flow
  diagrams, tool lists, plain-text blurbs, conclusions) which are NOT UI, picking
  another piece instead — then synthesizes concrete patterns to guide the design.
  ONLY for building a UI/UX from scratch (greenfield). If the project ALREADY has
  an existing UI — a design system, component library, theme tokens, or
  established screens/style — do NOT pull external references; follow and extend
  the existing UI instead. Also skip when the user provides their own reference,
  asks for purely original/secret work, or is offline.
---

# ui-ux-dynamic-learning — design from real references, not imagination

When the brief is "build me a UI/UX for X" with no reference attached, an agent
inventing layout/hierarchy/color from scratch tends to produce generic, templated
results. Instead: **go look at how real designers solved the same product**, study
a handful of actual screens, extract patterns, then design. This skill is the
gather-and-learn loop.

## When to use / not

- **Use** when: building a UI/UX **from scratch (greenfield)** — no existing design
  in the project — and the request carries NO provided reference, mockup, or
  personal style, and you have internet access.
- **Don't use** when:
  - **The project already has an existing UI** — a design system, component library
    (e.g. a `ui/` kit, shadcn, MUI, a theme/tokens file), or established screens/style.
    Then **follow and extend the existing UI**: reuse its components, tokens, spacing,
    and conventions. Consistency beats external inspiration. Do not fetch references.
  - The user supplies their own reference/design system, wants deliberately
    original/confidential work, or is offline. Then design directly.

## Step 0 — check for an existing UI first (gate)

Before reaching for the web, scan the project: a component library / `components/ui`,
a design-tokens / theme file, Tailwind/theme config, or existing screens that set a
visual language. **If any exists, stop and follow it** — this skill does not apply.
Only proceed to the pipeline below when the UI is genuinely new (from 0).

## Prerequisites

- Browser via the **Playwright MCP** (navigate/evaluate) for searching.
- **gallery-dl** (`brew install gallery-dl` / `pipx install gallery-dl`) to download.
- **ffmpeg** (with ffprobe) + **python3** for slicing + random sampling.
- Bundled helper: `scripts/fetch-refs.sh` (download + slice + shuffled sample).

## Pipeline

1. **Turn the brief into a product-type query.** Be concrete:
   "anime streaming app", "crypto wallet dashboard", "B2B analytics dashboard",
   "food delivery app", "fintech onboarding". Add "app" / "dashboard" / "web".

2. **Search Behance via Playwright MCP** (Dribbble as alt):
   ```
   browser_navigate  https://www.behance.net/search/projects?search=<query>
   browser_evaluate  () => [...document.querySelectorAll('a[href*="/gallery/"]')]
                       .map(a => a.href.match(/\/gallery\/\d+\/[^/?#]+/)?.[0])
                       .filter(Boolean).filter((v,i,a)=>a.indexOf(v)===i).slice(0,12)
   ```
   Collect ~10-12 project URLs (prefix `https://www.behance.net`).

3. **Pick projects — NEVER just the top results.** The first hits are SEO/popularity
   biased and repetitive. Randomly choose **2-3** projects from across the list
   (e.g. shuffle and take 3, or hand-pick varied styles). Avoid index 0 by default.

4. **Download + slice + shuffle** with the helper:
   ```bash
   bash scripts/fetch-refs.sh /tmp/uiref <url1> <url2> <url3>
   ```
   It gallery-dl's each project, slices the (often very tall) boards into ~700px-wide
   bands, and writes a **shuffled** list of all piece paths to `/tmp/uiref/queue.txt`.

5. **Read down the shuffled queue, filtering as you go.** For each piece, judge:
   **is this an actual UI screen, or a presentation slide?** (rubric below.)
   - Real UI screen → study it, count it.
   - Presentation/explanation slide → **DISCARD, do not count**, read the next piece.
   Keep going until you have **~6-8 real UI screens** studied (across the projects).

6. **Synthesize concrete patterns** and state which projects informed them:
   layout & grid, navigation pattern (bottom tabs / sidebar / top), color system
   (light vs dark, accent), key components (cards, carousels, chips, CTAs), spacing,
   typography, and any domain motifs. THEN design, adapting — never copying 1:1.

## What counts as a UI screen vs a slide (the filter)

Behance boards interleave real mockups with presentation graphics. **Only real
screens count.**

**COUNT (real UI):** phone/desktop mockups showing actual app screens; home/feed,
detail, player, login/signup, onboarding cards, dashboards, settings, checkout —
the interface itself (even in a device frame or wireframe).

**SKIP (not UI — discard, pick another):**
- Cover / title / hero slides ("ProjectName — Anime streaming app", author, tools used)
- Color-palette specs (swatches + hex codes)
- Typography specs ("Aa", font name, H1/H2 sizes)
- User-flow / sitemap / wireflow **diagrams** (boxes + arrows)
- Layout-structure / spacing / grid annotation slides
- Mood boards, plain-text paragraphs, section dividers ("01 Introduction"), conclusions
- Pure decoration / illustration with no interface

If a piece is half-screen/half-text, count it only if a usable screen is clearly visible.

## Randomization rules

- Don't always read the top of the search, the first project, or the first slice.
- Use the shuffled `queue.txt`; pull from the top of the SHUFFLE, not the board order.
- Across a session, vary projects so you don't keep re-studying the same one.

## Output before building

Give a short **"References studied"** note: the 2-3 projects (titles/URLs), how many
real screens you used, and the synthesized patterns. Then build, citing which
pattern came from where when it matters. Keep it inspiration, not plagiarism.

## Notes

- These references are for learning/structure, not 1:1 copying; respect copyright and
  don't reproduce someone's exact visuals or assets.
- Behance case-study boards are single very-tall images — that's why slicing +
  per-piece filtering matters. Dribbble shots are smaller and usually one screen each.
