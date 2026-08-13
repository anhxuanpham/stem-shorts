#!/usr/bin/env bash
# Guard against the mistakes that make a repository work only on its author's
# machine. Every check here corresponds to a bug that has actually shipped in
# one of these projects before.
#
# Runs in CI and locally: bash scripts/check-hygiene.sh
set -uo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

failed=0
# This file necessarily contains every pattern it searches for, so it excludes
# itself; otherwise the checker always fails on its own source.
SKIP=(--exclude-dir=.git --exclude-dir=plans --exclude-dir=.venv
      --exclude-dir=node_modules --exclude=check-hygiene.sh)

fail() { printf '\033[31mFAIL\033[0m %s\n' "$1"; failed=1; }
pass() { printf '\033[32mok\033[0m   %s\n' "$1"; }

# 1. Paths that only exist on one machine. The render step was pinned to a venv
#    under the author's home directory for months; nobody else could run it.
if grep -rn "\$HOME/\.claude/skills\|/home/[a-z]\|/Users/\|~/\.local/" "${SKIP[@]}" . >/dev/null 2>&1; then
  fail "machine-specific paths found:"
  grep -rn "\$HOME/\.claude/skills\|/home/[a-z]\|/Users/\|~/\.local/" "${SKIP[@]}" . | head -10
else
  pass "no machine-specific paths"
fi

# 2. The personal skill namespace this plugin was extracted from.
if grep -rn "tudv:" "${SKIP[@]}" . >/dev/null 2>&1; then
  fail "leftover 'tudv:' namespace:"
  grep -rn "tudv:" "${SKIP[@]}" . | head -5
else
  pass "no leftover personal namespace"
fi

# 3. Secrets. Templates are fine; a real .env is not.
tracked_env=$(git ls-files | grep -E '(^|/)\.env' | grep -v '\.example$' || true)
if [ -n "$tracked_env" ]; then
  fail "tracked .env files: $tracked_env"
else
  pass "no tracked .env files"
fi

# 4. Generated media. It is reproducible from the specs and only inflates clones.
tracked_media=$(git ls-files | grep -E '\.(mp3|mp4|wav)$' || true)
if [ -n "$tracked_media" ]; then
  fail "tracked media files: $tracked_media"
else
  pass "no tracked media files"
fi

# 5. Links to documents that only exist in the author's working tree.
if grep -rn "plans/reports/" "${SKIP[@]}" . >/dev/null 2>&1; then
  fail "reference to an internal report outside plans/:"
  grep -rn "plans/reports/" "${SKIP[@]}" . | head -5
else
  pass "no dangling internal references"
fi

# 6. The fonts ship under the OFL, which requires the licence to travel with them.
if [ -f skills/stem-shorts/assets/fonts/OFL.txt ]; then
  pass "bundled fonts carry their licence"
else
  fail "skills/stem-shorts/assets/fonts/OFL.txt is missing"
fi

exit "$failed"
