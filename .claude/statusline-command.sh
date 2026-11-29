#!/bin/bash
# Status line: "NN% HH:MM" (5-hour usage, reset time 24h) then git stats "+A ~M -D +L/-L" vs HEAD.
input=$(cat)
rate=$(jq -r '.rate_limits.five_hour // empty | "\(.used_percentage | round)% \(.resets_at | strflocaltime("%H:%M"))"' <<<"$input")
dir=$(jq -r '.workspace.current_dir // .cwd // empty' <<<"$input")
git=
g() { git --no-optional-locks -C "$dir" "$@"; }
if [ -n "$dir" ] && [ "$(g rev-parse --is-inside-work-tree 2>/dev/null)" = true ]; then
  untracked=$(g ls-files --others --exclude-standard -- :/ | wc -l)
  git=$(g diff HEAD --no-renames --name-status | awk -v u="$untracked" '{c[$1]++} END{printf "\033[32m+%d\033[0m \033[33m~%d\033[0m \033[31m-%d\033[0m", c["A"]+u, c["M"]+c["T"], c["D"]}')
  git="$git $(g diff HEAD --numstat | awk '{a+=$1; d+=$2} END{printf "\033[32m+%d\033[0m/\033[31m-%d\033[0m", a, d}')"
fi
[ -n "$rate" ] && rate=$'\033[36m'"$rate"$'\033[0m'
echo "$rate${rate:+${git:+ }}$git"
