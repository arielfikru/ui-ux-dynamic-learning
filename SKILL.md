---
name: ui-ux-dynamic-learning
description: >-
  When asked to design or build a UI/UX (an app screen, dashboard, landing page,
  onboarding flow, component layout, etc.) and the user gives NO reference,
  mockup, or "use my style" instruction, do NOT design from imagination alone —
  first pull REAL references from the web (Behance, Dribbble, Pinterest) for the
  relevant product type, study actual UI screens, then design informed by them. Use this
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

- Browser via the **Playwright MCP** (navigate/evaluate) for searching + Dribbble.
- **gallery-dl** (`brew install gallery-dl` / `pipx install gallery-dl`) — downloads
  **Behance** and **Pinterest** (it has NO Dribbble extractor).
- **ffmpeg** (with ffprobe) + **python3** + **curl** for download/slice/sample.
- Bundled helpers: `scripts/fetch-refs.sh` (gallery-dl download + slice + shuffle)
  and `scripts/slice-dir.sh` (slice a folder of already-downloaded images — used
  for Dribbble, which is fetched via Playwright + curl).

## Sources

| Source | Best for | Download path | Shape |
| --- | --- | --- | --- |
| **Behance** | full case studies, many screens | gallery-dl (project URL) | one VERY tall board → slice |
| **Dribbble** | polished single screens | Playwright collect img URLs → curl | one shot = one screen |
| **Pinterest** | broad mood/variety | gallery-dl (search/board URL) | single pins; noisy → filter hard |

Use 2 sources when you can (e.g. Behance for depth + Dribbble for polish). Pinterest
is highest-noise (lots of non-UI illustration/mood boards) — filter aggressively.

## Pipeline

1. **Turn the brief into a product-type query.** Be concrete:
   "anime streaming app", "crypto wallet dashboard", "B2B analytics dashboard",
   "food delivery app", "fintech onboarding". Add "app" / "dashboard" / "web".

2. **Collect candidates, then SELECT — random + curated, max 5 total.**
   First hits are SEO/popularity biased and repetitive. Build the project set from
   TWO pools, deduped, capped at **5 projects**:
   - **~2 random** picks from across the result list (diversity, anti-top-bias —
     don't default to index 0).
   - **up to 3 agent-curated** picks: scan the result titles/thumbnails (use a
     `browser_snapshot` or `browser_take_screenshot` of the grid) and deliberately
     choose the ones most relevant to the brief and most likely to be real app UI
     (right product type, polished screens — not branding/illustration projects).
   Result: 2–5 projects = some random for breadth + your best curated bets.

   **Behance** (via Playwright MCP):
   ```
   browser_navigate  https://www.behance.net/search/projects?search=<query>
   browser_evaluate  () => [...document.querySelectorAll('a[href*="/gallery/"]')]
                       .map(a => a.href.match(/\/gallery\/\d+\/[^/?#]+/)?.[0])
                       .filter(Boolean).filter((v,i,a)=>a.indexOf(v)===i).slice(0,12)
   ```
   → ~12 project URLs (prefix `https://www.behance.net`). Apply the selection
   rule above (random + curated, ≤5).

   **Dribbble** (no gallery-dl extractor — Playwright + curl):
   ```
   browser_navigate  https://dribbble.com/search/shots/popular?q=<query>
   browser_evaluate  () => [...document.querySelectorAll('img')]
                       .map(i => (i.currentSrc||i.src))
                       .filter(s => /cdn\.dribbble\.com\/.*\/(screenshots|userupload)/.test(s))
                       .filter((v,i,a)=>a.indexOf(v)===i).slice(0,15)
   ```
   → shot image URLs. Download a random ~8 with curl into a dir:
   ```bash
   mkdir -p /tmp/uiref/dribbble
   curl -sL -o /tmp/uiref/dribbble/shot01.jpg "<url1>"   # ...repeat for chosen URLs
   ```

   **Pinterest** (gallery-dl search/board URL directly — no Playwright needed):
   ```bash
   # search; or a specific board URL works too
   gallery-dl -D /tmp/uiref/dl/pinterest --range 1-12 \
     "https://www.pinterest.com/search/pins/?q=<query>%20app%20ui"
   ```
   (If Pinterest blocks anonymous access, add `--cookies-from-browser chrome`.)

3. **Download + slice + shuffle:**
   - **Behance / Pinterest** (gallery-dl):
     ```bash
     bash scripts/fetch-refs.sh /tmp/uiref <behance-url> <behance-url> \
       "https://www.pinterest.com/search/pins/?q=<query>%20ui"
     ```
   - **Dribbble** (already curl'd into a folder):
     ```bash
     bash scripts/slice-dir.sh /tmp/uiref/dribbble /tmp/uiref
     ```
   Both write/append a **shuffled** list of piece paths to `/tmp/uiref/queue.txt`.
   Behance boards get sliced into ~700px bands; Dribbble/Pinterest single images stay
   whole (one screen each).

4. **Read down the shuffled queue, filtering as you go.** For each piece, judge:
   **is this an actual UI screen, or a presentation slide?** (rubric below.)
   - Real UI screen → study it, count it.
   - Presentation/explanation slide → **DISCARD, do not count**, read the next piece.
   Keep going until you have **~6-8 real UI screens** studied (across the projects).

5. **Synthesize concrete patterns** and state which projects informed them:
   layout & grid, navigation pattern (bottom tabs / sidebar / top), color system
   (light vs dark, accent), key components (cards, carousels, chips, CTAs), spacing,
   typography, and any domain motifs. THEN design, adapting — never copying 1:1.

## What counts as a UI screen vs a slide (the filter)

Behance boards interleave real mockups with presentation graphics; Dribbble/Pinterest
return plenty of branding, logos, illustrations, and mood boards. **Only real
screens count** — on Pinterest especially, expect to discard most pins.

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
- (Dribbble/Pinterest) standalone logos, branding boards, icon sets, posters,
  3D renders, photos, infographics — no actual app interface

If a piece is half-screen/half-text, count it only if a usable screen is clearly visible.

## Randomization rules

- Don't always read the top of the search, the first project, or the first slice.
- Project set = ~2 random + up to 3 curated, ≤5 total (see step 2). Curated picks
  are your judgment; random picks guard against tunnel vision — keep both.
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
