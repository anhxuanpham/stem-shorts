# Compare mode — A vs B, same dataset, algorithm swaps per section

## Layout (visual-zone specifics)

No cards, no VS badge — the visual itself carries the comparison. `#visual-zone` (760×760,
left 160, top 590) shows a computed image **per caption line** (not per section); the
comparison lands because every line reuses the **same dataset** (fixed seed, generated once
by `scripts/render_visuals.py`), only the `algo` (and sometimes the `kind` — a `split`
panel showing both algorithms at once) differs. See `references/visual-pipeline.md` for the
spec format.

## Section structure

Sections replace the old flat 12-line beat list. A typical compare-mode shape:

```
Hook          intro both concepts by name                      (topic word in --accent)
Question      "what's the actual difference?"
Section: A    algorithm A's definition/mechanism, plot shows A running on the dataset
Section: B    algorithm B's definition/mechanism, plot shows B running on the same dataset
Contrast      direct side-by-side statement — plot crossfades A's last frame ↔ B's last frame
Payoff        1 line, holds to the end
```

This is a shape, not a rigid line count — and the **default is the deeper comparison**, not the
minimal one. Prefer the 7-round deep-dive (định nghĩa / cách hoạt động / công thức / ưu điểm /
nhược điểm / ứng dụng / ví dụ), each round with several lines and each line its own computed
visual, landing around ~30–45 lines / ~2–3 min. A three-section skim is the exception for a
genuinely small topic, not the target. See
`references/visual-pipeline.md` § "Dataset overlap matters" for why the two clusters/classes
must overlap slightly — total separation makes two algorithms look visually identical and
defeats the comparison.

## Timing

VO-driven formula, computed from real edge-tts clip durations (`assets/vo/durations.json`):

```
start[1] = 0.35
gap same-beat = 0.2s
gap cross-beat (section change) = 0.3s
capOut(n) = start[n] + dur[n] + 0.25
ROOT_DURATION ≈ start[N] + dur[N] + 1.0
```

Total duration is whatever the confirmed script's real VO adds up to, not a range to hit —
a short compare and a multi-round deep-dive (the kmeans-vs-fuzzy-cmeans video runs ~150s
across 43 lines) are both fine outcomes of their own scripts. If the total feels long for
the topic, cut a sentence or raise the edge-tts rate (see `references/tts.md`) — never
stretch inter-line gaps (breaks the fast-cut house style), and never pad a section with an
extra sentence just to reach a duration.

## Section → line → visual/formula mapping

- **Each section** calls `showSection(title, at)` once, at the section's first VO start time —
  this only handles the title now.
- **Each caption line** calls `showLine()` (caption) + `showVisual(frames, at, until)` +
  `showFormula(id, at)` — all three keyed off that line's own `visuals.manifest.json` entry
  and `math.spec.json` id, not the section it belongs to.
- A line with **no new visual** passes `showVisual([], at)` (empty frames — `kind:
  "continue"` in the spec) — this holds the previous line's frame. Capped at 2 consecutive
  lines by the renderer's validator; see `design-contract.md` § "The `continue` rule".
- `formulaId`: set on whichever lines introduce/change a formula (usually a small cluster of
  lines in one section, sometimes none in the whole video). Every other line passes
  `formulaId: null`, fading the formula zone out — independent of whether that line's visual
  changed or held.

## TTS pronunciation

If the script has English/technical terms (API, AI, DevOps...), generate a test VO first and
confirm pronunciation with the user before finalizing (see `references/tts.md`). Fix only
the TTS input text (phonetic Vietnamese spelling) in `generate-vo.mjs` if wrong — on-screen
captions in `index.html` keep the real spelling. Example already validated: "Dev" → "Đép",
"DevOps" → "Đép Ốp".
