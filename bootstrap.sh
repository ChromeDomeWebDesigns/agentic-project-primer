#!/usr/bin/env bash
# Agentic Team Primer — bootstrap a project with the method's scaffolding.
#
#   bootstrap.sh [target-dir]     (default: current directory)
#
# Idempotent and non-destructive: any file that already exists is left alone and reported as
# "skip". Safe to run in an existing repo to back-fill only what's missing.

set -euo pipefail

PRIMER="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TARGET="$(cd "${1:-.}" && pwd)"

if [ "$PRIMER" = "$TARGET" ]; then
  echo "Refusing to bootstrap the primer into itself. Pass a target directory." >&2
  exit 1
fi

copied=0; skipped=0

copy() { # copy <src-relative-to-primer> <dst-relative-to-target>
  local src="$PRIMER/$1" dst="$TARGET/$2"
  if [ -e "$dst" ]; then
    printf '  skip   %s (exists)\n' "$2"; skipped=$((skipped+1))
  else
    mkdir -p "$(dirname "$dst")"
    cp "$src" "$dst"
    printf '  create %s\n' "$2"; copied=$((copied+1))
  fi
}

echo "Bootstrapping $TARGET"
echo "  from       $PRIMER"
echo

echo "project/ — the durable memory (blank templates nest under */templates/)"
for f in MANDATE.md STATE.md ROADMAP.md DECISIONS.md TEAM.md DESIGN_NOTES.md; do
  copy "templates/project/$f" "project/$f"
done
for f in iteration-N-prd.md iteration-N-design.md iteration-N-contract.md; do
  copy "templates/project/specs/$f" "project/specs/templates/$f"
done

echo
echo ".claude/ — role agents and commands"
for f in "$PRIMER"/templates/claude/agents/*.md; do
  copy "templates/claude/agents/$(basename "$f")" ".claude/agents/$(basename "$f")"
done
for f in "$PRIMER"/templates/claude/commands/*.md; do
  copy "templates/claude/commands/$(basename "$f")" ".claude/commands/$(basename "$f")"
done

echo
echo "human-followups/ — the owner's change-lists"
copy "templates/human-followups/README.md" "human-followups/README.md"
copy "templates/human-followups/iteration-N-followups.md" "human-followups/templates/iteration-N-followups.md"

echo
echo "root scaffolding"
copy "templates/CLAUDE.md" "CLAUDE.md"
copy "templates/IDEA.md"   "IDEA.md"
copy "templates/github/ci.yml" ".github/workflows/ci.yml"

echo
echo "Done — $copied created, $skipped skipped."
cat <<EOF

Next:
  1. Write IDEA.md — what you're building, the constraints, and the non-goals.
  2. Open Claude Code here and run:  /kickoff
     (or paste the kickoff prompt from $PRIMER/START_HERE.md)

The agent will interrogate the brief, propose a plan, then fill in project/ and CLAUDE.md
before writing any product code.
EOF
