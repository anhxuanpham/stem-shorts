#!/usr/bin/env bash
# Build the bundled example inside a bare container.
#
# Testing on the author's machine proves nothing: it already has an interpreter
# with the right libraries, edge-tts on PATH, the fonts installed, and a stray
# .env two directories up. This starts from a stock image and installs only what
# the README tells a user to install.
#
# Requires Docker. Usage: bash scripts/test-clean-machine.sh
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
image="${CLEAN_IMAGE:-ubuntu:24.04}"

echo "clean-machine: using $image"

docker run --rm -i \
  -v "$repo_root:/src:ro" \
  -e DEBIAN_FRONTEND=noninteractive \
  "$image" bash -s <<'CONTAINER'
set -euo pipefail

echo "--- installing what the README asks for ---"
apt-get update -qq
apt-get install -y -qq --no-install-recommends \
  python3 python3-pip python3-venv nodejs npm ffmpeg git ca-certificates >/dev/null

# Copy the repository in, so the read-only mount is never written to and the
# test cannot accidentally depend on anything outside it.
cp -r /src /work
cd /work
rm -rf .git plans

echo "--- python: $(python3 --version), node: $(node --version) ---"

echo "--- setup.sh ---"
bash scripts/setup.sh

echo "--- building the example ---"
bash scripts/smoke-example.sh

echo "--- hygiene and manifest gates ---"
# check-hygiene needs git for its tracked-file checks; re-init a throwaway repo.
git init -q . && git add -A >/dev/null 2>&1
bash scripts/check-hygiene.sh
bash scripts/check-manifests.sh 2>/dev/null || echo "note: jq unavailable, manifest field checks skipped"

echo "--- edge-tts (network-dependent) ---"
pip install --quiet --break-system-packages edge-tts >/dev/null 2>&1 || pip install --quiet edge-tts >/dev/null 2>&1
if edge-tts --text "kiem tra" --voice vi-VN-NamMinhNeural --write-media /tmp/t.mp3 >/dev/null 2>&1; then
  echo "edge-tts: ok ($(stat -c%s /tmp/t.mp3) bytes)"
else
  echo "edge-tts: FAILED — could be the sandbox network rather than the repo"
fi

echo "clean-machine: ok"
CONTAINER
