# STATE

> Where we are, right now. **Read first every session; update last.**
> Architecture and commands: root `CLAUDE.md`. Vision and guardrails: `MANDATE.md`. The process:
> `TEAM.md`. The stack's gate and traps: `PROFILE.md`.
>
> **This file holds what is TRUE and OPEN.** Closed work is deleted, not struck through — history is
> in `git log`. **When a number in here goes stale, replace it with the command that prints it**;
> refreshing the digits buys one iteration and re-rots.

---

## Now

**It.\<N> — \<name>: \<status>.** \<What shipped and what a user can now reach. What is in flight.
What the next change is. No counts that can move — name the command instead.>

## Start here — the landmines, each of which fails SILENTLY

\<This is the most valuable section in the file. One bullet per trap: what it is, **why it is
silent**, and **what pins it**. A trap with no pin is an open item, not a landmine — move it down.>

- **\<Trap>** — \<why nothing goes red when it happens> \<what pins it, by symbol or command>

## Hard constraints

\<Facts about this project that cannot be changed by wanting them to be different. Each one should be
something an agent could waste an hour rediscovering.>

- **Does this project have a runner?** \<Yes, and the gate is its result on a pushed commit. / No —
  the gate is a local run reported with its command and its pushed SHA.> See `PROFILE.md`.
- **Code comments are blocked by a hook.** `.claude/hooks/no-code-comments.sh` runs `PreToolUse` on
  `Bash` and denies a commit or push that adds a comment line. The exceptions and the
  `ALLOW_CODE_COMMENTS=1` override are in `TEAM.md`.
- **Polling is blocked by a hook.** `.claude/hooks/no-polling.sh` refuses a long `sleep`, a sleeping
  `while`/`until` loop and `watch`. Long jobs run in the foreground, or with one blocking wait on
  their process id.
- **Gate records live in `<record directory outside the repo>`**, and every heavy job takes the lock
  through `<lane wrapper>`.
- **Counts are a command, never a figure here.** \<Name the command that prints the test totals.>
- **\<Platform constraint>** — \<e.g. a frozen migration, a binding that cannot carry a type, a
  property that is inert on one platform.>

## Build and serve

\<The exact commands to get the thing running, per target, including anything non-obvious about how
it must be served. A session that cannot start the app cannot verify anything.>

## Open defects — none blocking, each with its mechanism

- **\<Defect>** — \<what is wrong, the mechanism, and why it is not blocking.>
- **Known flake: \<test, by name>** — \<how it fails. A fast-tier red that hits only this is re-run
  alone before it counts.>

## Open work

\<Deliberately deferred, not forgotten. Each with enough detail to act on cold: what, why deferred,
and what would trigger doing it.>

- **\<Item>** — \<detail, and the trigger.>

## Recovering from \<the unrecoverable state>

\<If this project can get into a state the app cannot recover from — a corrupt local database, a
failed migration, an orphaned credential — write the procedure HERE, before you need it, including
**which obvious attempts do not work**. This section is written on the first iteration that makes
such a state possible, not after someone hits it.>
