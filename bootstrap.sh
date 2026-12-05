#!/usr/bin/env bash

set -euo pipefail

usage() {
  cat <<'USAGE'
Agentic Project Primer — bootstrap a project with the method's scaffolding.

  bootstrap.sh [--profile <name>] [target-dir]     (default target: current directory)
  bootstrap.sh --list-profiles

Installs the SPINE (the loop, the roster, the gate discipline, the hooks) and, when a profile is
named, that profile's reference and templates on top.

Idempotent and non-destructive: any file that already exists is left alone and reported as
"skip". Safe to run in an existing repo to back-fill only what is missing.
USAGE
}

PRIMER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROFILE=""
TARGET_ARG="."

while [ $# -gt 0 ]; do
  case "$1" in
    --profile) PROFILE="${2:-}"; shift 2 ;;
    --profile=*) PROFILE="${1#*=}"; shift ;;
    --list-profiles)
      echo "Profiles:"
      for d in "$PRIMER"/profiles/*/; do [ -d "$d" ] && echo "  $(basename "$d")"; done
      exit 0 ;;
    -h|--help) usage; exit 0 ;;
    -*) echo "Unknown option: $1" >&2; exit 1 ;;
    *) TARGET_ARG="$1"; shift ;;
  esac
done

TARGET="$(cd "$TARGET_ARG" && pwd)"

if [ "$PRIMER" = "$TARGET" ]; then
  echo "Refusing to bootstrap the primer into itself. Pass a target directory." >&2
  exit 1
fi

if [ -n "$PROFILE" ] && [ ! -d "$PRIMER/profiles/$PROFILE" ]; then
  echo "No such profile: $PROFILE" >&2
  echo "Available: $(cd "$PRIMER/profiles" && ls -d */ 2>/dev/null | tr -d / | tr '\n' ' ')" >&2
  exit 1
fi

copied=0; skipped=0

copy() { # copy <src-absolute> <dst-relative-to-target>
  local src="$1" dst="$TARGET/$2"
  if [ -e "$dst" ]; then
    printf '  skip   %s (exists)\n' "$2"; skipped=$((skipped+1))
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    [ -x "$src" ] && chmod +x "$dst"
    printf '  create %s\n' "$2"; copied=$((copied+1))
  fi
}

echo "Bootstrapping $TARGET"
echo "  from       $PRIMER"
echo "  profile    ${PROFILE:-<none — spine only>}"
echo

echo "project/ — the durable memory"
for f in MANDATE.md STATE.md ROADMAP.md TEAM.md; do
  copy "$PRIMER/spine/templates/project/$f" "project/$f"
done
copy "$PRIMER/spine/templates/project/specs/iteration-N-spec.md" \
     "project/specs/templates/iteration-N-spec.md"

if [ -n "$PROFILE" ]; then
  echo
  echo "project/PROFILE.md — the stack's gate, driver and traps"
  if [ -e "$TARGET/project/PROFILE.md" ]; then
    printf '  skip   project/PROFILE.md (exists)\n'; skipped=$((skipped+1))
  else
    mkdir -p "$TARGET/project"
    cat "$PRIMER/profiles/$PROFILE/PROFILE.md" > "$TARGET/project/PROFILE.md"
    if [ -e "$PRIMER/profiles/$PROFILE/RULES.md" ]; then
      printf '\n---\n\n' >> "$TARGET/project/PROFILE.md"
      cat "$PRIMER/profiles/$PROFILE/RULES.md" >> "$TARGET/project/PROFILE.md"
    fi
    printf '  create project/PROFILE.md (PROFILE.md + RULES.md)\n'; copied=$((copied+1))
  fi
fi

echo
echo ".claude/ — agents, commands, and the hooks that bind them all"
for f in "$PRIMER"/spine/templates/claude/agents/*.md; do
  copy "$f" ".claude/agents/$(basename "$f")"
done
for f in "$PRIMER"/spine/templates/claude/commands/*.md; do
  copy "$f" ".claude/commands/$(basename "$f")"
done
copy "$PRIMER/spine/templates/claude/hooks/no-code-comments.sh" ".claude/hooks/no-code-comments.sh"
copy "$PRIMER/spine/templates/claude/hooks/no-polling.sh" ".claude/hooks/no-polling.sh"
copy "$PRIMER/spine/templates/claude/settings.json" ".claude/settings.json"

if [ -n "$PROFILE" ] && [ -d "$PRIMER/profiles/$PROFILE/templates/claude/agents" ]; then
  for f in "$PRIMER/profiles/$PROFILE"/templates/claude/agents/*.md; do
    [ -e "$f" ] || continue
    copy "$f" ".claude/agents/$(basename "$f")"
  done
fi

echo
echo "human-followups/ — the owner's change-lists"
copy "$PRIMER/spine/templates/human-followups/README.md" "human-followups/README.md"

echo
echo "root scaffolding"
copy "$PRIMER/spine/templates/CLAUDE.md" "CLAUDE.md"
copy "$PRIMER/spine/templates/IDEA.md"   "IDEA.md"

echo
echo "Done — $copied created, $skipped skipped."
cat <<EOF

Next:
  1. Write IDEA.md — what you are building, the constraints, and the non-goals.
  2. Open Claude Code here and run:  /kickoff
     (or paste the kickoff prompt from $PRIMER/START_HERE.md)

Before any product code, the kickoff must settle two things and write them down:
  - Does this project have a runner? If not, delete any CI workflow and gate LOCALLY, with the
    command and the pushed SHA. See $PRIMER/spine/GATES.md.
  - Drive the no-comments and no-polling hooks once each with a planted violation. An unproven
    hook is not a gate.
  - Build the gate script and the lane wrapper to the description in $PRIMER/spine/GATES.md.

A CI workflow shape, if you have a runner:
  $PRIMER/spine/templates/ci.yml  ->  .github/workflows/ci.yml
EOF
