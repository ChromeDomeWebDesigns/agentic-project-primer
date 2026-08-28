---
description: Hand a finished iteration back to the owner for review — the standard gate before close-out.
---

Hand iteration $ARGUMENTS back to the owner.

**This is a standard step in every iteration, not a courtesy.** The loop does not advance until the
owner has reviewed. Do not open the next iteration, and do not run `/iteration-close`, before this.

## 1. Confirm it's actually reviewable
- All planned PRs merged, CI green on a clean checkout
- Integration has driven the real build end to end
- Nothing half-wired that would waste the owner's review time

If something is incomplete, say so up front rather than handing over a build that will generate
follow-ups about known gaps.

## 2. Create the follow-ups directory
```
human-followups/iteration-<N>/
```
Copy `human-followups/templates/iteration-N-followups.md` in as a starting shape. It is theirs to
fill or ignore — the template itself stays put for the next iteration.

## 3. Post the review packet
Not a status dump — something the owner can **use**:

- **What shipped**, in plain language. No PR numbers as the headline; what can they now do that
  they couldn't before.
- **How to see it.** The exact commands, the route/entry point, any seed or fixture data needed.
- **The acceptance criteria, with results** — numbered, pass/fail, and *how* each was verified.
- **What was deliberately left out**, and why. Non-goals, deferrals, carve-outs.
- **What's worth a second opinion** — the specific calls where you want their judgment. Name them;
  don't make the owner hunt.
- **Anything you're not confident about.** Honesty here is the whole point of the gate.

## 4. Ask for the follow-ups
Tell the owner they can write a change-list at `human-followups/iteration-<N>/<topic>.md`, in
whatever form suits them — raw and specific beats tidy and vague. Remind them that where their list
disagrees with the specs, **their list wins**.

"Nothing, ship it" is a complete answer. An empty handback advances the loop; a skipped one does
not.

## 5. Then wait
Stop here. The next move is the owner's. When they come back, run `/iteration-close`, which triages
their follow-ups before anything else.
