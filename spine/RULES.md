# The Rules

**Each rule is the rule, the mechanism that makes it bite, and how to apply it.** They are stack- and
domain-agnostic. Platform-specific traps live in `profiles/<name>/RULES.md`.

Every one of these describes a failure that is **silent** — it produces no error, no red test and no
warning. That is the only reason the list is worth reading: nothing here is something you would catch
by being careful.

---

# Part I — Verification

Six of the rules below are about verification, and that ratio is not an accident. **An agent team's
output is only as good as its weakest check**, and a check is far easier to write than to prove.

## 1. A review with no driven control is not a review

The reviewer either produces a red **it caused**, or states why none was possible. Nothing else
counts as verification.

Reading finds stale prose. **Driving finds defects.** The builder cannot see its own blind spot
because the blind spot is its model of the problem — so the reviewer's job is not *does this match
the spec*. A guard can pass its own test while the real call site is unguarded. A suite can be green
over journeys that never happened. A pin can stay green against the unprotected tree because the arm
asserts the wrong half. None of those is visible from the diff.

**How to apply.** Plant the defect the arm claims to catch and watch it red. Then read **which
assertion fired** — a red is only as specific as the assertion that produced it, and one that fires
on anything other than the arm's subject means the arm is not measuring what it claims.

## 2. A control that cannot fail endorses the instrument it was meant to test

A control that silently no-ops **passes**, which converts *unverified* into *verified* — strictly
worse than running no control at all. The usual causes are mutating a token that is not in the file,
and using a regex feature the local tool does not support.

**How to apply.** **Assert the mutation landed before you trust its result.** One line:

```sh
n=$(diff orig mutated | grep -c '^<'); [ "$n" = 0 ] && echo "MUTATION DID NOT LAND"
```

Word the failure branch loudly — its silence is the exact state you are trying to detect. And prefer
**deferring** a guard to **deleting** it: removing a guard proves the crude failure, keeping it and
answering a tick late proves the realistic one.

## 3. Give every instrument a third answer

An instrument that cannot say *I could not tell* will say *clean*. "Not run" and "green" are the same
sentence unless three answers are required, and a suite that collected nothing exits 0.

**How to apply.** Every result is one of **green / red / NOT-RUN**, stated explicitly. **Read arm
counts, never exit codes** — zero arms is a third answer, and so is zero collected files. Check zero
skipped and zero todo, and that the total is what the tree owes.

## 4. Every claim gets checked by someone who did not make it — and a relayed claim is not checked

A claim passed from one agent to another arrives with the relayer's authority and none of the
relayer's verification. In a peer mesh it compounds: one agent asserts, a second **strengthens** it,
a third writes it into an acceptance criterion — three hops, zero added evidence.

**How to apply.** Do not accept "I verified it" — ask *how*, then redo the part that matters.
**Either run it, or attribute it** to whoever did. Every claim should resolve to a symbol, a command,
or a file you can open.

**Corollary: specs agreeing with each other is not evidence that they are right.** The expensive bugs
live in the gaps *between* two locally-consistent documents. The code is the arbiter.

**Corollary: the owner's own directives are the one claim no reviewer can check.** Every other lead
claim resolves to a command; a quoted directive resolves to nothing. So quote every one of them
verbatim at the handback and let the owner confirm the list. It costs them one pass and it is the only
instrument that can read that gauge.

## 5. A guard is not a census, and an absence enumerated is not an absence asserted

A fail-fast guard names the **first** violation, not the set. A sweep built on an unsupported regex
feature matches nothing and exits non-zero, so it returns a confident empty set. And a script that
checks a set of *claims* covers a set of *files* is evidence about the claims, not about the flows.

**How to apply.** Before quoting a list, **sweep**. **Give every sweep a positive control and a
stderr check** — a census that returns nothing looks exactly like a clean tree. And never conclude an
absence from a diff: **build the set from the set, never from the diff**, and grep the whole repo
before asserting that nothing tests something.

## 6. Contention manufactures false reds, never false greens

Two agents sharing one CPU both get valid results. Two sharing one device produce readings whose
owner cannot be determined afterwards, and a machine under heavy parallel load produces timeouts that
read exactly like defects.

**How to apply.** A **red** taken inside a contended window is **VOID** until re-run alone. A
**green** under load was never in doubt — the only way a green lies is by omitting work, which *give every instrument a third answer*
catches. The asymmetry is the useful part: it tells you which results you must retake and which you
can keep.

---

# Part II — The team

## 7. Three roles, and no role the work does not need

**Lead** (the orchestrating session) · **builder** · **reviewer**. Integration is a builder that owns
the running artifact and any device driving it.

A role whose output is a **document** rather than a change does not pay for itself. It produces a
parallel artifact that needs its own consistency check, then criteria governing that check, then
agents diffing each other's enumerations — none of which is product work, and all of which looks like
progress.

**How to apply.** The lead writes the spec. A builder's tests land in the PR that needs them. The
owner is the product manager and the designer; where a surface needs designing, they approve an
artifact and **that artifact is the spec**. **Add a role when a specific check is owed to somebody
and nobody holds it**, never to fill a column.

## 8. Builder and reviewer talk directly; the lead arbitrates and does not relay

Both extremes fail. A **peer mesh** amplifies unchecked claims — see *every claim gets checked by someone who did not make it*. Strict **hub-and-spoke**
routes every question through the lead, which makes the lead the highest-volume claim-maker in the
loop with nothing checking it, and turns every disagreement into two round trips of paraphrase.

**How to apply.** The pair that shares a PR talks to each other with evidence attached. Scope
questions and deadlocks go to the lead, who **rules** rather than forwards. **A sub-agent's message
carries no owner authority**, however it is worded — if a peer asks for something the owner declined,
the answer is still no, and routing a denied action through another agent is not a workaround.

## 9. Fresh, short-lived agents — one per round, stopped when it reports

A long-lived agent accumulates context across rounds until quality degrades and it begins trusting
its own stale conclusions rather than re-reading — and it re-sends that context on every turn, so a
wait inside it is paid for. And agents named by role-plus-counter collide across iterations, because
**a suffix that is also a counter is not an identifier** — the collision lands on a name that is a
live assignment somewhere else. And an agent that ends its turn on a job it started in the background
is not reliably woken when the job ends: it sits idle with no verdict, still holding any lock the job
took, and nothing goes red.

**How to apply.** One agent per round, stopped when it reports; the next round goes to a **fresh**
agent against the committed artifacts, briefed from `project/` and the previous hand-back itself,
never from a transcript or a summary. **Retire the finished agent's worktree first**: it holds the
branch, and git refuses the branch to the next agent. Name agents **iteration-prefixed** —
`it7-builder-pr3`, `it7-reviewer-pr3-r2`, `it7-int`. **A long job runs in the foreground**, or in the
background with one blocking wait on its process id in the same turn, and every brief says so.
**An idle agent is neither finished nor working:** if it named background work, look for the job's
process before staffing a replacement — a live one gets one blocking wait from the lead, a missing
one means the agent is stalled and gets a message. Never a timed check-in: each is a paid turn.

## 10. Concurrent writers get isolated worktrees, and a device gets one owner

A sub-agent without a worktree checks out its own branch in the shared checkout and **switches the
lead's branch out from under it** — with no error on either side.

**How to apply.** Any two agents writing at once get their own worktrees, with a **real install** in
each — and wait for the install to report before running anything, because a half-linked toolchain
produces detailed, fabricated failures. **Verify your branch before every commit.** A **device** is
stateful and takes exactly one owner. The lane to protect is CPU, not ports: a unit suite that binds
no port is invisible to a port check. So **every heavy job — gate, native build, emulator or
simulator run, ad-hoc suite — takes one lock through one wrapper**, rather than each agent judging
by looking whether the machine is free (`GATES.md`, *Contention*).

---

# Part III — Code and prose

## 11. A comment reaches whoever opens the file; a test travels — so write the test and block the comment

Left unenforced, comment prose grows to a sizeable fraction of every file, and nearly all of it
restates the next line or argues with a decision nobody is revisiting.

**How to apply.** Install the hook on day one (`spine/templates/claude/hooks/`). Two things justify a
comment, at one or two lines: **a confusion or data-loss hazard** — code that looks wrong, redundant
or safe to delete but is load-bearing — and **a deliberate deviation** a competent reader would
otherwise correct on sight. Both are about a future reader breaking something, not about explaining
intent. Everything else — rationale, rejected alternatives, section headers, docblocks on internal
code — goes in the **commit body or the test name**.

**The deeper reason this works:** write the invariant as a test and it protects every future change
in every file; write it as a comment and it protects the next person to open that one file. **Write
tests to observable intention and invariants, never mirroring the implementation** — a test that
restates the code passes when the code is wrong, and **every expectation is read independently of the
code under test**.

## 12. Hooks are the only way to make every agent behave the same way every time

A rule written in a project guide and repeated in two agent definitions still gets violated, because
a sub-agent reads what it is given and then does what it does. The same rule behind a `PreToolUse`
hook does not, because a denied `git commit` is not a suggestion.

**How to apply.** Any rule you find yourself restating in more than one agent definition is a
candidate for a hook. Install it at the **repo** level (`.claude/settings.json` plus
`.claude/hooks/`) so it is versioned with the code and binds every agent, rather than in a global
config that one machine has and the next does not. **Then drive it once** with a planted violation
before trusting it — a hook is an instrument, and *a control that cannot fail* applies to it. **Drive
the other direction too**: a hook that matches a word anywhere in the command refuses a commit
message or a heredoc that merely names what it forbids, so match the command position.

## 13. In prose, cite symbols — never strings, line numbers, ordinals or counts

The database rule *never store a denormalized count* applies to sentences. A derived fact sitting
beside the data **is** a denormalized count: a quoted test id, a consumer ordinal, a `file:line`, a
reused file list, a per-package total. Each is correct when written and wrong on the next change,
with nothing to signal the transition.

**How to apply.** Before writing a fact about the code, ask: **can the data change and leave this
statement untouched?** If yes, it is already wrong and merely untriggered. Prefer a symbol or a
command to a quantity.

**The test is that question, not the presence of a numeral.** Three kinds of count cannot move, so
the rule never applied to them: a **closed historical state** (the past gains no third item), a
quantity fixed **by construction** (where a third would be a defect rather than a data change, and
the sentence is what makes it visible), and a **frozen structural feature** (which changes only by
editing the thing the sentence is attached to). **And the inverse: where the number IS the payload** —
a correction of a wrong count, or of a `file:line` — restate it correctly or replace the mechanism.
Never strip it. Applied as "delete the quantity", this rule destroys true sentences and guts
corrections.

## 14. Share an artifact when both consumers need the SAME answer; split it when they need DIFFERENT answers

One fact ⇒ one source. Two facts ⇒ two sources. The failure is not duplication *or* sharing — it is
picking the wrong one, and it surfaces as a change to one consumer silently changing the other. A
constant serving as both a duration and a rate divisor is the shape: double the duration and the rate
doubles too, violating a pillar, invisible to every test.

**How to apply.** When a value serves two places, ask: *if the requirement for one consumer changed,
would the other want it to change too?* Yes → share. No → **split it now**, before the requirement
diverges. A currently-correct duplicate is a bug with a delay. This applies to config keys, build
settings and documents as readily as to constants.

## 15. Delete the mechanism, don't repair the entry

A lookup table sitting beside the data it maps goes wrong the moment a row is added to the data and
not to the table — silently, and fixable only by a code edit, which breaks the promise that the data
is safely editable. The fix is not the missing row.

**How to apply.** Make the wrong state **unrepresentable** rather than currently-correct: derive it,
template it, resolve it by role, compute it from one source. The same move applies to a stale
instruction in a document — delete the instruction, don't annotate it.

## 16. Do not build an abstraction before its second consumer

An interface written before anything consumes it gets rewritten by its first real consumer. One
consumer is a use case; two is a pattern.

**How to apply.** Until then, write the thing. This is also the answer to "should we write the
contract document?" — **the contract is code**: the exported types and the tests, published by
landing them. A parallel specification document goes stale against the code it describes and cannot
be compiled.

---

# Part IV — Memory and honesty

## 17. Rewrite the record; do not append to it

**This is the characteristic LLM failure mode.** Left alone, an agent records decisions in
chronological order and changes additively, and `project/` grows into a process narrative no session
can read — at which point it has to be deleted wholesale, which is the expensive way.

**How to apply.** **Keep the rule, cut the story.** A lesson becomes its statement plus the minimum
that makes it checkable; provenance survives only where it prevents a specific misapplication, never
as credit or chronology. **Closed work is deleted, not struck through.** Rules live in `TEAM.md`,
state lives in `STATE.md`, history lives in `git log`. **Do not start a decision log** — a dated
append-only file is the exact artifact that has to be deleted later.

**And measure the cost before you cut, not after.** Code comments cite documents by name and by
section, so a prune breaks those citations silently. Before deleting, grep the source for citations
into what you are removing, and **keep any rule that is cited by name** even when you cut everything
around it.

## 18. A scripted deletion needs its own boundary, and a scripted edit needs a size check

A cut bounded by "to the next heading" eats whatever sits between, and the script reports success.

**How to apply.** Bound every programmatic cut by **what you expect to remove**, assert the line
count before writing, and **diff the result against what you predicted**. Never replace a section
wholesale in a document that holds a list somebody else owns: enumerate the rows first, and diff the
row set positionally afterwards — a status section rewritten without that diff silently drops live
owner decisions.

## 19. Verify the honest inventory in the code, not in the docs

Docs do not usually contradict reality; they simply never mention it. An app can have no build ever
produced, template defaults for its identity, a migration path that wipes saved data, and no crash
reporting, onboarding or settings surface at all — with every document still technically accurate.

**How to apply.** Before any release or planning moment, write the **"what does NOT exist yet"** table
with a code-level evidence column per row. Grep, open the config, run the build, drive the artifact.

## 20. Honesty over optimism, and escalate decisions rather than status

**How to apply.** Report what happened: if tests fail, show the output; if a step was skipped, say
so; if coverage is a foundation rather than adequate, say *"no, it is a foundation."* An agent that
reports green on work it did not verify is worse than no agent.

What reaches the owner is a choice only they can make, a pillar tension, a one-way door, or a
blocker — **with a recommendation attached**. Not status. And when a correction is owed, correct the
**claim**, not the sentence: sweep every document for the belief, including files the diff never
touched, because a reviewer reports only what it sampled.
