#!/usr/bin/env bash
set -u

limit="${NO_POLLING_SLEEP_LIMIT_SECONDS:-5}"
input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
[ -n "$cmd" ] || exit 0

refuse() {
  printf 'no-polling: %s\nWaiting is not work. Run the long command in the foreground, or in the background with one blocking wait on its process id; never sleep or loop to learn "not yet". See project/TEAM.md, Lanes and resources.\n' "$1" >&2
  exit 2
}

flat=$(printf '%s' "$cmd" | tr '\n' ';')
at='(^|[;&|({]|(^|[;&|({[:space:]])(do|then|else|time|exec))[[:space:]]*'

if printf '%s' "$flat" | grep -Eq "${at}(while|until)[[:space:]].*${at}sleep([[:space:]]|\$)"; then
  refuse "a while/until loop with a sleep in it is a polling loop"
fi

if printf '%s' "$flat" | grep -Eq "${at}watch[[:space:]]"; then
  refuse "watch re-runs a command on a timer, which is polling"
fi

over=$(printf '%s' "$flat" | grep -Eo "${at}sleep[[:space:]]+[0-9.]+[smhd]?" | sed -E 's/.*sleep[[:space:]]+//' | awk -v limit="$limit" '
  {
    n = $0; unit = substr(n, length(n), 1); mult = 1
    if (unit == "m") mult = 60; else if (unit == "h") mult = 3600; else if (unit == "d") mult = 86400
    if (unit ~ /[smhd]/) n = substr(n, 1, length(n) - 1)
    if (n * mult > limit) { print $0; exit }
  }')
if [ -n "$over" ]; then
  refuse "sleep $over is over the ${limit}s limit"
fi

exit 0
