---
description: Open a new iteration — spec it with the role team, then run the parallel build.
---

Start iteration $ARGUMENTS.

## 1. Ground yourself
Read `project/STATE.md`, `project/MANDATE.md`, `project/ROADMAP.md`, `project/TEAM.md`, and the
recent `project/DECISIONS.md` entries. Check `STATE.md`'s carry-forward list — some of it may
belong in this iteration.

Confirm the iteration's **one-line goal** with the owner if it isn't already settled, and confirm
which roles the work actually needs.

## 2. Spec it — PR 0, docs only
Spawn the spec roles **in parallel**, named with this iteration's suffix (`pm7`, `design7`, `be7`):

Each starts from the blank in `project/specs/templates/` and writes a numbered copy alongside it:

- **PM** → `project/specs/iteration-<N>-prd.md` — goals/non-goals, guardrails, numbered acceptance
  criteria, the PR sequence.
- **Designer** → `project/specs/iteration-<N>-design.md` — surfaces, every state, copy,
  reuse-vs-new, test hooks.
- **Core engineer** → `project/specs/iteration-<N>-contract.md` — exact names and shapes (marked
  SHIPPED/PROPOSED/OUT), semantics, and the invariants QA must pin.

Brief each with the briefing template in `project/TEAM.md`: what it owns, what it does **not** own,
its peers by name, the guardrails, and the definition of done.

Land all three as **one docs-only PR**. The gate: *do the three documents agree?* Resolve every
disagreement now — a contradiction between two locally-consistent specs is the most expensive bug
this method has.

## 3. Build — in parallel
Spawn BE, FE, and QA **together**. BE publishes the contract early; FE builds against the design
spec and proposed names; QA drafts invariant tests against the PRD. Tell each agent its peers and
that they resolve names, shapes, and calibration **directly with each other** — escalating only
owner decisions and blockers.

Give concurrent writers **isolated git worktrees**. One agent per PR; stop it when the PR lands.

## 4. Verify, review, merge
Integration drives the real running build against the acceptance criteria. The reviewer
re-derives from the code. On APPROVE + green CI, merge and report.

## 5. Hand back to the owner
`/iteration-handback`. **Standard, every iteration.** Post the review packet, create
`human-followups/iteration-N/`, and stop — the next move is the owner's.

## 6. Close out
`/iteration-close`, which triages the owner's follow-ups before anything else.
