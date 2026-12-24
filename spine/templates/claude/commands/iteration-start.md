---
description: Open a new iteration — spec it, staff it, build it in parallel.
---

Start iteration $ARGUMENTS.

> **`project/TEAM.md` outranks this file.** If the two disagree, TEAM.md wins and you fix this file in
> the iteration's first PR. **A slash command is the brief you read with the least context in the whole
> iteration**, which is the worst place for a stale instruction.

## 1. Ground yourself

Read `project/STATE.md`, `project/MANDATE.md`, `project/ROADMAP.md` and `project/TEAM.md`. Check
`STATE.md`'s open-work list — some of it may belong in this iteration.

Confirm the iteration's **one-line goal** with the owner if it is not already settled, and put any
**owner decisions owed** that bind the first PR to them now. They are cheap to ask at kickoff and
expensive to guess.

An iteration that adds a surface draws a fresh artifact and commits it before the spec is briefed; one
that adds no surface has no artifact, and says so in the spec.

## 2. Spec it — the Lead writes it, docs only

**One document: `project/specs/iteration-<N>-spec.md`.** A second specification document is a
REQUEST-CHANGES.

- **Cap: 150 lines of prose**, including the decisions table and the PR table. The numbered acceptance
  criteria do not count against it.
- It says only the four things the code cannot: what the owner decided, how we build, what *done*
  means, and what will bite.
- **Design is the approved artifact. The contract is the exported types and the tests** — published by
  landing them, never as a document.
- A ruling that binds beyond this iteration goes in `MANDATE.md` or `ROADMAP.md`. There is no decision
  log and none should be started.

**Write the acceptance criteria after the owner's ruling, not from their words alone** — criteria drafted
from a paraphrase invent sites and misattribute the ask.

## 3. Staff it

**Builders in parallel, one per PR, each in its own worktree with a real install.** A reviewer per PR.
`it<N>-int` on every PR that adds a surface.

- **Agent names are iteration-prefixed** — `it<N>-builder-pr3`, `it<N>-reviewer-pr3`, `it<N>-int`.
  Never a bare role-plus-counter: a suffix that is also a counter is not an identifier.
- **One agent per round: brief → work → report → stopped.** The next round goes to a fresh agent
  against the committed artifacts, briefed from the previous hand-back itself, not a summary of it.
  **Remove the finished agent's worktree first** — it holds the branch.
- **Pick the builder by the brief.** `builder-light` only where the brief names every change;
  anything else is `builder`. The spec records which, per PR.
- **Builder and reviewer talk to each other directly.** Scope questions and deadlocks come to the
  Lead, who rules. A claim relayed through the Lead cites where it can be re-derived — a symbol, a
  command, a fixture row.
- Staff no role the work does not need.

**Every brief restates the foreground rule:** a long job runs in the foreground, or in the background
with one blocking wait on its process id in the same turn — never a turn ended on a running job.
**Every brief decides each choice the agent may meet**, because a message reaches it only between
turns. **And it tells the builder to stop and report before adding any rule a user can run into** —
a lock, a limit, a cooldown — which is the owner's decision.

**An idle agent is neither finished nor working.** If one named background work, look for the job's
process before staffing a replacement: a live one gets one blocking wait, a missing one a message.

## 4. Verify, review, merge

`it<N>-int` drives the **real exported artifact** before the owner sees it, asserting on what *painted*,
not on what the source says.

The reviewer re-derives from the code, **including the Lead's own claims**, and **produces a red it
caused or states why none was possible**. A PR merges on **two** greens: reviewer APPROVE and a green
gate.

> **THERE IS NO CI.** A gate is a LOCAL run of the gate script `project/PROFILE.md` names, pinned to a
> PUSHED SHA and cited by its run record. Intermediate rounds run `--tier fast`; the head that merges
> runs `--tier full` — install through the build of the real deployable artifact, then the whole
> end-to-end suite. **A run not pinned to a pushed SHA is not a gate**, and the e2e result is one of
> **green / red / NOT-RUN**.

**Two overlapping changes need a third gate** unless a fast-forward makes the gated tree and the merged
tree identical.

Judgement calls that would have been per-PR questions go to the current round's follow-ups directory as
they are taken. **The owner sees the iteration once, at the handback.**

**Tripwire:** if the iteration reaches 10 commits with zero lines of application code, stop and report
it to the owner in one line — what was committed, what was built, and why the gap.

## 5. Hand back

`/iteration-handback`. Standard, every iteration.

## 6. Close out

`/iteration-close`, which triages the owner's follow-ups before anything else.
