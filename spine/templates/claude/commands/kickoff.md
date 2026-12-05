---
description: Session 0 — turn an idea brief into MANDATE, ROADMAP, TEAM and an It.0 foundation plan.
---

Run the project kickoff. $ARGUMENTS

## 1. Absorb the brief

Read `IDEA.md` (or whatever the owner pointed you at) **completely** — do not skim. It is the compass
for every iteration that follows.

## 2. Interrogate before you plan

Enter plan mode and come back with **questions** — anything ambiguous that would change the
architecture, the scope or the sequencing. Ask now; discovering it in iteration 7 is expensive. Group
them, give your own recommendation for each, and mark which are one-way doors.

Also state, explicitly, anything in the brief you would **push back on**.

## 3. Propose the plan

- **The architectural bet** — the one decision everything else leans on. What it buys, what it costs,
  and what would have to be true for it to be wrong.
- **The stack**, with reasoning tied to the brief's constraints — including where you are choosing and
  where the owner already fixed it.
- **Pillars** — 5–8 falsifiable statements that must stay true.
- **Non-goals** — explicit.
- **The iteration roadmap** — It.0 Foundation plus numbered slices, each with a one-line goal. If a
  goal needs a paragraph, split it.

Get the plan approved before writing anything.

## 4. Write `project/`

Once approved, and **before any product code**: `MANDATE.md`, `ROADMAP.md`, `TEAM.md`, `STATE.md`.
Write the root `CLAUDE.md`. **No decision log** — that pattern does not scale and is not used here; a
load-bearing *why* goes in `MANDATE.md` or beside the code.

**`project/PROFILE.md` is the stack's contract and every agent is told to read it.** The bootstrap
installs the chosen profile there; fill in whatever it left as a placeholder, and **verify each gate
command by running it** rather than transcribing it. If no profile was installed, write the file:
the gate chain per stage, what integration drives, the lane rules, and the traps as you hit them.

**Drive the no-comments and no-polling hooks once each** with a planted violation before trusting
them, and once with a command that only names what they forbid — `.claude/hooks/` and the
`PreToolUse` matcher in `.claude/settings.json` are already installed. An unproven hook is not a
gate, and a hook is the only way to make every agent behave the same way every time.

## 5. Iteration 0 — Foundation

Scaffolding, module boundaries, tooling, and:

- **The gates green on day one** — install, typecheck, test, lint, and *a build of the real deployable
  artifact*. **Decide at kickoff whether "green" means a runner or a local run reported with its
  command and pushed SHA, and say which** — a project that inherits an unexamined "CI is green"
  assumption rediscovers the answer the expensive way.
- **A real test command for every layer that exists.** Never a no-op that exits 0, and never one that
  cannot report a third answer.
- **The gate script and the lane wrapper**, built to the description in the primer's `GATES.md`:
  two tiers, a JSON record per run outside the repo, refusals for a dirty tree and an unpushed SHA,
  one lock for every heavy job. Drive each red once.
- `project/` committed.

No features. Then update `STATE.md` and open It.1.
