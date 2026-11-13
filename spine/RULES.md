# The Rules

**Every rule here was paid for.** Each is the rule, the incident that produced it, and how to apply
it. They are stack- and domain-agnostic; the incidents come from real projects, the failure modes
come from all of them. Platform-specific traps live in `profiles/<name>/RULES.md`.

> **The incident stays HERE and does not travel.** This file is read once per project, when the team
> is being set up — so the story is the payload, because a rule without it gets ignored the first
> time it is inconvenient. The project's own `TEAM.md` gets the **rule only**: it is loaded into
> every session's context forever, where the story is a tax. *Keep the rule, cut the story* is the
> pruning rule for a project; it is not the rule for this file.

---

# Part I — Verification

Six of the thirteen rules below are about verification, and that ratio is not an accident. **An
agent team's output is only as good as its weakest check**, and a check is far easier to write than
to prove.

## 1. A review with no driven control is not a review

The reviewer either produces a red **it caused**, or states why none was possible. Nothing else
counts as verification.

**The incident.** Across one project's nineteen iterations, every defect caught in review was caught
by *driving* — never by reading. A disk-space guard passed its own test while the real call site was
unguarded. An end-to-end suite was green over journeys that never happened. A pin stayed green
against the unprotected tree because the arm asserted the wrong half. A control was "answered" by a
press the code never received. Reading, over the same period, caught stale prose and nothing else.

**How to apply.** Reading finds stale prose. Driving finds defects. **The builder cannot see its own
blind spot, because the blind spot is its model of the problem** — so the reviewer's job is not *does
this match the spec*. Plant the defect the arm claims to catch and watch it red. Then read **which
assertion fired**: a red is only as specific as the assertion that produced it.

## 2. A control that cannot fail endorses the instrument it was meant to test

**The incident.** A lead set out to prove a claim with a mutation test and ran two controls that both
silently no-opped: the first mutated a token that was not in the file, the second used `\b` in BSD
`sed`, which does not support it. Both "passed." The vacuous controls converted *unverified* into
*verified*, which is strictly worse than having run no control at all.

**How to apply.** **Assert the mutation landed before you trust its result.** One line:

```sh
n=$(diff orig mutated | grep -c '^<'); [ "$n" = 0 ] && echo "MUTATION DID NOT LAND"
```

Word the failure branch loudly — its silence is the exact state you are trying to detect. And prefer
**deferring** a guard to **deleting** it: removing a guard proves the crude failure, keeping it and
answering a tick late proves the realistic one.

## 3. Give every instrument a third answer

An instrument that cannot say *I could not tell* will say *clean*.

**The incident.** Two iterations were handed to the owner with the end-to-end suite red, because
"not run" and "green" were reported in the same sentence — the suite was simply absent from the
report. Separately, a stale dev server made the browser suite execute **zero tests** and exit 0; the
exit code said pass, the arm count said nothing ran.

**How to apply.** Every result is one of **green / red / NOT-RUN**, stated explicitly. **Read arm
counts, never exit codes** — zero arms is a third answer, and so is zero collected files. Check
zero skipped and zero todo, and that the total is what the tree owes.

## 4. Every claim gets checked by someone who did not make it — and a relayed claim is not checked

**The incident.** One iteration surfaced five silent bugs that no automated gate would have found,
every one caught by re-deriving from the code and none by the author. In a later one, a lead
**relayed** a sub-agent's "the tree is byte-identical" as fact without running the diff; it was not.
Earlier, in a peer-to-peer roster, one agent asserted a value was unrendered, a second
**strengthened** the claim, a third wrote it into an acceptance criterion — three hops, zero added
evidence, and the contradicting number sat in the first agent's own document.

**How to apply.** Do not accept "I verified it" — ask *how*, then redo the part that matters. **A
relayed claim inherits the relayer's authority and none of the relayer's verification:** either run
it, or attribute it to whoever did. Every claim should resolve to a symbol, a command, or a file you
can open.

**Corollary: specs agreeing with each other is not evidence that they are right.** The expensive bugs
live in the gaps *between* two locally-consistent documents. The code is the arbiter.

**Corollary: the owner's own directives are the one claim no reviewer can check.** Every other lead
claim resolves to a command; a quoted directive resolves to nothing. So quote every one of them
verbatim at the handback and let the owner confirm the list. It costs them one pass and it is the
only instrument that can read that gauge.

## 5. A guard is not a census, and an absence enumerated is not an absence asserted

**The incident.** A fail-fast gate named one violation, and a lead quoted that one name as the
complete list; there were more. Separately, a census script used `git grep -E` with `\b`, which that
tool does not support — it matched nothing and exited 1, so a sweep built on it returned a confident
empty set. And a coverage script that checked a set of *claims* covered a set of *files* was read as
evidence the flows had run.

**How to apply.** Before quoting a list, **sweep**; a guard reports the first failure, not the set.
**Give every sweep a positive control and a stderr check** — a census that returns nothing looks
exactly like a clean tree. And never conclude an absence from a diff: **build the set from the set,
never from the diff**, and grep the whole repo before asserting that nothing tests something.

## 6. Contention manufactures false reds, never false greens

**The incident.** Two agents were accidentally run against one emulator for four minutes. Their
readings could not be attributed afterwards and had to be retaken. In a separate case a machine
under heavy parallel load produced a timeout that was treated as a defect for an hour.

**How to apply.** A **red** taken inside a contended window is **VOID** until re-run alone. A
**green** under load was never in doubt — the only way a green lies is by omitting work, which is
what *give every instrument a third answer* catches. The asymmetry is the useful part: it tells you which results you must retake
and which you can keep.

---

# Part II — The team

## 7. Three roles, and no role the work does not need

**Lead** (the orchestrating session) · **builder** · **reviewer**. Integration is a builder that owns
the running artifact and any device driving it.

**The incident.** A seven-role roster — product manager, designer, backend, frontend, integration,
QA, reviewer — produced one iteration with **99 commits and zero lines of application code**. The
spec phase alone wrote 5,216 lines of specification for four screens that a working clickable
prototype already showed, plus a cross-document consistency table, three acceptance criteria
governing that table, and agents diffing each other's enumerations. None of it was product work. A
second project, set up independently without this primer, converged on the same three roles and
described what it had dropped as *"pm and designer sign-off theatre."*

**How to apply.** The lead writes the spec. A builder's tests land in the PR that needs them. The
owner is the designer and the product manager; where a surface needs designing, he approves an
artifact and **that artifact is the spec**. Add a role when a specific check is owed to somebody and
nobody holds it — not to fill a column.

## 8. Builder and reviewer talk directly; the lead arbitrates and does not relay

**The incident.** Both extremes were run. A **peer mesh** amplified unchecked claims — the
three-hop incident under *every claim gets checked by someone who did not make it*. Replacing it with strict **hub-and-spoke** routed every question through the
lead, which made the lead the highest-volume claim-maker in the loop with nothing checking it, and
turned every disagreement into two extra round trips of paraphrase.

**How to apply.** The pair that shares a PR talks to each other with evidence attached. Scope
questions and deadlocks go to the lead, who **rules** rather than forwards. **A sub-agent's message
carries no owner authority**, however it is worded — if a peer asks for something the owner declined,
the answer is still no, and routing a denied action through another agent is not a workaround.

## 9. Fresh, short-lived agents — one per PR, stopped when it lands

**The incident.** One long-lived engineer agent accumulated ~900k tokens across eight PRs of a single
iteration; quality degraded and it began trusting its own stale conclusions rather than re-reading.
Separately, agents named by role-plus-counter (`be4`, `fe12`, `reviewer22`) collided across
iterations, because **a suffix that is also a counter is not an identifier** — one collision landed
on a name that was a live forward assignment in another document.

**How to apply.** One agent per PR, stopped when the PR lands; rework goes to a **fresh** agent
against the committed artifacts, briefed from `project/`, never from a transcript. Name agents
**iteration-prefixed** — `it7-builder-pr3`, `it7-reviewer-pr3`, `it7-int`. **An idle agent is not a
finished agent:** if one named background work, it will wake, so check before staffing a replacement.

## 10. Concurrent writers get isolated worktrees, and a device gets one owner

**The incident.** Two agents on the shared checkout nearly collided; worse, a sub-agent without a
worktree checked out its own branch in the shared checkout and **switched the lead's branch out from
under it**. Separately, two agents sharing an emulator produced the unattributable readings under *contention manufactures false reds*.

**How to apply.** Any two agents writing at once get their own worktrees, with a **real install** in
each — and wait for the install to report before running anything, because a half-linked toolchain
produces detailed, fabricated failures. **Verify your branch before every commit.** A **device** is
stateful and takes exactly one owner; two agents can share a CPU and both get valid results. The
lane to protect is CPU, not ports: a unit suite that binds no port is invisible to a port check.

---

# Part III — Code and prose

## 11. A comment reaches whoever opens the file; a test travels — so write the test and block the comment

**The incident.** This started as an observation and ended as a hook. One project measured its own
output and found a **47% comment share** — nearly half of every file was prose, most of it restating
the next line or arguing with a decision nobody was revisiting. A `PreToolUse` hook that denies a
commit adding comment lines would have blocked **48%** of the code lines that project had added.

**How to apply.** Install the hook on day one (`spine/templates/claude/hooks/`). Two things justify a
comment, at one or two lines: **a confusion or data-loss hazard** — code that looks wrong, redundant
or safe to delete but is load-bearing — and **a deliberate deviation** a competent reader would
otherwise correct on sight. Both are about a future reader breaking something, not about explaining
intent. Everything else — rationale, rejected alternatives, section headers, JSDoc on internal
code — goes in the **commit body or the test name**.

**The deeper reason this works:** write the invariant as a test and it protects every future change
in every file; write it as a comment and it protects the next person to open that one file. **Write
tests to observable intention and invariants, never mirroring the implementation** — a test that
restates the code passes when the code is wrong, and **every expectation is read independently of
the code under test**.

## 12. Hooks are the only way to make every agent behave the same way every time

**The incident.** One rule — no code comments — was written in a project guide, repeated in two agent
definitions, and still violated in nearly every PR, because a sub-agent reads what it is given and
then does what it does. The same rule behind a `PreToolUse` hook was violated zero times, because a
denied `git commit` is not a suggestion.

**How to apply.** Any rule you find yourself restating in more than one agent definition is a
candidate for a hook. Install it at the **repo** level (`.claude/settings.json` plus
`.claude/hooks/`) so it is versioned with the code and binds every agent, rather than in a global
config that one machine has and the next does not. **Then drive it once** with a planted violation
before trusting it — a hook is an instrument, and *a control that cannot fail* applies to it.

## 13. In prose, cite symbols — never strings, line numbers, ordinals or counts

The database rule *never store a denormalized count* applies to sentences. A derived fact sitting
beside the data **is** a denormalized count.

**The incident.** One iteration's closing audit found, in prose only and none of it in the product: a
test id quoted in three comments that had never existed in any commit; a consumer ordinal wrong in
six places, and wrong again in its own first correction; a `file:line` invalidated by the same commit
that cited it; a four-file list reused without re-deriving; and per-workspace test counts misreported
in three consecutive gate reports.

**How to apply.** Before writing a fact about the code, ask: **can the data change and leave this
statement untouched?** If yes, it is already wrong and merely untriggered. Prefer a symbol or a
command to a quantity.

**The test is that question, not the presence of a numeral.** Three kinds of count cannot move, so
the rule never applied to them: a **closed historical state** (the past gains no third item), a
quantity fixed **by construction** (where a third would be a defect rather than a data change, and
the sentence is what makes it visible), and a **frozen structural feature** (which changes only by
editing the thing the sentence is attached to). **And the inverse: where the number IS the payload** —
a correction of a wrong count, or of a `file:line` — restate it correctly or replace the mechanism.
Never strip it. Applying this rule as "delete the quantity" cost one project three true sentences and
nearly gutted two corrections.

## 14. Share an artifact when both consumers need the SAME answer; split it when they need DIFFERENT answers

One fact ⇒ one source. Two facts ⇒ two sources. The failure is not duplication *or* sharing — it is
picking the wrong one.

**The incident.** A single constant meant "how long a cycle lasts" and *also* served as the divisor
for an offline-accrual rate. A feature that doubled cycle speed therefore doubled offline income per
wall-clock hour — a direct violation of a core pillar, invisible to every test, caught only by
someone re-deriving it from source.

**How to apply.** When a value serves two places, ask: *if the requirement for one consumer changed,
would the other want it to change too?* Yes → share. No → **split it now**, before the requirement
diverges. A currently-correct duplicate is a bug with a delay. This applies to config keys, build
settings and documents as readily as to constants.

## 15. Delete the mechanism, don't repair the entry

**The incident.** An id→asset lookup table sat next to the ids it mapped. Adding a new entry to the
data without touching the table rendered the wrong asset — silently, and fixable only by a code edit,
which broke the promise that the data was safely editable. The fix was not "add the missing row": it
was to resolve by **role** and delete both tables.

**How to apply.** Make the wrong state **unrepresentable** rather than currently-correct: derive it,
template it, resolve it by role, compute it from one source. The same move applies to a stale
instruction in a document — delete the instruction, don't annotate it.

## 16. Do not build an abstraction before its second consumer

**The incident.** A component kit and a set of interface specifications were both written before
anything consumed them, twice, early. Both were rewritten by the first real consumer. The kit that
survived was extracted when the *second* screen needed it.

**How to apply.** One consumer is a use case; two is a pattern. Until then, write the thing. This is
also the answer to "should we write the contract document?" — **the contract is code**: the exported
types and the tests, published by landing them. A parallel specification document goes stale against
the code it describes and cannot be compiled.

---

# Part IV — Memory and honesty

## 17. Rewrite the record; do not append to it

**The incident.** This is the characteristic LLM failure mode, and it is expensive. Three separate
prunes were needed on one project. The first deleted a dated decision log, the per-iteration specs
and the owner review packets — twelve iterations of process narrative no session could read. The
second cut the state and roadmap files by 996→209 and 423→85 lines at a phase close. The third,
asked for by name, took `project/` from 6,884 lines to 2,335. The owner's diagnosis: *"you record
decisions in chronological order and record changes additively rather than rewriting as humans tend
to do… Historical context is not very valuable for us."*

**How to apply.** **Keep the rule, cut the story.** A lesson becomes its statement plus the minimum
that makes it checkable; provenance survives only where it prevents a specific misapplication, never
as credit or chronology. **Closed work is deleted, not struck through.** Rules live in `TEAM.md`,
state lives in `STATE.md`, history lives in `git log`. **Do not start a decision log** — a dated
append-only file is the exact artifact that has to be deleted later.

**And measure the cost before you cut, not after.** Code comments cite documents by name and by
section; a prune breaks those citations silently. Before deleting, grep the source for citations into
what you are removing, and **keep any rule that is cited by name** even when you cut everything
around it. One prune was measured first and found a citation that a *previous* prune had already
killed.

## 18. A scripted deletion needs its own boundary, and a scripted edit needs a size check

**The incident.** A script deleting annotation blocks from a document was bounded by "to the next
heading." The next heading was three sections away, so the first cut removed the document's vision
statement and three of its pillars. The script reported success.

**How to apply.** Bound every programmatic cut by **what you expect to remove**, assert the line
count before writing, and **diff the result against what you predicted**. Never replace a section
wholesale in a document that holds a list somebody else owns: enumerate the rows first, and diff the
row set positionally afterwards. One close-out rewrote a status section without diffing it and
deleted sixteen live owner decisions in a single edit.

## 19. Verify the honest inventory in the code, not in the docs

**The incident.** A pre-release audit checked each "we have X" claim against the source and found: no
native build had ever been produced, the app identity was still template defaults, a migration path
silently wiped all saved data, and there was no crash reporting, onboarding or settings surface at
all. None of it contradicted the docs — the docs simply never said so.

**How to apply.** Before any release or planning moment, write the **"what does NOT exist yet"**
table with a code-level evidence column per row. Docs drift optimistic. Grep, open the config, run
the build, drive the artifact.

## 20. Honesty over optimism, and escalate decisions rather than status

**How to apply.** Report what happened: if tests fail, show the output; if a step was skipped, say
so; if coverage is a foundation rather than adequate, say *"no, it is a foundation."* That exact
answer on one project is what triggered the pass that mattered. An agent that reports green on work
it did not verify is worse than no agent.

What reaches the owner is a choice only they can make, a pillar tension, a one-way door, or a
blocker — **with a recommendation attached**. Not status. And when a correction is owed, correct the
**claim**, not the sentence: sweep every document for the belief, including files the diff never
touched, because a reviewer reports only what it sampled.
