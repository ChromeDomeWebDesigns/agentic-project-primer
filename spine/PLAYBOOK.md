# The Playbook

The method end to end: kickoff → iteration loop → close-out. Read this first, then `ROLES.md`,
`GATES.md` and `RULES.md`. Then read the profile for what you are building.

---

## The one-page version

1. A **lead session** orchestrates short-lived **builder** and **reviewer** sub-agents. It writes the
   spec, staffs the work, arbitrates, merges, and hands back. It writes no product code.
2. All durable context lives in **`project/`** — mandate, state, roadmap, team — so a fresh session
   in three weeks starts as informed as the one that wrote it. It is **rewritten**, not appended to.
3. Work ships in **iterations**: a numbered slice with a one-line goal, numbered acceptance criteria,
   and a status.
4. Each iteration starts with **one spec document**, capped, written by the lead. Where the iteration
   adds a surface, **the artifact the owner approved is the design spec** and no second document is
   written. **The interface contract is code.**
5. Builders run **in parallel**, one per PR, each in its own worktree.
6. Every PR merges on **two greens**: a reviewer's APPROVE and a **green gate reported with its
   command and its pushed SHA**.
7. **A review with no driven control is not a review.** The reviewer produces a red it caused or says
   why none was possible. This is the load-bearing step; everything else is scheduling.
8. **Every iteration ends by being handed back to the owner**, who uses it and optionally writes a
   change-list that outranks the specs. The loop does not advance until that happens.

---

## Session 0 — Kickoff

### You write an idea brief

`IDEA.md`: what it is, who it is for, what it must never do, the constraints you already know, and
the non-goals. Long is fine — it is read completely, once, and it is the compass for every iteration
after.

### The agent interrogates before it plans

It goes to plan mode and comes back with **questions**, grouped, each with its own recommendation,
and each marked if it is a one-way door. It also states what it would **push back on**. Fifteen
questions now beats discovering it in iteration seven.

### The agent proposes

- **The architectural bet** — the one decision everything else leans on. What it buys, what it costs,
  and what would have to be true for it to be wrong.
- **The stack**, with reasoning tied to the brief's constraints, separating where it is choosing from
  where you already fixed it.
- **Pillars** — 5–8 **falsifiable** statements that must stay true. A pillar you cannot falsify is a
  slogan, and a pillar that names a mechanism will outlive the mechanism.
- **Non-goals**, explicit.
- **The iteration roadmap** — It.0 Foundation plus numbered slices, each with a one-line goal. If a
  goal needs a paragraph, split it.

Approve the plan before anything is written.

### Then `project/`, before any product code

`MANDATE.md`, `ROADMAP.md`, `TEAM.md`, `STATE.md`, and the root `CLAUDE.md`. **No decision log** —
see `RULES.md`, *rewrite the record; do not append to it*.

Install the **no-comments and no-polling hooks** and drive each once with a planted violation, and
once with a command that only names what it forbids. Decide and record
**whether this project has a runner** (`GATES.md`).

### Iteration 0 is always Foundation

Scaffolding, module boundaries, tooling, and:

- **The gates green on day one**, including a build of the real deployable artifact.
- **The gate script, with both tiers and its run record, and the lane wrapper every heavy job goes
  through** (`GATES.md`). Each driven red once — including the failure aggregation, with a command
  that contains `"` and `%`.
- **A real test command for every layer that exists.** Never a no-op that exits 0.
- **The architectural bet enforced by a lint rule, not by a convention**, wherever it can be. If the
  bet is "one writer", a rule that fails the build on a second writer is worth more than any amount
  of prose, because the failure mode — silent divergence — is invisible.
- `project/` committed.

No features.

---

## The iteration loop

### 1 — Spec

**One document**, written by the lead, docs only. A second specification document is a
REQUEST-CHANGES.

- **Cap it, and make the cap a command** rather than a sentence. A rule nobody can run is a rule
  everybody re-derives, and a cap stated in prose draws a different number from every agent that
  measures it.
- It says only what the code and the artifact cannot: what the owner decided, how we build, what
  *done* means, and what will bite.
- **Numbered acceptance criteria**, independently checkable, each assigned to a role that is actually
  staffed.
- **Write a criterion after the ruling, never from a paraphrase of it.** Criteria drafted from the
  owner's words alone invent sites and misattribute the ask.

Where the iteration adds a surface, the owner approves an **artifact** first and the spec points at
it; where it adds none, there is no artifact and the spec says so. Do not invent one to satisfy a
step.

**Where the direction is open, the artifact is a pick among options.** Build the candidates side by
side in a throwaway sandbox — never in the product — and let the owner choose in one sitting. The
sandbox does not merge; only the picked options become PRs, each reviewed as any other.

**Porting an approved look, the spec lists what made it work.** The sandbox version that won had
properties — varied scale, a hero piece, open space, the placement that framed the content — and a
port can keep every element while losing all of them. A criterion that the elements *exist* is
satisfied by that port (`GATES.md`, *Proving a pin*). So name each property that made the approved
version read as it did, as its own checkable criterion, and pin the properties rather than the
presence.

### 2 — Build, in parallel

One builder per PR, own worktree, real install. **One coherent change per PR**, and the change lands
whole — the data model a screen needs lands with it. **Each round is a fresh agent**, and the spec
names which builder each PR gets (`ROLES.md`, *Model by role*).

### 3 — Verify

Integration drives the real artifact and reports criterion by criterion: what it ran, what it saw,
pass or fail. "Looks good" is not a report.

**When builders cannot see the surface.** A builder with no way to drive the artifact can change
how a surface looks but cannot judge it. Run the loop around that: the builder pushes; the lead
builds that head, plays it and captures every view; the lead writes notes against the captures; a
fresh builder round applies them. Each pass is a round, and the captures are the evidence the next
brief cites.

### 4 — Review

The reviewer drives a control. See `ROLES.md` and `GATES.md`. This step is the product.

### 5 — Merge

**Two greens.** A PR does not merge on a NOT-RUN: that is a third *answer*, never a third *pass*.
Integration's run is the one that closes it, **on the head that actually merges**, and the gate
record there is full tier. Rounds before it run the fast tier (`GATES.md`, *Two tiers*).

### 6 — Handback

**Standard, every iteration — not a courtesy.** The loop does not advance until the owner has
reviewed. **Before it, the lead plays every changed surface itself** (`ROLES.md`, *The lead*), so the
owner is not the first to see a defect no test can.

Post a packet they can **use**, written for someone far from the engineering (`ROLES.md`, *Talking
to the owner*): where we are and whether it worked, in plain language (not PR numbers — what can they
now do that they could not before); exactly how to see it; the one or two decisions that are theirs,
each with why they care and a recommendation; what was deliberately left out; and anything you are
not confident about. The criteria with results, how each was verified, and the calls the lead took
itself go in `human-followups/<round>/` for whoever wants the detail — not in the message.

**And every owner directive the iteration recorded, quoted verbatim, for them to confirm.** It is the
only claim in the whole method that no reviewer can check.

**Every check only the owner can run gets a line in `STATE.md` the moment it is handed to them** — a
live purchase, a console setting, a real device, a real inbox — and the line is deleted on their
confirmation. A step handed over in conversation leaves no artifact, so at close-out the lead cannot
tell a check that passed from one that was never run, and the criterion it stands for reads as done.

Then **stop**. The next move is theirs. "Nothing, ship it" is a complete answer; an empty handback
advances the loop, a skipped one does not.

### 7 — Close out

**Triage the owner's follow-ups first, before anything else.** Every item into exactly one class,
out loud — silence on an item is how a real request becomes a forgotten one:

| Class | Where it goes |
|---|---|
| **Fix now** | The iteration is not done — reopen it |
| **Next iteration** | The next spec |
| **Carve out** | Its own iteration. Never blow the guardrail |
| **Carry-forward** | `STATE.md`'s open work, with enough detail to act on cold |
| **Won't do** | Said plainly with the reason, to their face |

Report the triage back; their reclassification wins. **A ruling covers what it says, not what sits
beside it** — check the ruling's own words both ways before adding to or removing from the owner's
decision list.

Then update `STATE.md` (**enumerate its sections before you edit and diff the row set afterwards**;
never replace a section wholesale), flip the roadmap, and give an honest two-line retro: what the
roster caught that no gate would have, what was re-derived versus trusted, and anything reported
green without being verified.

**Close-out is not paperwork.** It is the reason the next session does not cost an hour of
re-explaining. Do it while the context is still in your head.

---

## PR discipline

- **One coherent change per PR**, with its tests and its schema.
- **Feature branch → PR → review → merge.** Squash or not, consistently.
- **Commit and push only as work completes.** No force-pushing a shared branch without the owner
  saying so.
- **Verify the branch before every commit.** A sub-agent without a worktree can switch the lead's
  branch out from under it.
- **Temporary artifacts go to a scratch directory, never the repo root**, and are deleted **by name**
  when the check is done — the directory is shared with every other agent, so a glob delete takes
  somebody else's evidence.
- **Never put a read and a cleanup in the same command.** A failing artifact is the only copy of its
  own explanation.

## Scope change

An iteration's guardrail is the scope boundary, and the answer to "this is bigger than we thought" is
**carve it out**, never cram it in. A phase boundary is worth stating as a question the work can be
asked — *does it enter, edit or read back one record?* versus *does it move data or act on the
collection wholesale?* is one shape that works. A boundary stated as a question settles disputes the
list of features will not anticipate.

**Tombstone a dropped or renumbered item in place.** A numbered row deleted with the rest renumbered
repoints every later citation while each still resolves to a real row — the only failure of its kind
with no local symptom.

## Definition of done

- [ ] Every numbered criterion verified by someone who did not build it
- [ ] Every guardrail checked and holding
- [ ] The full-tier gate green at the merging SHA, reported with its record, e2e as green/red/NOT-RUN
- [ ] Where it deployed, the deployed artifact booted on a real client and every live service exercised
- [ ] Integration drove the real build end to end
- [ ] New behavior has pins **proven** red by reverting the behavior
- [ ] The owner has reviewed it, and their follow-ups are triaged and placed

If a box is unchecked, say so plainly rather than closing anyway.

## Adapting this

The spine is the loop, the roster, the gate discipline and the rules. **Everything stack-specific
belongs in a profile** — the commands, what integration drives, the lane rules, the platform traps.
See `../profiles/README.md` for what a profile owes, and write one the first time a trap costs you an
hour.
