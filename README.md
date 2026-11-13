# Agentic Project Primer

**This is how we build software.** Not a framework and not a library — a *method*, extracted from
real projects that shipped: nineteen iterations and a signed app on a physical device from one, a
standalone web viewer from another.

Point Claude at this directory, hand it an idea, and it should know how to run the whole thing
without you re-explaining the process every session.

---

## The shape

**A spine, plus a profile.**

```
spine/            The method. Stack-agnostic, and complete on its own.
  PLAYBOOK.md       kickoff → iteration loop → close-out
  ROLES.md          lead / builder / reviewer, briefing, lifecycle, worktrees
  GATES.md          what a gate is, how to report one, every way one has lied
  RULES.md          the load-bearing rules, each with the incident that bought it
  templates/        everything bootstrap.sh installs
profiles/         What the spine cannot know: the commands, the driver, the lanes, the traps.
  native-mobile/    React Native / Expo to iOS, Android and web from one source
  web/              a browser application with no native target
```

**The spine does not change between projects.** A profile adds; it never contradicts. If a profile
needs to overrule a spine rule, the spine rule is wrong — fix it there. See
[`profiles/README.md`](profiles/README.md) for what a profile owes and how to write one.

## Use it

**New project, from an idea:**

```sh
mkdir -p ~/Projects/my-new-thing && cd ~/Projects/my-new-thing && git init
~/Documents/Projects/agentic-project-primer/bootstrap.sh --profile web .
```

Omit `--profile` for the spine alone. `--list-profiles` shows what exists. Then write `IDEA.md`,
open Claude Code in the new directory, and run `/kickoff` — or paste the kickoff prompt from
[`START_HERE.md`](START_HERE.md).

**Existing project:** run `bootstrap.sh` in it anyway — nothing is overwritten — then run the
*Adoption* prompt in `START_HERE.md`.

**Every session after that:** `project/STATE.md` is the entry point. A plain "continue" works.

## The method in eight sentences

1. A **lead session** orchestrates short-lived **builder** and **reviewer** sub-agents. It writes the
   spec, staffs the work, arbitrates, merges, and hands back. It writes no product code.
2. All durable context lives in **`project/`**, which is **rewritten rather than appended to** — so a
   fresh session in three weeks starts as informed as the one that wrote it, without reading a
   chronology.
3. Work ships in **iterations**: a numbered slice with a one-line goal and numbered acceptance
   criteria.
4. Each iteration starts with **one spec document**, capped. Where it adds a surface, **the artifact
   the owner approved is the design spec**; **the interface contract is code.**
5. Builders run **in parallel**, one per PR, each in its own worktree.
6. Every PR merges on **two greens**: a reviewer's APPROVE and a **gate reported with its command and
   its pushed SHA**, with every result stated as **green / red / NOT-RUN**.
7. **A review with no driven control is not a review** — the reviewer produces a red it caused or
   says why none was possible. This is the load-bearing step; everything else is scheduling.
8. **Every iteration ends by being handed back to the owner**, whose change-list outranks the specs.
   The loop does not advance until that happens.

## What changed, and why it is worth reading the rules

The first version of this primer had seven roles, three spec documents per iteration, a decision
log, and CI assumed. Every one of those was removed by evidence:

- **Seven roles produced an iteration with 99 commits and zero lines of application code.** Now
  three.
- **Three spec documents produced 5,216 lines for four screens** a working prototype already showed.
  Now one, capped, with the cap expressed as a command.
- **The decision log had to be deleted three times.** Now there is none: rules live in `TEAM.md`,
  state in `STATE.md`, history in `git log`.
- **CI was assumed; one project's was billing-blocked for its entire life.** Now a gate is defined
  so that it works either way, and whether you have a runner is a kickoff decision you write down.
- **A rule repeated in three documents was still violated in nearly every PR.** The same rule behind
  a hook was violated zero times.

`spine/RULES.md` carries each of these with the incident attached, because a rule without its story
gets ignored the first time it is inconvenient.
