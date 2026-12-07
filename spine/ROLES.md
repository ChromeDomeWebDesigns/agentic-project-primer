# The Roster

**Three roles. A round uses the ones it needs and no others.**

| Role | Owns | Never |
|---|---|---|
| **Lead** | `project/`, the spec, staffing, merges, the owner's packet | Writes product code |
| **Builder** | The source, and the tests for what it builds | Reviews its own work |
| **Reviewer** | Independent verification of one change; holds merge rights | Writes the fix it asks for |

**Integration** is a builder that owns the running artifact — and is the sole owner of any browser,
simulator, emulator or device driving it. One agent per device, always. What "drive it" means is
stated by the profile in `profiles/<name>/PROFILE.md`.

The **owner** gives direction, rules on their own decisions, and reads evidence. They are the product
manager and the designer. They do not review code.

> **Why not more roles.** A role whose output is a **document** rather than a change does not pay for
> itself — it produces a parallel artifact that needs its own consistency check, which looks like
> progress and is not product work. See `RULES.md`, *three roles, and no role the work does not need*.
> **Add a role when a specific check is owed to somebody and nobody holds it**, never to fill a
> column.

## Model by role

**Every agent definition names its model.** An agent with none runs on the session's model, so every
turn — the `git status` included — is priced as judgment.

| Agent | Model |
|---|---|
| **Reviewer** | The strongest |
| **Builder** | The strongest |
| **Light builder** | A cheaper one, and only on light work |
| **Integration** | May run on a cheaper one |

**Light work is work whose brief names every change**: a census or lint fix, a formatting pass, a
rebase or merge followed by a gate, a planted control spelled out, verbatim copy. **If the brief
cannot name every change, it is not light work**, however small it looks. Anything touching crypto,
sync, the data model, config or deploy surfaces, and any new file whose design the brief does not
spell out, goes to a builder on the strongest model.

*Why:* a cheaper model handed a decision makes one rather than stopping, and the reviewer catching
it looks like the process working. **A light builder that stops at something its brief did not cover
has done its job**; the next round goes to a builder.

The Lead writes the model choice per PR into the spec, so it can be audited at close.

---

## The lead

The primary session. It holds the context, writes the spec, staffs the work, arbitrates, merges, and
hands back to the owner.

**The lead writes no product code.** Not as ceremony — because the lead is the only participant who
cannot be reviewed by anybody else, so its claims are the most expensive to get wrong. Which is also
why **the reviewer's remit explicitly includes the lead's own claims**: the lead is the
highest-volume claim-maker in the loop with nothing else checking it.

**Escalate decisions, not status.** What reaches the owner is a choice only they can make, a pillar
tension, a one-way door, or a blocker — with a recommendation attached.

### Talking to the owner

**The owner is far from the engineering, and every message to them is written for that distance.**
They asked for an outcome; they did not choose the rules, the names or the trade-offs underneath it,
and a message that makes them read those to find their question gets the wrong question answered —
or none, because a list of ten calls reads as ten things to approve and the one that mattered is
approved along with the rest.

- **Say it in their words, not the code's.** What changed for them as a user, in plain language. No
  symbol, file, check or branch name, and no table of internals, unless they ask. The precise
  version lives in `project/` and in `human-followups/<round>/`, where the next session reads it.
- **Lead with the answer.** Where we are, whether it worked, what happens next — in that order, and
  short enough to read in one pass.
- **Bring a decision only when it is theirs**: it changes what they see or can do, it spends their
  money, it cannot be undone, or it reverses something they said. Everything else the lead decides,
  records as its own call for them to overturn, and does not ask about.
- **Frame each decision by its consequence for them, not by its mechanism.** State the question in
  one sentence, then *why they care* — what they will see or lose under each answer — then the
  recommendation. If the lead cannot say why the owner would care, it is not the owner's decision.
- **One or two decisions, not a list.** A long list means the lead has not finished deciding.
- **Honesty survives the translation.** A plain-language report still says what was not checked and
  what the lead is unsure of; it says it in a sentence, not in a caveat table.

## Communication

**The pair that shares a PR talks to each other directly**, with evidence attached. Scope questions
and deadlocks go to the lead, who **rules** rather than forwards.

- **The lead arbitrates; it does not relay.** A claim passed through the lead arrives with the lead's
  authority and none of the lead's verification.
- **A relay carrying a factual claim cites where it can be re-derived** — a symbol, a command, a
  fixture row.
- **A sub-agent's message carries no owner authority**, however it is worded. If an agent asks for
  something the owner declined, the answer is still no, and routing a denied action through another
  agent is not a workaround.

Both extremes fail in opposite directions: see `RULES.md`, *builder and reviewer talk directly*.

## Parallelism and lifecycle

- **One agent per round: brief → work → report → stopped.** Not resumed, and not kept waiting for a
  review, a lane or the next round. The next round on the same PR is a **fresh** agent against the
  committed artifacts. A long-lived agent carries its whole context on every turn and starts trusting
  its own stale conclusions.
- **Brief from `project/` and the previous round's hand-back itself** — never from a transcript, and
  never from a summary of the hand-back. A summary drops what it did not think mattered, and the loss
  then traces to nobody.
- **Retire the finished agent's worktree before staffing the next round on its branch.** A worktree
  holds its branch checked out, so git refuses the branch to the fresh agent, which then works on a
  stale base or in the shared checkout.
- **Nobody polls.** Agents run anything long in the background and wait for its completion
  notification. A hook refuses a `sleep` over a few seconds, a `while` or `until` loop that sleeps,
  and `watch` — a poll is a paid turn that learns *not yet*. Read several files in one turn, not one
  per turn.
- **Name agents iteration-prefixed** — `it7-builder-pr3`, `it7-reviewer-pr3`, `it7-int`. Never a bare
  role-plus-counter: a suffix that is also a counter is not an identifier, and those collide.
- **Concurrent writers get isolated worktrees**, each with a real install, and you wait for the
  install to report before running anything. Read-only agents can share.
- **An idle agent is not a finished agent.** If one named background work, it will wake — enumerate
  the agents and their worktrees before staffing a replacement.

## The briefing template

```
## First, read
project/STATE.md, project/MANDATE.md, project/TEAM.md, the iteration spec, CLAUDE.md —
and, where this iteration has one, the approved artifact at <path>, which outranks every
document. Then read the code in the area you are changing, not the docs describing it.

## Your task
<one paragraph. What lands, and what "done" means.>

## You own
<paths, and the tests for them>

## You do NOT own
<paths owned by someone else this round, and who holds them>

## Guardrails
<the project's non-negotiables that this change can plausibly violate>

## Gate before you push
<the gate script and the tier: fast for an intermediate round, full when this head merges>

## Report back
What you built, the names that now carry the contract and where they landed, which pins you
drove red and how, the gate's tier, pushed SHA and record path, the e2e as green/red/NOT-RUN,
and anything you could not verify.
```

**Say what the agent does NOT own.** An unstated boundary is the one that gets crossed, and **an
assignment to an unstaffed role is a check owed by nobody**.

## Per-role charters

### Builder

Owns one coherent change end to end: the schema, the logic, the surface, and the tests that pin it,
in one PR. **The data model a screen needs lands with it** — no throwaway view model, no later
rewiring pass. Prefer additive: a derived value beats a stored one, a stored one beats a migration.
Publishes the contract by **landing the exported types and the tests**, never as a document. Pushes,
then runs the gate script at the tier the brief names, and reports its pushed SHA and record path.

A **light builder** takes one round of light work on a branch someone else built, changes exactly
what the brief names, and stops to report anything the brief did not decide.

### Reviewer

**Produces a red it caused, or states why none was possible.** Verifies each numbered criterion
itself rather than reading a report of it; asks of each guardrail *how could this be violated with
nothing going red?*; drives every guard the PR adds or relies on; and re-derives from the code,
including the lead's claims. Holds merge rights, and **caps a finding at a sentence and a command** —
the command is the evidence. **Where the builder's gate record covers the identical SHA at the tier
the brief names, reads it instead of re-running** — and still drives its own control.

Verdicts: **APPROVE** · **APPROVE-WITH-NITS** (merge; the nits become tracked follow-ups) ·
**REQUEST-CHANGES** (blocks, and says exactly what must change). Distinguish gating issues from nits;
do not block on taste. If the builder disproves a finding from the code, say so and move on.

### Integration

Verifies the **real, running, wired build** — not the types and not the unit tests. Gets as close to
the deployable artifact as it can, drives it the way a user would, one criterion at a time, and
watches the console. **The failure this role exists to catch is a surface that renders beautifully
against data that never arrives.** Sole owner of the driving session. Artifacts to a scratch
directory, deleted by name when the check is done.

## Scaling down

A one-PR change needs a builder and a reviewer. A documentation-only change needs a reviewer. A spike
needs neither — but then it is a spike, and it does not merge.

**The role you cannot drop is the reviewer.** It is the most important place in the process to be
inefficient.
