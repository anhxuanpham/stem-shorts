# Design contract — 4-zone layout, colors, fonts, motion

House style: GlassBox/Manim ("Cool STEM" palette — deep slate-navy background, serif type,
sky-cyan accent, real-computed visuals + LaTeX formulas) — replaces the earlier 3-zone
neon/robot-mascot house style. This
is the fixed contract every video in a project follows (compare and single mode alike) —
copy verbatim into a new project's root `DESIGN.md` via `assets/DESIGN.md.template` when
bootstrapping, never rewrite it per topic.

## Colors

| Token          | Value     | Use                                                  |
| -------------- | --------- | ----------------------------------------------------- |
| `--bg`         | `#0A0F1A` | Root background (deep slate navy)                     |
| `--accent`     | `#5CC8FF` | Section title, formula, callout arrows/labels          |
| `--fg`         | `#E8EEF5` | Body caption text, visual labels                       |
| `--fg-dim`     | `#6B7688` | Channel eyebrow, raw/unclustered data points            |
| `--plot-a`     | `#FFB454` | Cluster/class A across every visual in the video        |
| `--plot-b`     | `#FF6E9C` | Cluster/class B across every visual in the video        |
| `--plot-c`     | `#A8E05F` | Optional 3rd cluster/class (k>2 plots only)             |

Teaching convention: **the accent (cyan) is reserved for the section title, the formula, and
callout chrome (arrows, circled points, panel labels)** — never used to color a cluster/class
inside a visual. Cluster colors must stay consistent across every visual in the same
video — changing them between lines breaks the viewer's ability to compare visually.

## Typography

- **Noto Serif** — section title, body caption, and text drawn *inside* visuals (labels,
  cards, bar charts — see `references/visual-pipeline.md`). Embedded via explicit
  `@font-face` + `unicode-range` (vietnamese + latin subsets) in `<head>` — **not** a Google
  Fonts `<link>` (trips `google_fonts_import` lint) and **not** a bare `font-family` name
  (drops Vietnamese tone-mark glyphs U+1EA0-1EF9). Copy the exact `@font-face` block from
  either template HTML in `assets/` — do not hand-write it.
  - **Verified source files**: `/usr/share/fonts/truetype/noto/NotoSerif-Regular.ttf`
    (589KB) + `NotoSerif-Bold.ttf` (612KB) — cmap covers 100% of Vietnamese diacritics
    (2840 glyphs, tested against a hard sentence with ệ/ợ/ẫ/ỗ/ừ/ữ, 0 missing). It does
    **not** cover every Unicode symbol — `→` (U+2192) is a documented gap. Any text a
    Python visual will draw must be checked against this font's cmap before render, not
    assumed safe; `visual_draw.py.template`'s `missing_glyphs()` does this automatically
    and the renderer's validator fails the build on a hit — see `visual-pipeline.md`.
  - **Embedding: copy both TTF files into the video's `assets/fonts/`, reference by
    relative path** in `src: url(...)`. Not base64 — base64 would bloat `index.html` by
    ~1.6MB for no benefit a relative path doesn't already give.
- **JetBrains Mono, weight 700** — eyebrow tag (`#eyebrow`, synced from `CHANNEL` in root
  `.env` by `assets/sync-channel.mjs`). Same embedding rule applies, unchanged from the
  previous house style.
- **Formula (MathJax SVG)** — no system font dependency. MathJax embeds glyph paths
  directly into the SVG, fully self-contained.
- Sizes: section title 60px weight 700. Body caption 54px (measured: 3 lines render ~220px
  tall, fits the zone exactly). Eyebrow 22px, uppercase, tracked +0.14em.
  - **If bumping body caption to 60px**: the same content measures ~224px tall — **overflows
    the 220px box by ~4px**. Widen `#caption-zone`'s height first; don't just change
    `font-size`.

## Layout (1080×1920, canvas center x=540)

Four fixed vertical zones — only content inside each zone changes between topics/lines, not
zone position or size.

| Zone | id | y | Size | Content |
|---|---|---|---|---|
| Eyebrow | `#eyebrow` | 130–160 | 860×30, left 110 | Channel tag, mono 22px, `--fg-dim`, centered |
| Section title | `#section-title` | 200–280 | 840×80, left 120 | Serif 60px `--accent`, centered |
| Body caption | `#caption-zone` | 320–540 | 840×220, left 120 | Serif 54px `--fg`, centered |
| Visual | `#visual-zone` | 590–1350 | 760×760, left 160 | PNG@2x from the Python pipeline — one specific to **this caption line**, not the section it's in |
| Formula | `#formula-zone` | 1390–1520 | 840×130, left 120 | Inline MathJax SVG, `--accent`, centered |

Ends at y=1520, 20px clear of `SAFE_BOTTOM` (y=1540). The visual occupies 40% of frame
height — matching the GlassBox reference's visual weight.

**Zone 4 changed name and scope from the previous revision of this contract**: it was
`#plot-zone`, holding one algorithm plot per *section* (up to 7 lines sharing one frozen
image). It is now `#visual-zone`, holding one of 8 kinds of image per *line* — see
`references/visual-pipeline.md`. This is the single largest change in this revision; it
exists because per-section assignment produced videos where a viewer stared at one static
picture for 40–60 seconds while 10+ lines of narration played over it.

## Safe zone (platform UI overlays)

TikTok/Reels/FB in-feed chrome overlays the raw frame — fix with symmetric padding/vertical
clearance, never by shifting the composition's horizontal center.

| Constant          | Value | Meaning                                                    |
| ------------------ | ----- | ---------------------------------------------------------------- |
| `SAFE_MARGIN`      | 120px | Minimum clearance from left/right edge (symmetric)             |
| `SAFE_BOTTOM`      | 380px | Clearance from bottom edge (caption/username/progress band)    |
| horizontal center  | 540   | Every zone stays centered here                                 |

**No exception**: every piece of informational content (title, caption, visual, formula)
must sit above y=1540. Both the visual and the formula are teaching content, so neither may
be obscured by platform chrome.

## The `continue` rule (replaces the old empty-zone/freeze rule)

Not every line needs its own visual — but unlike the previous per-section contract, holding
the prior line's image is now an **explicit, capped choice**, not the default for any line
that doesn't opt out:

- A line's `kind: "continue"` in `visuals.spec.json` holds whatever image the previous line
  left on screen. `render_visuals.py`'s validator **hard-fails the build** at more than 2
  consecutive `continue` lines — this cap is the fix for the exact failure mode the old
  per-section design had (a video with 14 lines / ~60s on one frozen plot). If a stretch of
  narration genuinely has nothing new to show, that is a sign those lines need a `card` or
  `bars` visual, not a longer freeze.
- Every other `kind` renders its own image for that line, always. There is no per-line
  equivalent of "section has no plot" — a line either shows something new or explicitly
  `continue`s, and `continue` is bounded.
- Formula visibility is tracked **independently of the visual** and independently per line:
  a line's `formula` field names a formula id (fades the zone in / crossfades to that
  formula) or is absent (fades the zone out). A `continue` line can still change the
  formula (e.g. swapping from `kmeans-J` to the `argmin` form while the plot underneath
  holds still) — see `visual-pipeline.md`.

## Caption structure (required wrapper)

Each `.caption-line` (a flex container, one line visible at a time) must wrap its mixed
text + `<span class="kw">` content in a single `.caption-line-text` child:

```html
<div class="caption-line" id="line-4"><span class="caption-line-text">K-Means minimizes the <span class="kw">sum of squared distances</span> to each cluster center</span></div>
```

Without this wrapper, the browser splits bare text runs and `.kw` spans into separate
anonymous flex items that each word-wrap independently — breaking into vertical columns
instead of normal wrapping, especially on longer lines. When a comma/period/exclamation
follows a keyword immediately, fold it into the `<span class="kw">` (e.g. `MICROSOFT,`) —
`.kw`'s 8px margin otherwise leaves an ugly gap before the punctuation. `showLine()` still
queries `document.querySelectorAll(id + " .kw")` normally regardless of the wrapper.

Two more requirements around `.kw`, both confirmed by direct rendering bugs (2026-08-01):

- The caption text must carry a literal U+00A0 (non-breaking space) immediately
  before/after every `<span class="kw">`, not a regular space — build the text with a
  small `withNbsp()` helper (see `visual-pipeline.md`) rather than typing `&nbsp;` by hand
  across dozens of lines.
- Never animate `.kw` with `transform` (`scale`/`rotate`/`translate`). HyperFrames' render
  pipeline drops `.kw`'s margin whenever the element has an *active* transform at capture
  time — this is timing-dependent (only during the ~0.1–0.3s a transform tween is actually
  playing on it), not something a plain browser reproduces, and it happens regardless of
  whether the transform sits on `.kw` itself or a nested wrapper span. Use a paint-only
  property for the keyword emphasis pulse instead — the templates animate `text-shadow`
  (0 → 16px glow, yoyo) rather than `scale`.

## Motion

- **Section title**: fade + y 12→0, `power3.out`, 0.4s, on entering a new section.
- **Body caption**: one line visible per beat window; enters with `spring-pop-entrance`
  (y:24→0 + fade, `power3.out`, 0.35s), exits with fast fade+lift (`power2.in`, 0.2s).
- **Visual**: crossfade `opacity` between two adjacent images, `power1.inOut`. A still-to-
  still transition (most lines) is 0.3s. A multi-frame line (an animated sequence, e.g. a
  convergence run) crossfades its own frames at 0.12–0.2s per step, spread evenly across
  that line's own time window — never across a whole section, since a line now owns its
  window directly. A `continue` line performs no visual tween at all — the image already
  on screen is untouched, not re-faded.
- **Formula**: fade + scale 0.96→1, `power3.out`, 0.4s on entry; fade on exit. Independent
  timeline from the visual — see the `continue` rule above.
- **Ambient**: a soft glow behind the visual breathes gently, `repeat` computed as
  `Math.max(0, Math.floor(duration/cycle) - 1)` — **`floor`, not `ceil`** (`ceil` overshoots
  `data-duration` and trips the `gsap_repeat_ceil_overshoot` lint).
- **No shader transitions** — one continuous scene, all beats are internal phase changes on
  one timeline, not scene cuts.

## Do's and don'ts

- Do keep the 4-zone layout byte-for-byte identical across topics — only text, visual
  content, and formula change per video.
- Do keep every zone's content within the safe zone, centered on x=540, above y=1540.
- Don't add a 5th zone or reorder the four zones.
- Don't animate more than one caption line at a time — line-by-line, never word-by-word.
- Don't let the visual and the formula say the same thing — the visual is intuition, the
  formula is precision. They complement each other, not repeat each other.
- Don't change the dataset seed between lines in the same video — it breaks every visual's
  comparability to every other (compare mode relies on the same dataset across algorithms;
  single mode relies on it across the same algorithm's states).
- Don't let more than 2 consecutive lines `continue` — see the `continue` rule above.
