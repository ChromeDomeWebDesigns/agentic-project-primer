---
description: Session 0 — turn an idea brief into MANDATE, ROADMAP, DECISIONS, and an It.0 foundation plan.
---

Run the project kickoff. $ARGUMENTS

## 1. Absorb the brief
Read `IDEA.md` (or whatever the owner pointed you at) **completely** — do not skim. It is the
compass for every iteration that follows. Also read the primer's `PLAYBOOK.md`, `ROLES.md`, and
`RULES.md` if this project was bootstrapped from it.

## 2. Interrogate before you plan
Enter plan mode and come back with **questions** — anything ambiguous that would change the
architecture, the scope, or the sequencing. Ask now; discovering it in iteration 7 is expensive.
Group them, give your own recommendation for each, and mark which are one-way doors.

Also state, explicitly, anything in the brief you'd **push back on**.

## 3. Propose the plan
- **The architectural bet** — the one decision everything else leans on. What it buys, what it
  costs, and what would have to be true for it to be wrong.
- **The stack**, with reasoning tied to the brief's constraints — including where you're choosing
  and where the owner already fixed it.
- **Pillars** — 5–8 falsifiable statements that must stay true.
- **Non-goals** — explicit.
- **The iteration roadmap** — It.0 Foundation plus numbered slices, each with a one-line goal. If a
  goal needs a paragraph, split it.

Get the plan approved before writing anything.

## 4. Write `project/`
Once approved, and **before any product code**:
`MANDATE.md`, `ROADMAP.md`, `TEAM.md`, `DECISIONS.md` (seeded with the architectural bet and every
call made during planning, each with its *why*), `DESIGN_NOTES.md`, `STATE.md`.
Write the root `CLAUDE.md` from the template.

## 5. Iteration 0 — Foundation
Scaffolding, module boundaries, tooling, and:
- **CI green on day one** — install, typecheck, test, lint, and *a build of the real deployable
  artifact*.
- **A real test command for every layer that exists.** Never a no-op that exits 0.
- `project/` committed.
No features. Then update `STATE.md` and open It.1.
