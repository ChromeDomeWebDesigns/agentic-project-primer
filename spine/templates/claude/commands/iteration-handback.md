---
description: Hand a finished iteration back to the owner for review — the standard gate before close-out.
---

Hand iteration $ARGUMENTS back to the owner.

**This is a standard step in every iteration, not a courtesy.** The loop does not advance until the
owner has reviewed. Do not open the next iteration, and do not run `/iteration-close`, before this.

## 1. Confirm it is actually reviewable

- All planned PRs merged, **gates green LOCALLY on a clean checkout — there is no CI.** Report the
  command and the pushed SHA; state e2e as green / red / NOT-RUN.
- Integration has driven the real build end to end.
- **The Lead has played every changed surface itself** and captured each view. Reviewers drive
  controls on code; a surface that reads wrong passes all of them, and the owner should not be the
  first to see it.
- Nothing half-wired that would waste the owner's review time.

If something is incomplete, say so up front rather than handing over a build that will generate
follow-ups about known gaps.

## 2. Make sure the round has a follow-ups directory

`human-followups/<round>/`, where a round is this iteration or the release it belongs to. **Create it
with only a README if it does not exist, and never resurrect a shape the owner deleted.** The owner fills it in
whatever form suits them; raw and specific beats tidy and vague. The Lead's own judgement calls go in
as they are taken, which is earlier than this step.

## 3. Post the review packet

Not a status dump — something the owner can **use**, written for someone far from the engineering.
**Plain language throughout: no symbol, file, check or branch name, and no table of internals, unless
they ask.**

- **Where we are and whether it worked.** What can they now do that they could not before — or, if
  nothing they can see has changed yet, say that first.
- **How to see it.** The exact commands, the route, any seed data needed.
- **The decisions that are theirs — one or two, not a list.** A decision is theirs when it changes
  what they see or can do, spends their money, cannot be undone, or reverses something they said. For
  each: the question in one sentence, **why they care** (what they see or lose under each answer),
  and your recommendation. If you cannot say why they would care, decide it yourself.
- **The calls you made so they do not have to**, in one line, with where the list is. The list
  itself — every judgement call, the acceptance criteria with results and *how* each was verified —
  goes in `human-followups/<round>/`, not in the message.
- **What was deliberately left out**, and why.
- **Anything you are not confident about**, in a sentence each. Honesty here is the whole point of
  the gate.
- **Every owner directive this iteration recorded, quoted verbatim, for them to confirm.** List each
  quote with what was built on it. **This is the only claim in the method that no reviewer can check** —
  every other Lead claim resolves to a symbol or a command, and a quoted directive resolves to nothing.
  The owner is the only instrument that can read this gauge, and it costs them one pass down a short
  list.

## 4. Ask for the follow-ups

Tell the owner they can write a change-list at `human-followups/<round>/<topic>.md` in whatever form
suits them. Where their list disagrees with a spec, **their list wins**.

"Nothing, ship it" is a complete answer. **An empty handback advances the loop; a skipped one does
not.**

## 5. Then wait

Stop here. The next move is the owner's. When they come back, run `/iteration-close`.
