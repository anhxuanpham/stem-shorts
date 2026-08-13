# Examples

Each example is the **input** to a build, not a finished project: the specs, the script, and
the brief. The skill generates everything else — `index.html`, the rendered images, the
formulas, the audio — because those are derived files that would go stale the moment a
template changed.

| Example | Mode | Lines | What it exercises |
| --- | --- | --- | --- |
| [`kmeans-vs-fuzzy-cmeans`](./kmeans-vs-fuzzy-cmeans) | compare | 43 | Computed clustering plots, 4 LaTeX formulas, 8 of the 9 visual kinds |

## Files in an example

| File | Role |
| --- | --- |
| `visuals.spec.json` | One entry per caption line: which kind of image, which algorithm, which callout |
| `math.spec.json` | Formula id → LaTeX string |
| `generate-vo.mjs` | The script of record; also generates the voiceover |
| `BRIEF.md` | Intent, asset inventory, round structure, and what was tried and cut |

## Run one

Requirements: Node 18+, Python 3.10+, `edge-tts` on `PATH` (`pip install edge-tts`), and
`ffprobe` from FFmpeg.

```bash
# 1. Environment for the renderer (once per machine)
bash scripts/setup.sh

# 2. Scaffold an empty video project, then drop the example's inputs in
mkdir -p videos/kmeans-vs-fuzzy-cmeans && cd videos/kmeans-vs-fuzzy-cmeans
npx --yes hyperframes@0.7.58 init kmeans-vs-fuzzy-cmeans \
  --example blank --resolution portrait --non-interactive --skip-transcribe
cp ../../examples/kmeans-vs-fuzzy-cmeans/{visuals.spec.json,math.spec.json,BRIEF.md} .
mkdir -p scripts && cp ../../examples/kmeans-vs-fuzzy-cmeans/generate-vo.mjs scripts/

# 3. Copy the pipeline scripts and fonts out of the plugin
P=../../skills/stem-shorts/assets
for f in render_visuals visual_draw visual_algorithms; do cp "$P/$f.py.template" "scripts/$f.py"; done
cp "$P/render-math.mjs.template" scripts/render-math.mjs
cp "$P/find-python.sh.template" scripts/find-python.sh && chmod +x scripts/find-python.sh
mkdir -p assets/fonts && cp "$P"/fonts/NotoSerif-{Regular,Bold}.ttf assets/fonts/

# 4. Build the assets
$(bash scripts/find-python.sh) scripts/render_visuals.py   # → assets/visuals/*.png + manifest
node scripts/render-math.mjs                               # → assets/math/*.svg
node scripts/generate-vo.mjs                               # → assets/vo/*.mp3 + durations.json
```

That produces every input `index.html` needs. Assembling `index.html` itself is step 5 of the
skill — ask Claude Code to build the video and it follows `SKILL.md` from here, using the real
audio durations to time the animation.

## Verifying a build

`render_visuals.py` is deterministic: the same spec and seed produce byte-identical images.

```bash
$(bash scripts/find-python.sh) scripts/render_visuals.py
cp -r assets/visuals /tmp/visuals-run1
$(bash scripts/find-python.sh) scripts/render_visuals.py
diff -rq assets/visuals /tmp/visuals-run1 && echo DETERMINISTIC
```

Look at the images before assembling the HTML. Layout bugs — a label spilling out of frame, a
callout sitting on top of the point it annotates, a missing Vietnamese glyph — only show up
when you look, never when the script merely exits zero.
