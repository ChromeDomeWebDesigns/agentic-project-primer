# Gates

**A gate is the only thing standing between an agent team and a confident wrong answer.** This file
is what a gate is, how to report one, and every way one lies.

Each profile in `profiles/` states the actual commands for its stack. This file is the discipline
that applies to all of them.

---

## Decide at kickoff whether you have a runner

**Say which, in `project/STATE.md`, in the first session.** A project that inherits an unexamined
"CI is green" assumption rediscovers the answer the expensive way.

**With a runner**, the gate is the runner's result on a pushed commit, and the local command exists
to save you a round trip. **Without one** — no budget, no minutes, a private machine — the gate is a
**local run reported with its command and its pushed SHA**, both halves, because neither sees the
other:

- A command with no SHA does not say *which tree*. A gate run against a dirty tree tests neither the
  committed state nor the pushed one.
- A SHA with no command does not say *what was checked*.

So: **assert `git status --porcelain` is empty before and after, and that HEAD did not move.** Then
report both halves. This works — and it only works written down, which is why the gate script below
asserts it rather than the agent.

## The shape of the chain

```
install → typecheck → test → lint → build the real deployable artifact
```

Then the end-to-end suite, separately, because it is slow and because it must be reportable on its
own. **The build is part of the gate**: a tree that typechecks and tests green can still fail to
produce the thing you ship.

## Two tiers: fast for a round, full for the merge

**An intermediate round runs the fast tier. The head that merges runs the full tier, once.**

- **Fast:** install, typecheck, the unit tests of the changed workspaces and of every workspace that
  depends on them, the cheap repo-wide checks, lint, and a small tagged smoke subset of the
  end-to-end suite. **A change to a file no workspace owns runs every workspace's tests**, because a
  root config reaches all of them and has no dependency edge to trace.
- **Full:** the whole chain and the whole end-to-end suite.
- **A merge needs a green full-tier record at the exact SHA that merges.** A fast green on an
  earlier head is a statement about a different tree.

**Select the smoke subset by a tag, never by a file.** A file grows with every test added to it, so a
fast tier built on one quietly becomes a full one. Tag the few tests that cover boot, the main read,
one write round-tripped through storage, and navigation.

**Name every known flake in `STATE.md`.** A fast-tier red that hits only a named flake is re-run
alone before it counts; an unnamed one is chased as a defect.

## The gate is a script, and every run writes a record

**Every gate runs through one committed script, never a chain an agent types.** A typed chain drifts
between agents, and its result lives only in a transcript.

The primer ships no gate script, because the stages are the stack's. Build it on the foundation
iteration to this description:

- **It takes `--tier fast|full` and `--agent <name>`**, and refuses to run without both.
- **It refuses a dirty tree and an unpushed SHA**, and records the refusal as the run's result. A tree
  dirty after the run, or a HEAD that moved, reds it.
- **It writes one JSON record per run, to one directory outside the repo**: SHA, branch, tier, agent,
  the affected workspace set and why, and each stage's command, start, end, exit code and log path,
  plus the end-to-end result as green / red / NOT-RUN. Outside the repo, because a record inside it
  dirties the tree it checks, and every worktree must write to the same place. **Write it before the
  first stage and rewrite it after each**, so a killed run leaves a record saying *running* rather
  than nothing.
- **It plans the fast tier from the diff against the merge base**: map each changed file to its
  workspace, walk the dependency graph to every dependent, and take every workspace when a file
  belongs to none. Documentation paths affect none.
- **It takes the lane lock before its first stage** (see *Contention*), and records how long it
  queued, so lane wait is never read as gate time.
- **It checks that the test servers' ports are free before the end-to-end stage**, and records
  NOT-RUN and reds when one is not. A stale server makes a browser suite run nothing and exit 0.

**The record is the report's evidence: cite its path.** A reviewer facing the identical SHA at the
tier the brief names **reads the builder's record and its stage logs instead of re-running**, and
still drives its own control.

### Aggregate failures without building shell strings

A stage that runs several commands and reports every failure, not just the first, is tempting to
build as one shell string: each command followed by `|| failed="$failed <command>"`, then
`printf "$failed"`. **That greens a failing stage.** A command containing `"` closes the string
early, so the assignment becomes an environment prefix on a stray word and never sets the variable.
A `%` in the variable used as a format garbles the list. Neither reports an error.

**Never interpolate a command into a shell string the gate builds.** Run each command as its own
child process and collect the exit codes in the script, or record the failing command's index in the
shell and print the names from the script's own list. Drive it once with a failing command that
contains `"` and `%`, and see the stage red.

## Report every result as green / red / NOT-RUN

**Three answers, always.** An instrument that cannot say *I could not tell* will say *clean*, and
"not run" and "green" are the same sentence unless you require three answers.

- **Read arm counts, not exit codes.** Zero arms is a third answer; so is zero collected files. Check
  zero skipped, zero todo, and that the total is what the tree owes.
- **Read each stage's status from the artifact that stage wrote**, and say in the report where you
  read it. A pipe hands the shell the pager's status, so `cmd | tail` steps over a failure. A marker
  echoed to another stream reports the marker's success. A wrapper exits 0 for having launched
  something. **The thing that reports success must be the thing that could fail.**
- **A fast gate is not a skipped gate** — know roughly what the chain costs when workspaces run in
  parallel, and verify per stage rather than inferring from the clock.

## The four ways a gate fails silently

**Assert on a gate's configuration, not on its output.**

| Shape | What it looks like | The tell |
|---|---|---|
| **Absent** | The gate produces no output, so the run is green | Narrow a rule's file glob and nothing reports — there is nothing to violate |
| **Disabled** | A rule that fires on ordinary code is switched off within a week | Precision at the boundary is what keeps a rule alive |
| **Unproven** | The gate has never been seen red | Break it deliberately once, watch it red, restore it |
| **Unenforced** | The thing exists but nothing requires it | A token nobody must use; a threshold defined in a config the command never reads |

**The remedy is always an assertion about the configuration, never a run of the tool it configures.**
A per-file coverage threshold defined in a test config, with the command run without the coverage
flag, enforces nothing — *a defined-but-unenforced threshold is a comment wearing a config's
clothes.*

## Proving a pin

- **Every new gate is deliberately broken once**, watched go red, and restored.
- **Every regression pin is proven by fix-revert**: undo the fix, watch the test fail, redo the fix.
- **Assert the mutation landed before trusting the result.** A control that cannot fail endorses the
  instrument it was meant to test. See `RULES.md`, *a control that cannot fail endorses the instrument it was meant to test*.
- **An assertion that something EXISTS is satisfied just as well by a test that queries nothing**,
  and **an assertion that something is NOT there is satisfied just as well by a missing mechanism.**
  Make the thing move — rename the label, remove the guard — and watch the arm red.
- **A positive control must be in the same state as the real run.** "I watched it go red" only proves
  the gate fires in the state the watcher was in.
- **Pin the distribution, not the absence.** "Nothing is overdue" passes just as happily when
  everything has silently become *approaching*.
- **When a fix removes a precondition, grep for the tests that used it as their failure trigger.**
  Renaming a symbol is a compile error; removing a precondition is not.

## Running the chain

- **Run the full-repo command, never the per-workspace one.** A repo-wide check often lives in one
  package and scans another, so an agent that runs the suite in the package it is editing sees green
  and pushes a tree the full command reds. The fast tier runs per workspace only because the script
  derives the set from the dependency graph and runs the repo-wide checks beside it.
- **Lint from the repo root only.** A linter invoked inside a workspace can resolve a different
  config and false-positive a cross-package rule.
- **Derive the workspace set from the script that checks it**, not from the architecture section of a
  guide. The guide and the script drift, and the script is the one that runs.
- **A test count that goes UP without new tests is a symptom** — usually compiled copies of a suite
  emitted into a build directory, which then go green against source that no longer exists.
- **Every layer that exists gets a real test command on the foundation iteration.** A script that
  echoes and exits 0 is worse than nothing: it manufactures a false green, the aggregate runner
  reports success having tested nothing, and the bugs collect in the untested layer. If you must stub
  it, make it **fail loudly** until it is real.

## Contention

**A red taken inside a contended window is VOID until re-run alone. A green under load was never in
doubt.** The only way a green lies is by omitting work, which the arm counts catch.

**The lane to protect is CPU, not ports.** A unit suite that binds no port is invisible to a port
check, so "nothing is listening" is not "nothing is running."

**Every heavy job takes the same lock, through one wrapper**: a gate, a native build, an emulator or
simulator run, an ad-hoc test run. A rule saying who may run while something is in flight is checked
by looking, and looking sees ports, not CPU. Heavy jobs outside the lock exhaust the machine and
collide on ports, and the reds they produce read like defects.

The lock is an atomic create — `mkdir` of a lock directory — holding the holder's pid, agent, SHA and
start time. A waiter queues and names the holder once. **It takes the lock over only when the
holder's pid is dead**, so a killed run never wedges the lane. Release it on exit and on interrupt.

## Two overlapping changes need a third gate

A green is a statement about **one tree**, and a merged tree is a third tree. Where a branch is based
on current `main`, a fast-forward makes the gated tree and the merged tree identical and nothing more
is owed. Where it is not, take the merge commit and gate the result.

- **A merge without a conflict is a textual verdict, not a tested one.** Git compares lines; two
  branches that each change a different side of one contract merge cleanly and break together. With
  builders in parallel, **re-gate main after every merge of overlapping work**, before the next merge
  lands on top of it.
- **Verify a base with `git merge-base --is-ancestor`**, not with a subject line — two commits can
  carry identical trees on different chains.
- **Check the remote before rebuilding.** A correct base does not mean the work is unbuilt; one
  `ls-remote` beats a duplicate round.
- **A commit that touches a shared spec or config invalidates every live branch's gate.** Batch those
  commits, or re-gate the branches.

## What a gate cannot see

**No tier boots the deployed artifact.** The end-to-end suite serves the build itself, and a local
emulator of a cloud service models neither its permissions nor its cross-origin policy. So a hosting
rule that drops a file, a service identity missing a role, or a cross-origin refusal passes every
tier and fails only live. A permission refusal then surfaces as whatever error the client maps it
to, which reads as a product bug.

**A deploy is checked by booting the deployed site in a real browser** — or, with no web target, the
released build on a real client — **and exercising every live service it uses**: sign in, a write,
an upload and a download, each read back. Report it as its own result, green / red / NOT-RUN, beside
the gate and never folded into it.

**No pin on the source sees the screen.** A test that asserts the value the code writes passes
whether or not the platform renders it: a runtime can override one property when another is set, a
layout can clip what the source sized correctly, and the pin stays green over a screen that is
wrong. **Integration reads the rendered result** — the property as the running artifact reports it,
and a capture of what the user actually sees — and the pin is written against that reading where the
platform lets a test reach it.

**A driver's capture is evidence about the driver.** A capture tool can leave out layers the user
sees and can return a frame from before the last change. Before calling a look correct or broken,
confirm it from a second source — a capture of the real window, or the live property read back from
the running artifact.
