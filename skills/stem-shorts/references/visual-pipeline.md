# Visual pipeline — build-time, per-line visualization

`scripts/render_visuals.py` (copied from the 3 `assets/visual_*.py.template` files) turns
`visuals.spec.json` — **one entry per caption line** — into the images that line shows, all
computed for real with numpy/scikit-learn, never hand-drawn CSS/SVG icons and never a
per-*section* freeze. Run with the skills venv, not system python3 (scikit-learn/matplotlib
live there):

```bash
$HOME/.claude/skills/.venv/bin/python3 scripts/render_visuals.py
```

This replaced a per-section design (`plots.spec.json`, one plot per section, up to 7 lines
sharing one frozen image) after a real build showed 14 lines / ~60s staring at one static
picture. See `design-contract.md` § "The `continue` rule" for the constraint that prevents
that failure mode from recurring.

## `visuals.spec.json`

```json
{
  "lineCount": 43,
  "seed": 7,
  "size": 760,
  "scale": 2,
  "dataset": { "kind": "blobs", "n": 150, "centers": [[-2.0, 0.0], [2.0, 0.0]], "spread": 1.1 },
  "datasets": {
    "with-outlier": { "kind": "blobs", "n": 150, "centers": [[-2.0, 0.0], [2.0, 0.0]],
                       "spread": 1.1, "extra_points": [[0.5, 6.0]] }
  },
  "lines": [
    { "line": 1, "kind": "plot", "algo": "kmeans" },
    { "line": 2, "kind": "annotated", "algo": "fuzzy-cmeans",
      "callout": { "target": [0.7, 0.3], "text": "auto" } },
    { "line": 3, "kind": "split",
      "left": { "algo": "kmeans", "label": "K-Means" },
      "right": { "algo": "fuzzy-cmeans", "label": "Fuzzy C-Means" } },
    { "line": 4, "kind": "continue", "formula": "kmeans-argmin" }
  ]
}
```

| Field | Meaning |
|---|---|
| `lineCount` | Total caption lines — the validator requires an entry for every line `1..lineCount`, no gaps, no line outside that range |
| `seed` | Global RNG seed — same seed, same dataset, same output bytes |
| `size` | Visual zone size in CSS px (760, per design-contract.md) |
| `scale` | Output multiplier — `size * scale` = actual PNG pixel dimensions (2 → 1520×1520) |
| `dataset` | The default dataset (key `"shared"` internally), generated **once**, used by every line unless overridden — required for cross-line comparability. Only `kind: "blobs"` exists today (Gaussian clusters around `centers` with std-dev `spread`); optional `extra_points: [[x,y], ...]` appends fixed (non-random) points, e.g. a single outlier for a sensitivity demo |
| `datasets` | Optional named alternates for lines that deliberately show a different scenario (an outlier, a 3-cluster example) — each is its own axis-limit scope, see "Shared framing" below |
| `lines[].line` | 1-indexed caption line number this entry belongs to |
| `lines[].kind` | One of: `plot`, `annotated`, `split`, `bars`, `flow`, `card`, `quantize`, `segment`, `image`, `continue` — see "Kinds" below |
| `lines[].dataset` | Name of a `datasets` entry to use instead of the default `shared` dataset |
| `lines[].formula` | Optional, independent of `kind` — an id from `math.spec.json`. A `continue` line can still change the formula while the visual holds |

## Kinds

Every kind shares one canvas contract (`visual_draw.py`'s `_new_fig`/`_save`): pure black
background, the same figure size, same palette. This is what keeps 40+ different pictures
in one video reading as one continuous piece rather than a slideshow.

| Kind | What it draws | When to use |
|---|---|---|
| `plot` | One algorithm state (still) or a crossfading sequence (`states: N`) | A line describing what an algorithm *is* or *does* |
| `annotated` | A `plot`, plus one circled point with a leader line and a text label | A line that makes a claim about one specific point or region — see "Callouts" below |
| `split` | Two independent panels side by side, each its own algorithm/dataset/state | A line comparing A vs B directly |
| `bars` | Horizontal labelled bars | A line with a quantitative comparison (speed, count) |
| `flow` | Boxes + arrows, optional loop-back arrow | A line describing a procedure ("lặp qua hai bước: ... rồi ...") |
| `card` | Large serif text, cyan (accent), centered | A line that is a statement, not a data point |
| `quantize` | Before/after image pair — real K-Means color quantization | An "image compression" application line — computed, not illustrated |
| `segment` | Before/after image pair — real K-Means vs Fuzzy C-Means run on pixel intensity | A "fuzzy boundary" application line (e.g. medical imaging) — same maths as the scatter plots, just in 1-D intensity space instead of 2-D coordinates |
| `image` | An externally generated (AI) image, dropped onto the shared black canvas | Only for a line about a real-world application that genuinely cannot be computed — see "When to reach for `image`" below |
| `continue` | Renders nothing; holds the previous line's image | Capped at 2 consecutive lines by the validator — see design-contract.md |

## Callouts (`annotated`)

```json
{ "line": 9, "kind": "annotated", "algo": "fuzzy-cmeans",
  "callout": { "target": [0.7, 0.3], "text": "auto" } }
```

`target` is either:
- `"most-ambiguous"` — the point whose membership row is closest to a uniform split (the
  point the algorithm is least sure about)
- `[0.7, 0.3]` — the point whose real membership is closest to that ratio
- `"outlier"` — the point furthest from the dataset centroid
- `"centroid"` — the point nearest a cluster center

`text: "auto"` generates the label from the point's **actual** membership values (e.g.
`"68% A · 32% B"`) — never hardcode a percentage a callout is meant to demonstrate; if the
real number differs from what the caption line claims, that's a signal the line is wrong,
not the visual.

`callout.reference: { algo, ... }` lets a *hard*-clustering frame (K-Means) pick its point
using a *different* algorithm's membership matrix (Fuzzy C-Means) — this is what makes a
claim like "K-Means says 100%, but the same point is really 68/32" visually provable: same
point, same dataset, two lines, two pictures.

Label placement (`_label_anchor` in `visual_draw.py`) scores 8 compass directions around the
point for how many other data points sit nearby and picks the emptiest, then requires the
label's full text block — not just its anchor — to clear both the circled point and the
frame edge. Getting this wrong was a real bug (labels clipped at the edge, or drifting back
over the very point they described) found only by rendering and looking, not by reading the
code — see "Verify by looking" below.

## `split`

```json
{ "line": 3, "kind": "split",
  "left": { "algo": "kmeans", "label": "K-Means" },
  "right": { "algo": "fuzzy-cmeans", "dataset": "with-outlier", "label": "..." } }
```

Both panels share one axis limit, computed as the max of whichever datasets the two panels
use — a per-panel limit would let one side silently zoom relative to the other, and any
apparent difference could just be that, not the algorithms. Panel labels wrap at 15
characters; an unwrapped label at 44% of frame width runs into its neighbour (verified bug,
fixed by adding `wrap()`).

## `quantize` / `segment` — application lines, computed not illustrated

Both stand in for "real-world application" lines that earlier drafts of this pipeline
planned to cover with an AI-generated image. In practice, image compression and fuzzy image
segmentation are *both* literally K-Means / Fuzzy C-Means running on pixel data instead of
2-D points — `quantize_colors()` runs the same manual K-Means used for scatter plots, in
3-D RGB space over pixels; `segment_intensity()` runs both `kmeans_states`/
`fuzzy_cmeans_states` on a 1-D intensity column. **Before reaching for `image` on an
application line, check whether the application is actually the algorithm running on
different data** — it usually is, and a computed result is strictly better than an
illustration of one.

## When to reach for `image`

Only for a line whose subject cannot be expressed as a computation on the video's dataset —
a genuinely qualitative real-world scene (e.g. "phân khúc khách hàng" as a retail scene,
rather than as a clustering result — prefer the clustering result when it's available, per
`quantize`/`segment` above). `scripts/gemini_image.py.template` generates and caches these
by an `id`, keyed to a style-locked prompt prefix (deep slate navy, thin cyan linework, no text)
so an AI frame doesn't read as a different video. **Free-tier Gemini image quota is
commonly 0** (verified 2026-08-01 against `gemini-3.1-flash-image`,
`gemini-2.5-flash-image`, `imagen-4.0-fast-generate-001` — all `429`) — don't assume this
kind is available without checking quota first, and prefer a computed alternative whenever
one exists.

## Shared framing

One axis limit **per dataset name**, computed once from that dataset and reused by every
line that uses it — never per-line. A per-line limit would make the point cloud silently
zoom between lines, which reads as a scene cut. A line that opts into its own `dataset`
(an outlier demo, a different scenario) gets that dataset's own limit; folding a deliberate
far-flung outlier into the shared limit would shrink every other line's plot to
accommodate one frame — verified while tuning the outlier line in
`kmeans-vs-fuzzy-cmeans` (see "A claim must be measured, not assumed" below).

## Determinism

Verified (2026-08-01): running `render_visuals.py` twice against the same spec produces
byte-identical PNGs. This works because:
- `np.random.default_rng(seed)` is used for both dataset generation and any
  algorithm-internal randomness, never bare `np.random`
- matplotlib figures never embed a timestamp when `savefig()` is called without
  `metadata=` kwarg
- `kind: "image"` files are cached by `id` under `assets/images/` and never regenerated
  once present — the model itself is not deterministic, but a build is, because it reuses
  the cached bytes

```bash
$HOME/.claude/skills/.venv/bin/python3 scripts/render_visuals.py
cp -r assets/visuals /tmp/visuals-run1
$HOME/.claude/skills/.venv/bin/python3 scripts/render_visuals.py
diff -rq assets/visuals /tmp/visuals-run1 && echo DETERMINISTIC
```

## Validator

`render_visuals.py` fails the build (not just warns) before rendering anything, for:
- Missing or duplicate `line` entries, or entries outside `1..lineCount`
- More than 2 consecutive `continue` lines
- `kind: "image"` with no `prompt`
- `formula` referencing an id not in `math.spec.json`
- Any text the entry will draw containing a character missing from the embedded serif's
  cmap (`missing_glyphs()`) — this is what caught a `→` (U+2192) typo that would otherwise
  have shipped as a ▯ box in the rendered video, found only by looking at the frame

A spec error caught here costs a second; the same error caught in a snapshot costs a full
render.

## Adding a new algorithm

Add a function `<name>_states(X, ..., seed, max_states) -> list[state]` in
`visual_algorithms.py`, register it in `render_visuals.py`'s `build_states()`. A "state" is
whatever the draw code needs — for `kmeans` it's `{"labels": ..., "centers": ...}`, for
`fuzzy-cmeans` it's `{"U": ..., "centers": ...}`. `visual_draw.py`'s `point_colors()`
already handles both shapes generically (hard labels → flat palette color, soft `U` →
blended color) — a genuinely new state shape needs its own branch there.

Both existing algorithms are hand-implemented in numpy rather than via scikit-learn,
because the video's teaching point is *watching the iteration happen* — a library that
only returns the final fit can't produce that.

## Adding a new `kind`

Add a draw function to `visual_draw.py` following the shared canvas contract
(`_new_fig`/`_save`, `BG`/`FG`/`ACCENT`/`PALETTE` constants), wire it into
`render_visuals.py`'s per-line dispatch (the `if/elif kind == ...` chain), add the kind to
`KNOWN_KINDS`. If it draws any spec-authored text, run it through `vd.wrap()` and make sure
the validator's `spec_text()` extracts that text for the glyph check.

## Dataset overlap matters (for `plot`/`annotated`/`split` on clustering data)

If the clusters are too well-separated, hard and soft clustering produce visually identical
results and the video's core argument (their difference) disappears. Verified working
starting point: `centers: [[-2, 0], [2, 0]], spread: 1.1` — leaves a handful of points from
each cluster inside the other's territory, which is exactly where Fuzzy C-Means's blended
color shows up and K-Means's hard boundary does not.

## A claim must be measured, not assumed

A caption line asserting something visual ("một điểm nhiễu kéo lệch cả tâm cụm") is a
factual claim about the algorithm's output on this exact dataset — verify it numerically
before building the visual, the same way you'd verify a bug's root cause before fixing it.

Concrete case from `kmeans-vs-fuzzy-cmeans`: the original line claimed an outlier "pulls
the cluster center off." Measured: the shift was 0.05 against a data spread of 5.58 (~1%)
— invisible, and the claim was false. Tried shrinking the dataset to make the effect
visible; measured again and found the shift-to-frame ratio holds constant (~3.4%) at any
outlier distance, because pushing the outlier further away grows the axis limit by the same
factor — so no dataset size fixes it. What *is* real and measurable: K-Means still assigns
the outlier 100% to one cluster, while Fuzzy C-Means's membership for it comes out close to
50/50 (genuine uncertainty). The line was rewritten to claim that instead. Don't ship a
callout or a caption whose number you haven't printed and checked.

## Verify by looking

`render_visuals.py` exiting 0 means the spec was internally consistent — it does not mean
the output looks right. Real bugs found only by rendering a full contact sheet and viewing
it at actual pixel size (not just skimming code):
- `split` panel labels overlapping/running off-frame before `wrap()` was added
- `flow` box text overflowing a fixed box height before boxes were made to grow with content
- A `flow` loop-back arrow rendering as a squared bracket, not an arrow, with
  `connectionstyle="bar"` — fixed with `arc3`
- `annotated` callout text clipped at the frame edge, or drifting back over its own point
- `segment`'s output filling the frame with saturated color instead of a black-based scale
  — read as a different video next to the scatter plots around it

Always regenerate a contact sheet and look at it after a spec or renderer change that
touches text layout, color, or framing — don't conclude "looks right" from the renderer
exiting cleanly.
