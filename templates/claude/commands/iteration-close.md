---
description: Close an iteration — update STATE, append DECISIONS, flip ROADMAP, open the next.
---

Close out iteration $ARGUMENTS.

Close-out is not paperwork. It is the reason the next session doesn't cost an hour of
re-explaining. Do it while the context is still in your head.

**Prerequisite: the iteration was handed back and the owner has reviewed** (`/iteration-handback`).
If that hasn't happened, stop and do it first — closing an iteration the owner hasn't seen is how
drift compounds.

## 0. Triage the owner's follow-ups — first, before anything else

Read `human-followups/iteration-<N>/`. Classify **every** item into exactly one class, out loud.
No item goes unaddressed; silence on an item is how a real request becomes a forgotten one.

| Class | Where it goes |
|---|---|
| **Bug in what just shipped** | Fix it **now**. The iteration isn't done — reopen it |
| **Small / in-scope polish** | Next iteration's PRD scope |
| **Exceeds the current guardrail** | **Carve it into its own iteration.** Never blow the guardrail |
| **Not now** | `STATE.md` carry-forward, with the reason and enough detail to act on cold |
| **Won't do** | Say so plainly with the reason; log it in `DECISIONS.md` |

Report the triage back to the owner. They get to disagree with your classification, and their
reclassification wins.

If there were no follow-ups, say so explicitly and continue.

## 1. Verify it's actually done
- [ ] Every numbered acceptance criterion verified by someone who didn't build it
- [ ] Every guardrail checked and holding
- [ ] CI green on a **clean checkout** — install → typecheck → test → lint → build artifact
- [ ] Integration drove the real build end to end
- [ ] New behavior has tests that would fail if the behavior were reverted (**proven**, not assumed)
- [ ] The owner has reviewed it, and their follow-ups are triaged and placed

If any box is unchecked, say so plainly rather than closing anyway.

## 2. `project/STATE.md`
Rewrite the **▶ Now** section: what shipped, PR numbers, hard numbers (test counts, schema version,
coverage), and what remains. Then write the **Start here for It.N+1** block — the files to read,
the goal, and the **landmines that fail silently**, each with what pins it.

Move anything deferred into **Carry-forward**, with enough detail to act on cold. Prune stale
history — the reasoning lives in `DECISIONS.md`.

## 3. `project/DECISIONS.md`
Append a dated entry (newest first) for every non-obvious call: **what**, **why** (including the
alternatives that lost), and **how to apply**. Mark owner directives as such.

If the iteration taught a general lesson — one that would apply to a different project — write it
as **the transferable finding** so it can graduate to the primer's `RULES.md`.

## 4. `project/ROADMAP.md`
Flip the status. If iterations shifted, append a **dated note** explaining what moved and why.
Never renumber silently.

## 5. Retro, honestly
Two or three lines: what the roster caught that no gate would have, what was re-derived vs.
trusted, and anything that was reported green without being verified. Honesty here is the whole
value of the process.

## 6. Open the next
Confirm the next iteration's one-line goal with the owner, then `/iteration-start`.
