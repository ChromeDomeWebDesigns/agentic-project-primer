# Agentic Team Primer

**This is how we build software.** Not a framework, not a library — a *method*, extracted from a
real project that shipped 18 iterations, ~90 PRs, and ~1,000 tests through a lead-plus-role-agent
team working spec-driven and owner-in-the-loop.

Point Claude at this directory, hand it a new idea, and it should know how to run the whole thing
without you re-explaining the process every session.

---

## Use it

**New project, from an idea:**

```
mkdir -p ~/Projects/my-new-thing && cd ~/Projects/my-new-thing && git init
~/Documents/Projects/agentic-team-primer/bootstrap.sh .
```

Then open Claude Code in the new directory and paste the kickoff prompt from
[`START_HERE.md`](START_HERE.md) along with your idea. That's it.

**Existing project:** run `bootstrap.sh` in it anyway — nothing is overwritten (the script skips
files that already exist) — then run the *Adoption* prompt in `START_HERE.md` so the agent
back-fills `MANDATE.md` / `STATE.md` / `ROADMAP.md` from the code that's already there.

**Every session after that:** `project/STATE.md` is the entry point. The bootstrapped `CLAUDE.md`
points at it automatically, so a plain "continue" works.

---

## Read it

| File | What it is |
|---|---|
| **[PLAYBOOK.md](PLAYBOOK.md)** | The method end-to-end: kickoff → iteration loop → close-out. **Start here.** |
| **[ROLES.md](ROLES.md)** | The agent roster, how to brief them, parallelism, lifecycle, worktrees. |
| **[RULES.md](RULES.md)** | The load-bearing rules. Each one cost a real bug to learn. |
| **[START_HERE.md](START_HERE.md)** | Copy-paste prompts: kickoff, adoption, iteration start, iteration close. |
| `templates/` | Everything `bootstrap.sh` copies into a project — including `human-followups/`, where your per-iteration change-lists live. |
| `bootstrap.sh` | Scaffolds a project with `project/`, `.claude/`, `CLAUDE.md`, CI. |

---

## The method in eight sentences

1. A **lead session** orchestrates focused **role sub-agents** — PM, designer, backend, frontend,
   integration, QA, reviewer — and never builds the whole iteration solo.
2. All durable context lives in **`project/`** — mandate, state, roadmap, decisions, specs — so a
   fresh session in three weeks starts as informed as the one that wrote it.
3. Work ships in **iterations**: a numbered, spec-driven slice with a one-line goal and a status.
4. Each iteration starts with **three documents** — a PRD, a design spec, and an interface
   contract — each with a declared owner, and each written *before* code.
5. Roles run **in parallel** and talk **peer-to-peer**; only genuine dependencies wait.
6. Every unit of work is a **feature branch → PR → review → merge**, gated by CI.
7. Every load-bearing claim is **re-derived from the code by someone who didn't make it** — the
   roster's value is adversarial verification, not throughput.
8. **Every iteration ends by being handed back to the owner**, who uses it and optionally writes
   `human-followups/iteration-N/` — a committed change-list that outranks the specs. The loop does
   not advance until that happens.
