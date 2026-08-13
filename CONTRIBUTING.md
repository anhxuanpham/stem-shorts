# Contributing

Issues and pull requests are welcome, in English or Vietnamese.

## Repository layout

```
skills/stem-shorts/
  SKILL.md          the workflow the model follows, step by step
  references/       detail loaded on demand: layout contract, visual and math
                    pipelines, TTS, the two modes
  assets/           templates copied into each video project, plus the fonts
examples/           build inputs for a complete video
scripts/            setup and helper scripts
```

`SKILL.md` and `references/` are written in Vietnamese. They are read by the model rather
than by users, and keeping an English translation in step with them has not been worth the
maintenance cost. Everything a human reads — this file, the README, `examples/` — is English.
A PR that only touches those is perfectly normal.

## Running it locally

```bash
git clone https://github.com/TUDONG05/stem-shorts && cd stem-shorts
bash scripts/setup.sh
bash scripts/check-manifests.sh   # plugin + marketplace fields
bash scripts/check-hygiene.sh     # machine paths, secrets, committed media
bash scripts/smoke-example.sh     # build the example, end to end
```

Then follow [`examples/README.md`](examples/README.md) to build the bundled example. You need
Node 18+, Python 3.10+, `edge-tts`, and FFmpeg.

## Adding a visual kind

The computed kinds live in `skills/stem-shorts/assets/visual_draw.py.template`, with the
algorithms they call in `visual_algorithms.py.template`. A new kind needs:

1. A draw function that takes the axes and the spec entry, and draws only inside the safe
   area defined in `references/design-contract.md`.
2. Registration in the dispatch table in `render_visuals.py.template`.
3. A line using it in an example, so CI actually exercises it.
4. Colors from the palette constants — never a literal hex. `ACCENT` means "the thing being
   pointed at" and is not a general-purpose highlight.

Read `references/visual-pipeline.md` first. It documents the callout system and the frame
timing model, both of which are easy to get subtly wrong.

**Look at the images your change produces.** Layout bugs — a label outside the frame, a
callout covering the point it annotates, a dropped Vietnamese glyph — never show up as a
non-zero exit code. This is the single most common source of bad output.

## Determinism

The renderer must produce byte-identical images from the same spec and seed on the same
machine. No `Math.random`, no `Date.now`, no network calls at render time. Across machines the
bytes can differ slightly, since matplotlib and FreeType versions do — compare runs on one
toolchain, not against a checked-in reference. Verify before opening a PR:

```bash
$(bash scripts/find-python.sh) scripts/render_visuals.py
cp -r assets/visuals /tmp/run1
$(bash scripts/find-python.sh) scripts/render_visuals.py
diff -rq assets/visuals /tmp/run1 && echo DETERMINISTIC
```

## What CI checks

- `claude plugin validate --strict` on both manifests
- The renderers run against the bundled example and produce their expected outputs
- Formula SVGs keep their `fill` attribute — stripping it makes formulas invisible on the
  dark background, which is easy to do and hard to notice
- No machine-specific paths, tracked `.env` files, or committed media

## Commits

Conventional commits (`feat:`, `fix:`, `docs:`, `chore:`). Describe the behavior that changed
and why, not the process that produced the change.

## Scope

This builds one thing well: vertical STEM explainers on a fixed four-zone layout. Requests
that amount to a general-purpose video tool are better served by
[HyperFrames](https://hyperframes.heygen.com) directly. New visual kinds, better algorithms,
more examples, and fixes to the layout contract are all in scope.
