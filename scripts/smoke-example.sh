#!/usr/bin/env bash
# Build the bundled example's assets in a throwaway directory and check that the
# pipeline produced what it claims to.
#
# This is the closest thing to an integration test the project has: it exercises
# the real templates against a real spec, the same way a user's video project
# would, instead of importing the renderer and mocking around it.
#
# Runs in CI and locally: bash scripts/smoke-example.sh
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
example="$repo_root/examples/kmeans-vs-fuzzy-cmeans"
assets="$repo_root/skills/stem-shorts/assets"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
echo "smoke: building in $work"

# Lay out a video project the way step 2 of SKILL.md does.
mkdir -p "$work/scripts" "$work/assets/fonts"
cp "$example/visuals.spec.json" "$example/math.spec.json" "$work/"
for f in render_visuals visual_draw visual_algorithms; do
  cp "$assets/$f.py.template" "$work/scripts/$f.py"
done
cp "$assets/render-math.mjs.template" "$work/scripts/render-math.mjs"
cp "$assets/find-python.sh.template" "$work/scripts/find-python.sh"
chmod +x "$work/scripts/find-python.sh"
cp "$assets"/fonts/NotoSerif-*.ttf "$work/assets/fonts/"

cd "$work"

# The build directory is deliberately outside the repository, which a real video
# project never is, so point the resolver at the clone's own environment when
# one exists. Without this the test would only pass on machines whose system
# interpreter happens to carry matplotlib.
if [ -z "${STEM_SHORTS_PYTHON:-}" ] && [ -x "$repo_root/.venv/bin/python3" ]; then
  export STEM_SHORTS_PYTHON="$repo_root/.venv/bin/python3"
fi

# --- visuals -----------------------------------------------------------------
python_bin="$(bash scripts/find-python.sh)"
echo "smoke: interpreter $python_bin"
MPLBACKEND=Agg "$python_bin" scripts/render_visuals.py

png_count=$(find assets/visuals -name '*.png' 2>/dev/null | wc -l)
[ "$png_count" -gt 0 ] || { echo "smoke: no images were rendered" >&2; exit 1; }
[ -f visuals.manifest.json ] || { echo "smoke: visuals.manifest.json missing" >&2; exit 1; }
echo "smoke: $png_count images + manifest"

# Determinism is a promise the README makes, so verify it rather than trust it.
cp -r assets/visuals /tmp/smoke-run1
MPLBACKEND=Agg "$python_bin" scripts/render_visuals.py >/dev/null
diff -rq assets/visuals /tmp/smoke-run1 >/dev/null \
  || { echo "smoke: renders are not deterministic" >&2; exit 1; }
rm -rf /tmp/smoke-run1
echo "smoke: renders are deterministic"

# --- formulas ----------------------------------------------------------------
npm install --no-save --silent mathjax-full@3.2.2
node scripts/render-math.mjs

svg_count=$(find assets/math -name '*.svg' 2>/dev/null | wc -l)
[ "$svg_count" -gt 0 ] || { echo "smoke: no formulas were rendered" >&2; exit 1; }

# A formula whose fill is stripped renders invisibly on the dark background —
# the build still succeeds and the video ships with blank spots. Check for it.
missing_fill=$(grep -L 'fill="currentColor"' assets/math/*.svg || true)
[ -z "$missing_fill" ] || {
  echo "smoke: these formulas lost their fill attribute and would render invisible:" >&2
  echo "$missing_fill" >&2
  exit 1
}
echo "smoke: $svg_count formulas, all keeping fill=\"currentColor\""

echo "smoke: ok"
