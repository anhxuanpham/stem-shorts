# Single mode — one topic, one algorithm, sections go deeper

## Layout (visual-zone specifics)

Same `#visual-zone` (760×760, left 160, top 590) as compare mode — no card, no VS badge.
Where compare mode swaps the algorithm shown between lines, single mode keeps **one
algorithm/topic** throughout and lets sections go deeper: definition → mechanism → formula →
tradeoffs → example. Every caption line still needs its own real computed visual (a decision
boundary, one step of a convergence sequence, a graph growing, an annotated callout) — not a
static decorative icon, and not a whole section sharing one frame; see
`references/visual-pipeline.md`.

## Section structure

```
Hook            intro the topic by name                         (topic word in --accent)
Curiosity hook  "but did you know...?" — sets up the reveal
Definition      what it is, briefly — plot shows its basic shape
Mechanism       how it works — BROKEN INTO STEPS, each step its own line + visual
Worked example  run the mechanism on ONE concrete input with real numbers on screen
Formula         the precise definition (derive/connect it to the mechanism just shown)
Tradeoffs       strengths, then weaknesses (often two separate sections)
Application     a concrete real-world case (computed if possible — quantize/segment/etc.)
Payoff          1 line, holds to the end
```

This is a shape, not a rigid section count — but the default is **depth, not a skim**. A
substantive topic should run **~30–45 caption lines / ~2–3 min**, developing each idea in
steps rather than one line per big idea. The single biggest quality lever is the **Mechanism**
and **Worked example** sections: don't state "it iterates until convergence" in one line — show
the first step, the second step, what changes between them, and a callout with the actual number
at a specific point. Prefer multi-frame `plot` animations and `annotated` callouts (real
computed numbers) over static `card` text; a card is for a hook/payoff statement, not for
explaining a mechanism. If more than ~1 line in 4 is a `card`, the script is too thin — expand
the mechanism into computed visuals instead. Shorter topics may collapse Mechanism/Formula into
one section; genuinely deep topics split Tradeoffs and add multiple worked examples.

## Timing

Total duration is whatever the confirmed script's real VO adds up to — not a target to hit,
but **thinness is a defect just like padding is**. Don't stretch gaps or pad with empty
sentences to run long (raise the edge-tts rate or cut a weak line if it drags); equally, don't
skim a rich topic into 60 seconds — a substantive single-topic explainer should land around
~2–3 min because its mechanism and worked example are actually developed, not because anything
was padded. The fix for "too short" is always *more real substance* (another mechanism step,
another computed example), never a longer gap.

```
start[1] = 0.35
gap same-beat = 0.2s
gap cross-beat (section change) = 0.3s
capOut(n) = start[n] + dur[n] + 0.25
ROOT_DURATION ≈ start[N] + dur[N] + 1.0
```

## Section → line → visual/formula mapping

Same helper calls as compare mode (`showSection` for the title, `showLine`/`showVisual`/
`showFormula` per line, `continue` rule for a line with no new visual) — the only difference
is there's no second algorithm to swap to, so `visuals.spec.json`'s lines all reference
variations or phases of the same `algo` rather than different ones.

## TTS pronunciation

Same rule as compare mode: test VO first for English/technical terms, confirm pronunciation
with the user, fix only the TTS input text (not the on-screen caption) if edge-tts
mispronounces it. See `references/tts.md`.
