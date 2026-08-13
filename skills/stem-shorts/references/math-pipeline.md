# Math pipeline — LaTeX formulas via MathJax, no LaTeX distro

`scripts/render-math.mjs` (copied from `assets/render-math.mjs.template`) turns a spec of LaTeX
strings into self-contained SVGs — no `texlive`/`pdflatex` install, no Manim, no system font
dependency. Uses `mathjax-full@3.2.2` from npm.

```bash
node scripts/render-math.mjs
```

## `math.spec.json`

```json
{
  "kmeans-J": "J = \\sum_{j=1}^{k} \\sum_{x_i \\in C_j} \\lVert x_i - c_j \\rVert^2",
  "fuzzy-J": "J_m = \\sum_{i=1}^{n} \\sum_{j=1}^{k} u_{ij}^{m} \\lVert x_i - c_j \\rVert^2"
}
```

Flat `{ id: latex }` map. `id` must match whatever the HTML references in `#formula-zone` for
that section. LaTeX strings are plain JS strings — escape backslashes (`\\sum`, not `\sum`).

## What MathJax supports

`AllPackages` is loaded, so standard AMS math (`\sum`, `\lVert...\rVert`, `\frac`, `\mathbf`,
subscripts/superscripts, Greek letters, etc.) all work without extra config. This is the same
subset any LaTeX-familiar author already knows — no special "MathJax dialect" to learn.

## Colors — do NOT strip `fill`

MathJax's SVG output already carries `fill="currentColor" stroke="currentColor"` on the root
`<g>` element. **Do not strip, rewrite, or "clean up" the `fill` attribute** — an earlier
version of this pipeline did exactly that (regex-stripping what looked like a hardcoded color)
and it silently broke: with no `fill` at all, SVG defaults to black, which is invisible against
the `--bg` canvas. Verified bug, verified fix (2026-07-31) — leave `fill`/`stroke` alone and
set `color` on a CSS ancestor (e.g. `.formula-zone { color: var(--accent); }`) to theme it via
`currentColor`.

## Sizing — `ex` units, not px

MathJax's `width`/`height` attributes are in `ex` (font-relative), e.g. `width="22.217ex"`. CSS:

```css
.formula-zone svg { max-width: 100%; height: auto; }
```

Don't try to convert `ex` to px yourself — let the browser scale the SVG to fit the 840px
formula zone via `max-width`. The script prints an approximate px width at build time (assuming
the zone's target font-size) and warns if a formula looks like it'll overflow 840px — if you see
that warning, shorten the formula or split it across two lines, don't ignore it and hope
`max-width` saves it (it will shrink to fit, but a formula rendered too small to read defeats
the point of having one).

## Self-contained, no LaTeX distro

The output SVG contains only `<path>` elements (glyphs drawn as vector paths) — no `<text>`, no
reference to any installed font. This is why `mathjax-full` is sufficient and neither `manim`
nor a `texlive` install (~2-4GB) is needed for this pipeline. Verified: `grep -o "<path"
kmeans-J.svg | wc -l` → 21 paths, 0 `<text>` elements, 0 external font references.

## Determinism

Same LaTeX in, byte-identical SVG out — MathJax's TeX→SVG conversion has no randomness or
clock dependency. No special verification needed beyond running it twice and diffing if you
ever doubt it.
