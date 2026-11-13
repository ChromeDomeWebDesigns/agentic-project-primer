---
description: Close an iteration — triage the owner's follow-ups, update STATE and ROADMAP, open the next.
---

Close out iteration $ARGUMENTS.

Close-out is not paperwork. It is the reason the next session does not cost an hour of re-explaining.
Do it while the context is still in your head.

**Prerequisite: the iteration was handed back and the owner has reviewed** (`/iteration-handback`).
Closing an iteration the owner has not seen is how drift compounds.

## 0. Triage the owner's follow-ups — first, before anything else

Read the round's follow-ups directory. Classify **every** item into exactly one class, out loud. No item goes unaddressed; silence on an item is how a real request becomes a
forgotten one.

| Class | Where it goes |
|---|---|
| **Fix now** | The iteration is not done — reopen it |
| **Next iteration** | `project/specs/iteration-<N+1>-spec.md` |
| **Carve out** | **Its own iteration.** Never blow the guardrail |
| **Carry-forward** | `STATE.md`'s open work, with enough detail to act on cold |
| **Won't do** | Say so plainly with the reason, to his face, and in `ROADMAP.md`'s not-gaps list |

Report the triage back. He gets to disagree with your classification, and his reclassification wins.

**A ruling covers what it says, not what sits beside it.** Check the ruling's own words both ways
before adding to or removing from his decision list.

If there were no follow-ups, say so explicitly and continue.

## 1. Verify it is actually done

- [ ] Every numbered acceptance criterion verified by someone who did not build it
- [ ] Every guardrail checked and holding
- [ ] Gates green **LOCALLY** on a **clean checkout**, pinned to a pushed SHA; e2e as green / red /
      NOT-RUN
- [ ] Integration drove the real build end to end
- [ ] New behavior has pins **proven** red by reverting the behavior, not assumed
- [ ] The owner has reviewed it, and his follow-ups are triaged and placed

If any box is unchecked, say so plainly rather than closing anyway.

## 2. `project/STATE.md`

**Enumerate the file's sections and tables BEFORE you edit, and diff the row set positionally
afterwards. Never replace a section wholesale** — a close-out that rewrites a section without diffing
it deletes live owner decisions, and a scripted delete bounded by "to the next heading" eats whatever
sits between.

Update **Now**: what shipped and what remains, **preserving every row you are not deliberately
closing.** Then write the **Start here** block — the files to read, the goal, and the **landmines that
fail silently**, each with what pins it.

**When a hard number has gone stale, replace it with the command — do not refresh the digits.**
Refreshing buys one iteration and re-rots; the command never does.

Closed work is **deleted**, not struck through; the reasoning lives in the commit message, and an item
is removed on a check rather than on your recollection that it was fixed. Name a pruned item in the
commit so the removal is auditable.

## 2a. Bump the version, if this close-out crosses a rung of the ladder

`ROADMAP.md`'s version ladder is the owner's. **If this close-out closes a phase, bump it. If it does
not, leave it alone and say so in the report** — silence here reads exactly like a bump that was
forgotten.

**There is ONE source for the version and `project/PROFILE.md` names it.** Any other `version` field
in the tree is package-manager metadata that nothing user-visible reads, and **it stays where it
is** — a second number that can disagree is the defect the single source exists to prevent. If you
ever have a reason to move one, write the rule down here first.

Then correct `ROADMAP.md`'s version paragraph if what you just changed made it stale — it is the
paragraph that describes this step, so this step is what can falsify it.

## 3. `project/ROADMAP.md`

Flip the status. If iterations shifted, say what moved. Never renumber silently.

## 4. Retro, honestly

Two or three lines: what the roster caught that no gate would have, what was re-derived versus trusted,
and anything that was reported green without being verified. Honesty here is the whole value of the
process.

## 5. Open the next

Confirm the next iteration's one-line goal with the owner, then `/iteration-start`.
