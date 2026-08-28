# The Rules

Every rule here was paid for. Each one is: the rule, the incident that produced it, and how to
apply it. They are stack- and domain-agnostic — the incidents come from one project, the failure
modes come from all of them.

Keep this file in the primer. Copy the rules that apply into the project's own `TEAM.md` or
`CLAUDE.md` so they're enforced where the work happens.

---

## 1. Share an artifact when both consumers need the SAME answer; split it when they need DIFFERENT answers

One fact ⇒ one source. Two facts ⇒ two sources. The failure isn't duplication *or* sharing — it's
picking the wrong one.

**The incident.** A single constant meant "how long a cycle lasts" and *also* served as the divisor
for an offline-accrual rate. A feature that doubled cycle speed therefore doubled offline income per
wall-clock hour — a direct violation of a core pillar, invisible to every test, caught only because
someone re-derived it from source. Fix: split the constant, and pin the divisor to the unmodified
value.

**How to apply.** When you find a value used in two places, ask: *if the requirement for one
consumer changed, would the other consumer want it to change too?* Yes → share it. No → split it
now, before the requirement diverges. The same test applies to spec documents, config keys, and
build settings — a `tsconfig` serving both build and typecheck was split for exactly this reason.

---

## 2. Delete the mechanism, don't repair the entry

A "currently correct" duplicate is a bug with a delay, not a bug avoided.

**The incident.** An id→asset lookup table sat next to the ids it mapped. Adding a new entry to the
data without touching the table rendered the wrong asset — silently, and only fixable by a code
edit, which broke the promise that the data was safely editable. The fix wasn't "add the missing
row." It was to resolve by *role* and delete both tables.

**How to apply.** The cheap test: *can I change the underlying data and leave this statement about
it untouched?* If yes, it's already wrong — it just hasn't been triggered. Make the wrong state
**unrepresentable** rather than currently-correct: derive it, template it, resolve it by role, or
compute it from one source.

---

## 3. A comment reaches whoever opens the file; a test travels

**The incident.** This became the governing rule of a whole test-coverage iteration. Knowledge
written in a comment protects exactly one reader — the next person to open that file. The same
knowledge written as a test protects every future change, in every file, forever.

**How to apply.** When you learn something load-bearing — an ordering constraint, an invariant, a
subtle reason a thing is the way it is — the first instinct should be *what test encodes this?*
Write tests to **observable intention and invariants**, never mirroring the implementation. A test
that restates the code passes when the code is wrong.

---

## 4. Every claim gets checked by someone who didn't make it

The roster's value is **adversarial re-derivation**, not throughput.

**The incident.** One iteration surfaced five silent bugs that no automated gate would have found.
QA disproved the reviewer's request. An engineer invalidated their own proof. Another caught
themselves hand-rolling a duplicate of an existing hook. The lead propagated a self-contradicting
spec section into three briefs, and QA caught it. Every catch came from re-deriving from the code —
none from reading a document, and none from the author.

**How to apply.** Don't accept "I verified it" — ask *how*, and have someone else redo the check
that matters. This is the single strongest argument for a multi-agent team: not more hands, but an
adversary for every claim.

**Corollary: specs agreeing with each other is not evidence they're right.** Every one of those
bugs lived in a *gap between* two locally-consistent documents. The code is the arbiter.

---

## 5. Run the full test suite — every package — before pushing

**The incident.** Twice. A repo-wide gate lived in one package but scanned the source of another.
Agents ran the tests in the package they were editing, saw green, pushed, and CI went red.

**How to apply.** The pre-push command is the **root/monorepo-wide** one, the same command CI runs
— not the workspace-local one. If your local command and CI's command differ, that gap will bite
you eventually; close it.

---

## 6. Never claim "nothing tests X" from a PR diff

**The incident.** A reviewer concluded a behavior was untested because the PR touched no test file
for it. The guard existed — in a file the PR hadn't touched.

**How to apply.** Before asserting absence, grep the whole repo. "I didn't see it in the diff" is
not "it doesn't exist." Absence claims require a repo-wide search, stated as such.

---

## 7. Fresh, short-lived agents — one per PR, stopped the moment it lands

**The incident.** A single long-lived engineer agent accumulated ~900k tokens across eight PRs of
one iteration. Quality degrades, cost balloons, and the agent starts trusting its own stale
conclusions rather than re-reading. A separate incident: reusing role names across iterations
(`be4`, `be4`) caused agent-identity collisions.

**How to apply.**
- One agent per PR (or per tight cluster of related PRs). Stop it when the PR lands.
- **Name agents with an iteration suffix** — `pm16`, `be16`, `fe16`, `qa16`, `reviewer16`. Unique
  per iteration, always.
- If an agent needs to know what a previous agent decided, that's what `project/` is for. Brief
  from the docs, not from a transcript.

---

## 8. Concurrent agents need isolated worktrees

**The incident.** Two agents building on the shared main checkout nearly collided. Git worktrees
became the default for concurrent work afterward.

**How to apply.** Any time two agents write to the repo at the same time, give each its own
worktree. Read-only agents can share. If an agent produces throwaway output — screenshots, exports,
scratch scripts — it goes to a scratch/temp directory and is deleted when the check is done. Never
the repo root.

---

## 9. A gate that isn't proven to fail is not a gate

**The incident.** Per-file coverage thresholds were added to a test config, but CI ran the test
command *without* the coverage flag — so the thresholds enforced nothing. "A defined-but-unenforced
threshold is a comment wearing a config's clothes." Separately: a regression test is only a
regression test if it's been shown to fail against the un-fixed code.

**How to apply.**
- Every new gate gets **deliberately broken once** to prove it goes red. Then restored.
- Every regression pin is proven by **fix-revert**: undo the fix, watch the test fail, redo the fix.
- Check that the gate is wired into **the exact command CI runs**, not just the config file.

---

## 10. When a result is noisy, suspect the instrument before the inputs

**The incident.** A core invariant failed on ~20% of random seeds and was assumed to be a tuning
problem. It was a **test confound**: the comparison's two arms differed in ways the test never
declared (one arm was secretly doing extra work and using different financing). Making the arms
symmetric made the invariant hold 30/30 for the first time — the constants were fine.

**How to apply.** Before tuning the system to satisfy a flaky measurement, audit the measurement:
are the arms actually comparable? Is a fixture hard-coding something the system is supposed to
compute? Is the metric measuring the right moment? This generalizes to benchmarks, A/B harnesses,
load tests, and evaluation suites.

---

## 11. Verify the honest inventory in the code, not in the docs

**The incident.** A pre-release audit checked each "we have X" claim against the actual source, and
found: no native build had ever been produced, the app identity was still template defaults, a
migration path silently wiped all saved data, and there was no crash reporting, onboarding, or
settings surface at all. None of it contradicted the docs — the docs simply never said so.

**How to apply.** Before any release or major planning moment, write the **"what does NOT exist
yet"** table, with a code-level evidence column for each row. Docs drift optimistic. Grep, open the
config, run the build.

---

## 12. Don't let one layer have all the tests

**The incident.** Core module: 762 tests. Client: zero — and its test script was
`echo "no tests yet" && exit 0`, so the aggregate runner reported green having tested nothing. All
three bugs from the following iteration lived in the untested layer.

**How to apply.** Every layer that exists gets a real test command at It.0. A no-op that exits 0 is
worse than no script at all, because it manufactures a false green. If you must stub it, make it
**fail loudly** until it's real.

---

## 13. Escalate decisions, not status

The lead reports *outcomes* to the owner and escalates *decisions*. Sub-agents resolve names,
contracts, and calibration among themselves. What reaches the owner: a choice only they can make, a
pillar tension, a one-way door, or a blocker. With a recommendation attached.

---

## 14. Honesty over optimism, always

Report what actually happened. If tests fail, show the output. If a step was skipped, say so. If
coverage is a foundation rather than adequate, say *"no, it's a foundation"* — that exact honest
answer on the source project is what triggered the follow-up pass that mattered. An agent that
reports green on work it didn't verify is worse than no agent.
