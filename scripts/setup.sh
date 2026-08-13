#!/usr/bin/env bash
# Create the Python environment the visual renderer needs, then print its
# interpreter path.
#
# Installed as a plugin, the venv goes in $CLAUDE_PLUGIN_DATA — that directory
# survives plugin updates, while the plugin's own install directory does not.
# Cloned for development, it goes in .venv next to this repo.
#
# Safe to re-run: an existing venv is reused and its packages refreshed.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

if [ -n "${CLAUDE_PLUGIN_DATA:-}" ]; then
  venv_dir="$CLAUDE_PLUGIN_DATA/venv"
else
  venv_dir="$repo_root/.venv"
fi

if ! command -v python3 >/dev/null 2>&1; then
  echo "setup: python3 not found. Install Python 3.10 or newer first." >&2
  exit 1
fi

echo "setup: creating venv at $venv_dir"
python3 -m venv "$venv_dir" 2>/dev/null || {
  echo "setup: could not create the venv. On Debian/Ubuntu install python3-venv:" >&2
  echo "  sudo apt install python3-venv" >&2
  exit 1
}

"$venv_dir/bin/python3" -m pip install --quiet --upgrade pip
"$venv_dir/bin/python3" -m pip install --quiet -r "$repo_root/requirements.txt"

# Prove the environment actually works rather than trusting that pip succeeded.
"$venv_dir/bin/python3" -c 'import matplotlib, numpy' || {
  echo "setup: matplotlib/numpy still not importable after install." >&2
  exit 1
}

echo "setup: done"
echo "$venv_dir/bin/python3"
