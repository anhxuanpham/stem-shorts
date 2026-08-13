#!/usr/bin/env bash
# Structural checks on the plugin and marketplace manifests.
#
# `claude plugin validate` is the authority, but it needs the Claude Code CLI.
# These checks need only jq, so the required fields are verified even where the
# CLI cannot be installed. Both run in CI; this one is the floor, not a
# replacement.
#
# Field requirements come from code.claude.com/docs/en/plugins-reference and
# .../plugin-marketplaces.
set -uo pipefail

cd "$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

plugin=.claude-plugin/plugin.json
market=.claude-plugin/marketplace.json
failed=0

fail() { printf '\033[31mFAIL\033[0m %s\n' "$1"; failed=1; }
pass() { printf '\033[32mok\033[0m   %s\n' "$1"; }

require() { # file, jq path, description
  if [ "$(jq -r "$2 // empty" "$1")" = "" ]; then
    fail "$1: missing required field $3"
  else
    pass "$1: $3"
  fi
}

if ! command -v jq >/dev/null 2>&1; then
  echo "check-manifests: jq is not installed; skipping (apt install jq / brew install jq)" >&2
  exit 0
fi

for f in "$plugin" "$market"; do
  jq empty "$f" 2>/dev/null || { fail "$f is not valid JSON"; exit 1; }
done

# plugin.json — name is the only required field, but a published plugin without
# a description or licence is not worth installing.
require "$plugin" '.name' 'name'
require "$plugin" '.description' 'description'
require "$plugin" '.license' 'license'

# marketplace.json — name, owner and plugins are required.
require "$market" '.name' 'name'
require "$market" '.owner.name' 'owner.name'
require "$market" '.plugins[0].name' 'plugins[0].name'
require "$market" '.plugins[0].source' 'plugins[0].source'

# The marketplace entry and the manifest must agree, or users install a plugin
# whose components resolve somewhere unexpected.
if [ "$(jq -r '.name' "$plugin")" = "$(jq -r '.plugins[0].name' "$market")" ]; then
  pass "plugin name matches its marketplace entry"
else
  fail "plugin.json name and marketplace entry name disagree"
fi

# Components live at the plugin root; only plugin.json belongs in .claude-plugin.
for stray in .claude-plugin/skills .claude-plugin/agents .claude-plugin/hooks; do
  [ -e "$stray" ] && fail "$stray must live at the plugin root, not inside .claude-plugin/"
done

# The skill has to be discoverable where Claude Code looks for it.
if [ -f skills/stem-shorts/SKILL.md ]; then
  pass "skill present at skills/stem-shorts/SKILL.md"
else
  fail "skills/stem-shorts/SKILL.md not found"
fi

# A skill whose frontmatter name drifts from the plugin name is confusing to
# invoke and easy to miss in review.
skill_name=$(sed -n 's/^name:[[:space:]]*//p' skills/stem-shorts/SKILL.md | head -1)
if [ "$skill_name" = "$(jq -r '.name' "$plugin")" ]; then
  pass "skill frontmatter name matches the plugin name"
else
  fail "skill frontmatter name '$skill_name' does not match plugin name"
fi

exit "$failed"
