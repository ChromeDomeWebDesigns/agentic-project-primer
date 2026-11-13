# <Project Name> — Repo Guide

<One-line description of what this is and where it ships.>

Built iteratively by a lead plus a lean sub-agent team. **`project/TEAM.md` is the process and it is
binding.** The method it came from is the **Agentic Project Primer**
(`~/Documents/Projects/agentic-project-primer`).

## Read these first (cross-session context)

Always start in **`project/`** — it is the source of truth across sessions:

- **`project/STATE.md`** — where we are, the hard constraints, the landmines, the open work.
  **Read first, update last, every session.**
- **`project/MANDATE.md`** — vision, pillars, guardrails, non-goals. The north star.
- **`project/ROADMAP.md`** — what is built and what the current phase scopes.
- **`project/TEAM.md`** — the roster, the loop, the review bar, the gate discipline.
- **`project/PROFILE.md`** — this stack's gate commands, what integration drives, and its traps.
- **`human-followups/<round>/`** — the owner's own change-lists. **Where these disagree with a spec,
  the owner's list wins.**

**The application is the source of truth. Read the code.** There is no decision log and none should be
started; where a *why* is load-bearing it belongs in `MANDATE.md`.

## Architecture

```
<dir>/     <what lives here, and the boundary it must not cross>
<dir>/     <...>
project/   Working log / source of truth (see above)
```

**Key files:** `<the handful that matter most>`

**The architectural bet:** <the one decision everything leans on — see MANDATE.md — and the lint rule
that enforces it>

**<The test-bearing workspace set is derived by `<the integrity script>`**, not by the list above.>

## Commands

`project/PROFILE.md` is the authority on the gate. The short version:

- `<install>` / `<typecheck>` / `<test>` / `<lint>` — **`<test>` at the repo root is the full-repo
  command; never the per-package one. Lint from the root only.**
- `<dev>` — run it locally.
- `<build>` — the real deployable artifact, and part of the gate.

**<Is there a runner?>** A gate is **<the runner's result on a pushed commit / a LOCAL run reported
with its command and its pushed SHA>**. The end-to-end result is stated as exactly one of
**green / red / NOT-RUN**.

## Conventions

- **<The core invariant, and what enforces it.>**
- **Compute in the core, display in the surface.** The client never re-derives a domain rule, and a
  denormalized count is never stored.
- **No code comments.** `.claude/hooks/no-code-comments.sh` blocks a commit or push that adds one.
  The two exceptions, and the `ALLOW_CODE_COMMENTS=1` override, are in `project/TEAM.md`. Reasoning
  goes in the commit body or the test name.
- **In prose, cite symbols — never strings, line numbers, ordinals or counts — wherever the thing
  counted can still move.** The exemptions and the inverse case are in `project/TEAM.md`.
- **Never invent sample data.** The fixture corpus is test-only.
- **A PR merges on TWO greens — reviewer APPROVE and a green gate.** One coherent change per PR, and
  the data model a surface needs lands with it.
- **A review with no driven control is not a review.** It produces a red it caused or states why none
  was possible.
- **Do not build an abstraction before its second consumer.**
- **Work is handed back to the owner for review before it is called done.**
- Add stable test ids to interactive surfaces so integration can drive them.
- Feature branch → PR → review → merge. Git remote: `<git@github.com-alias:org/repo.git>`. Commit and
  push only as work completes.
- Temporary artifacts go to the session scratch directory — **never the repo root** — and are deleted
  **by name**, because the directory is shared with every other agent.
