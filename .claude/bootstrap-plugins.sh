#!/usr/bin/env bash
set -euo pipefail
s="$HOME/.claude/settings.json"

# register third-party marketplaces (claude-plugins-official is built in)
jq -r '.extraKnownMarketplaces // {} | .[].source
       | if .source == "github" then .repo else .url // empty end' "$s" |
while read -r src; do
  claude plugin marketplace add "$src" || true
done

# install everything marked enabled
jq -r '.enabledPlugins // {} | to_entries[] | select(.value and .key != "nono@nolabs-ai") | .key' "$s" |
while read -r p; do
  claude plugin install "$p" || true
done
