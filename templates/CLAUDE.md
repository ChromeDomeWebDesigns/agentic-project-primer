# <Project Name> — Repo Guide

<One-line description of what this is and where it ships.>

Built **spec-driven and iteratively** by a lead + role sub-agent team. The method is the
**Agentic Team Primer** (`~/Documents/Projects/agentic-team-primer`) — `PLAYBOOK.md` for the loop,
`ROLES.md` for the roster, `RULES.md` for the rules that cost us bugs to learn.

## Read these first (cross-session context)

Always start in **`project/`** — it is the source of truth across sessions:

- **`project/STATE.md`** — where we are right now. **Read first, update last, every session.**
- **`project/MANDATE.md`** — vision, pillars, guardrails, non-goals. The north star.
- **`project/ROADMAP.md`** — the iteration plan and status.
- **`project/DECISIONS.md`** — dated log of decisions and *why*.
- **`project/TEAM.md`** — the roster, the per-iteration workflow, standing policies.
- **`project/specs/`** — PRD + design spec + interface contract per iteration.
- **`human-followups/iteration-N/`** — the owner's own change-lists after reviewing each
  iteration. **Where these disagree with a spec, the owner's list wins.**

## Architecture

```
<dir>/     <what lives here, and the boundary it must not cross>
<dir>/     <...>
project/   Working log / source of truth (see above)
```

**Key files:** `<the handful of files that matter most>`

**The architectural bet:** <the one decision everything leans on — see MANDATE.md>

## Commands

- `<install>` / `<typecheck>` / `<test>` / `<lint>` — **`<test>` is the full-repo command; run it
  before every push, not the per-package one.**
- `<dev>` — run it locally.
- `<build>` — produce the real deployable artifact. CI gates this.

## Conventions

- **<The core invariant.>** <e.g. "All state changes go through `<entry point>`.">
- **<The second invariant.>**
- Feature branch → PR → code review → merge. CI (typecheck + test + lint + build) gates the main
  branch.
- **Every iteration ends by being handed back to the owner** for review before close-out. The loop
  does not advance until that happens.
- Git remote: `<git@github.com-alias:org/repo.git>`. Commit/push only as work completes.
- Add stable test hooks/ids to interactive surfaces so the integration engineer can drive them.
- Temporary artifacts (screenshots, exports, scratch scripts) go to the session scratch dir —
  **never the repo root** — and are deleted when the check is done.
