# K-Means vs Fuzzy C-Means

## Intent

Compare mode. 43 caption lines across 8 rounds, taking one honest question — *what actually
differs between hard and soft clustering?* — and answering it with plots computed from a real
dataset rather than illustrations of the idea.

Runtime is a consequence of the script's depth, not a target: roughly three minutes. Every
round builds on the previous one instead of restating it.

## Assets

**Visuals** — `visuals.spec.json`, one entry per caption line, rendered by
`scripts/render_visuals.py` (numpy + matplotlib, seeded, deterministic). Every line owns its
own time window; 41 of 43 lines have their own image and only 2 hold the previous one.

Kinds used, and why the mix matters: `plot` ×12, `annotated` ×11, `split` ×8, `card` ×4,
`flow` ×2, `bars` ×2, `quantize` ×1, `segment` ×1, `continue` ×2. Only 4 lines are static
text cards — under the 25% ceiling that flags a thin script.

One shared dataset keeps every frame comparable: `blobs`, `n=150`, `centers=[[-2,0],[2,0]]`,
`spread=1.1`, `seed=7`. Two variants are declared for specific lines — `with-outlier` (adds a
single far point, to show what drags a centroid) and `customers` (three centers, for the
application round).

**Formulas** — `math.spec.json`, rendered to SVG by `scripts/render-math.mjs` (MathJax, no
LaTeX distribution needed): `kmeans-J`, `kmeans-argmin`, `fuzzy-J`, `fuzzy-constraint`.

**Voiceover** — `generate-vo.mjs` holds the script of record, 43 lines. Generated with
edge-tts; the default voice is `vi-VN-NamMinhNeural`, overridable through `EDGE_TTS_VOICE`.
Note how the `text` field spells English terms phonetically for the reader ("hard clustering"
is written the way a Vietnamese voice should pronounce it) while the on-screen caption keeps
the original spelling.

## Round structure

| Round | Lines | Visual focus |
| --- | --- | --- |
| Hook + question | 1-3 | Both algorithms side by side, then the question |
| Definition | 4-10 | Hard assignment vs degrees of membership |
| Mechanism | 11-17 | The two-step loop, iteration by iteration |
| Formula | 18-23 | Objective functions, then the membership constraint |
| Strengths | 24-28 | Where each one earns its keep |
| Weaknesses | 29-33 | Outlier sensitivity, cost of soft membership |
| Applications | 34-38 | Segmentation, quantization, imaging |
| Worked example + payoff | 39-43 | Same points, both algorithms, final contrast |

## Notes

An outlier variant was built for the weaknesses round to show a centroid being dragged, then
cut: at one outlier per 150 points the shift was too small to read at a glance, and a demo
that requires squinting argues against itself. `with-outlier` stays in the spec for lines
where the effect is framed explicitly.

The shared layout, palette, font and motion contract lives in `DESIGN.md` at the root of a
scaffolded project — this brief deliberately does not restate it.
