#!/usr/bin/env bash
set -u

input=$(cat)
cmd=$(printf '%s' "$input" | jq -r '.tool_input.command // empty' 2>/dev/null)
cwd=$(printf '%s' "$input" | jq -r '.cwd // empty' 2>/dev/null)
[ -n "$cmd" ] || exit 0

override=0
case "$cmd" in
  *ALLOW_CODE_COMMENTS=1*) override=1 ;;
esac

ws='[[:space:]]'
sep="(^|[;&|(]|$ws)"
gitc="(-[^[:space:]]+($ws+[^[:space:]-][^[:space:]]*)?$ws+)*"
mode=""
if printf '%s\n' "$cmd" | grep -Eq "${sep}git$ws+${gitc}commit($ws|\$)"; then
  mode=commit
elif printf '%s\n' "$cmd" | grep -Eq "${sep}git$ws+${gitc}push($ws|\$)"; then
  mode=push
elif printf '%s\n' "$cmd" | grep -Eq "${sep}glab$ws+mr$ws+create($ws|\$)"; then
  mode=push
elif printf '%s\n' "$cmd" | grep -Eq "${sep}gh$ws+pr$ws+create($ws|\$)"; then
  mode=push
fi
[ -n "$mode" ] || exit 0

dir="${cwd:-$PWD}"
cdpath=$(printf '%s\n' "$cmd" | sed -nE 's/^[[:space:]]*cd[[:space:]]+([^[:space:];&|]+)[[:space:]]*(&&|;).*$/\1/p' | head -1 | tr -d "\"'")
gitcpath=$(printf '%s\n' "$cmd" | sed -nE 's/.*git[[:space:]]+-C[[:space:]]+([^[:space:]]+).*/\1/p' | head -1 | tr -d "\"'")
target="${gitcpath:-$cdpath}"
if [ -n "$target" ]; then
  case "$target" in
    "~"*) target="$HOME${target#\~}" ;;
  esac
  case "$target" in
    /*) dir="$target" ;;
    *) dir="$dir/$target" ;;
  esac
fi

repo=$(git -C "$dir" rev-parse --show-toplevel 2>/dev/null) || exit 0

diff=""
case "$mode" in
  commit)
    if printf '%s\n' "$cmd" | grep -Eq "${sep}git$ws+${gitc}commit($ws+[^;&|]*)?$ws(-[a-zA-Z]*a[a-zA-Z]*|--all)($ws|\$)"; then
      diff=$(git -C "$repo" diff HEAD -U0 --no-color --no-ext-diff 2>/dev/null)
    else
      diff=$(git -C "$repo" diff --cached -U0 --no-color --no-ext-diff 2>/dev/null)
    fi
    what="commit"
    ;;
  push)
    base=$(git -C "$repo" rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null)
    [ -n "$base" ] || base=$(git -C "$repo" symbolic-ref -q --short refs/remotes/origin/HEAD 2>/dev/null)
    if [ -z "$base" ]; then
      for b in origin/master origin/main; do
        if git -C "$repo" rev-parse -q --verify "$b" >/dev/null 2>&1; then base="$b"; break; fi
      done
    fi
    [ -n "$base" ] || exit 0
    diff=$(git -C "$repo" diff -U0 --no-color --no-ext-diff "$base...HEAD" 2>/dev/null)
    what="push"
    ;;
esac
[ -n "$diff" ] || exit 0

findings=$(printf '%s\n' "$diff" | awk '
function trim(s) { sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); return s }
function allowed(l) {
  if (l ~ /TODO/ && l ~ /https?:\/\//) return 1
  if (l ~ /^#!/) return 1
  if (l ~ /^#[[:space:]]*(frozen_string_literal|encoding|typed|rubocop|noqa|type:|pylint|pragma|-\*-|shellcheck|fmt:|yard)/) return 1
  if (l ~ /^(\/\/|\/\*+)[[:space:]]*(eslint|@ts-|prettier|istanbul|@flow|global |biome-|c8 |webpackChunkName|@vitest|jest\.)/) return 1
  if (l ~ /^<!--[[:space:]]*(eslint|prettier)/) return 1
  if (l ~ /^--!(strict|nonstrict|native|optimize)/) return 1
  if (l ~ /^--[[:space:]]*(selene|stylua):/) return 1
  return 0
}
BEGIN { file=""; ln=0; inblock=0; closer=""; n=0; out="" }
/^\+\+\+ / { file=substr($0,5); sub(/^b\//, "", file); inblock=0; next }
/^--- / { next }
/^@@/ { s=$0; sub(/^@@ -[0-9]+(,[0-9]+)? \+/, "", s); sub(/[ ,].*$/, "", s); ln=s+0; inblock=0; next }
/^\+/ {
  line=substr($0,2); t=trim(line); hit=0
  code = (file ~ /\.(rb|rake|gemspec|erb|haml|js|jsx|mjs|cjs|ts|tsx|vue|py|go|rs|java|kt|swift|c|h|cc|cpp|hpp|cs|php|sh|bash|zsh|css|scss|sass|less|graphql|gql|sql|lua|luau)$/ || file ~ /(^|\/)(Gemfile|Rakefile|Dockerfile)$/)
  skip = (file ~ /(^|\/)(fixtures|vendor|node_modules|tmp)\// || file ~ /\.min\.(js|css)$/ || file ~ /(^|\/)db\/(schema\.rb|structure\.sql)$/)
  if (!code || skip) { ln++; next }
  if (inblock) {
    hit=1
    if (t ~ closer) inblock=0
  } else if (file ~ /\.(rb|rake|gemspec|py|sh|bash|zsh|graphql|gql)$/ || file ~ /(^|\/)(Gemfile|Rakefile|Dockerfile)$/) {
    if (t ~ /^#/) hit=1
  } else if (file ~ /\.haml$/) {
    if (t ~ /^-#/ || t ~ /^\/([^\/]|$)/) hit=1
  } else if (file ~ /\.erb$/) {
    if (t ~ /^<%#/) hit=1
    else if (t ~ /^<!--/) { hit=1; if (t !~ /-->/) { inblock=1; closer="-->" } }
  } else if (file ~ /\.(lua|luau)$/) {
    if (match(t, /^--\[=*\[/)) {
      hit=1; eq=substr(t, 4, RLENGTH-4); closer="\\]" eq "\\]"
      if (substr(t, RLENGTH+1) !~ closer) inblock=1
    } else if (t ~ /^--/) hit=1
  } else if (file ~ /\.sql$/) {
    if (t ~ /^--/) hit=1
  } else {
    if (t ~ /^\/\//) hit=1
    else if (t ~ /^\/\*/) { hit=1; if (t !~ /\*\//) { inblock=1; closer="\\*/" } }
    else if (t ~ /^<!--/) { hit=1; if (t !~ /-->/) { inblock=1; closer="-->" } }
  }
  if (hit && !allowed(t)) {
    n++
    if (n <= 40) out = out sprintf("  %s:%d: %s\n", file, ln, substr(t, 1, 110))
  }
  ln++; next
}
END {
  if (n > 0) {
    printf "%d\n%s", n, out
    if (n > 40) printf "  ... and %d more\n", n - 40
  }
}
')
[ -n "$findings" ] || exit 0

count=$(printf '%s\n' "$findings" | head -1)
list=$(printf '%s\n' "$findings" | tail -n +2)

if [ "$override" = 1 ]; then
  reason=$(cat <<REASON
Claude is asking to $what with $count new code comment line(s) using the ALLOW_CODE_COMMENTS=1 override. Approve only if each line is one of the two exceptions (a confusion or data-loss hazard, or a deliberate deviation from standard practice) and is at most 1-2 lines.

$list
REASON
)
  jq -n --arg reason "$reason" \
    '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$reason}}'
  exit 0
fi

reason=$(cat <<REASON
Blocked this $what: it adds $count code comment line(s). Policy: no code comments by default.

$list

Remove each comment before retrying. The reasoning belongs in the commit message body, the MR description, or a test (it/describe) name, where git blame reaches it from any line. Prefer renaming a variable or extracting a well-named function over annotating.

Only two things justify a comment, and then at most 1-2 lines, never a block:
  1. A confusion or data-loss hazard: code that looks wrong, redundant, or safe to remove but is load-bearing, where a well-meaning "fix" corrupts data or breaks state.
  2. A deliberate deviation from standard practice a competent reader would otherwise correct on sight (ordering dependency, upstream-bug workaround, deliberately unused argument).
Both are about a future reader breaking something, not about explaining intent. A TODO with a work item URL is always allowed and is not flagged.

Never warranted: restating the next line, section headers inside a function or spec, design rationale, why an alternative was rejected, accessibility/i18n/framework reasoning, JSDoc/YARD on internal code, marking a block as added/changed/temporary.

Do not strip pre-existing comments in files you are touching for another reason; only new lines in the diff are governed. If a flagged line genuinely meets exception 1 or 2, re-run the exact same command prefixed with ALLOW_CODE_COMMENTS=1. That does not skip the check: the user is shown the flagged lines and must approve the command.
REASON
)

jq -n --arg reason "$reason" --arg msg "no-code-comments hook blocked the $what: $count new comment line(s) in the diff." \
  '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"deny",permissionDecisionReason:$reason},systemMessage:$msg}'
exit 0
