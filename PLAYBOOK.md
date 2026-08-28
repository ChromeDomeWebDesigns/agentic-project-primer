# The Playbook

> How we build software: a lead-plus-role-agent team, working spec-driven in numbered iterations,
> with durable memory in `project/` and the owner in the loop.
>
> **Domain-agnostic.** This has been run to completion on a simulation-heavy app, but nothing here
> assumes a product type. Web app, API service, CLI, mobile app, data pipeline, library, internal
> tool — the loop is the same. Where a step needs adapting to the shape of your product, §10 says
> how.

---

## 0. The one-page version

```
SESSION 0 — KICKOFF
  idea brief  →  plan mode + interrogation  →  MANDATE / ROADMAP / TEAM / DECISIONS  →  It.0 foundation

EVERY ITERATION
  1. SPEC      PM writes the PRD          ─┐
               Designer writes the UX spec ├─ three docs, declared owners, no code yet
               Lead/BE writes the contract ─┘         ↓ PR 0 (docs only)
  2. BUILD     BE ∥ FE ∥ QA in parallel, peer-to-peer, thin vertical PRs
  3. VERIFY    Integration drives the real build; QA proves the invariants
  4. REVIEW    Reviewer re-derives from code, not from the specs
  5. MERGE     green CI + APPROVE → auto-merge → report
  6. HANDBACK  hand the iteration to the owner. They review, use it, and optionally
               write human-followups/iteration-N/. THE LOOP DOES NOT ADVANCE WITHOUT THIS.
  7. CLOSE     triage the follow-ups, update STATE.md, append DECISIONS.md, flip ROADMAP

EVERY SESSION
  read project/STATE.md first  →  do the work  →  write project/STATE.md last
```

---

## 1. The operating model

### The lead
The primary session is the **team lead**. The lead orchestrates, integrates, talks to the owner,
and owns `STATE.md`, `DECISIONS.md`, and `TEAM.md`. **The lead does not build the iteration
solo** — that was corrected by owner directive on the source project the first time it was tried,
and the reason is in §1 of `RULES.md`: a single author has no one to re-derive their claims.

The lead *may* do small mechanical work directly (a one-line fix, a doc edit, a rebase). The test
is whether anyone would need to check it.

### The roster
Seven roles. Full charters, tool constraints, and briefing templates are in **[ROLES.md](ROLES.md)**.

| Role | Owns |
|---|---|
| Product Manager | The PRD: goals, non-goals, guardrails, acceptance criteria, PR sequence |
| Product Designer | The UX/visual spec: surfaces, states, copy, reuse-vs-new, test hooks |
| Backend / Core Engineer | The domain logic, data model, and the interface contract |
| Frontend / Client Engineer | The user-facing surface, wired to the contract |
| Integration Engineer | End-to-end verification against the real running build |
| QA Engineer | The test suite: units, invariants, regression pins |
| Code Reviewer | The gate. Reviews every PR, holds merge rights |

Not every iteration needs all seven. A backend-only iteration skips the designer; a docs iteration
is PM + reviewer. Spawn the roles the work actually needs.

### Durable memory: `project/`
The single most transferable thing in this method. Six files plus a specs folder:

| File | Role | Discipline |
|---|---|---|
| `MANDATE.md` | Vision, pillars, guardrails, non-goals. The north star. | Rarely changes. Changes are owner decisions. |
| `STATE.md` | Where we are *right now*. | **Read first each session; write last.** |
| `ROADMAP.md` | The numbered iteration table with status. | Renumbering leaves a dated note (§7). |
| `DECISIONS.md` | Dated, append-only, newest-first log. | Every entry: what, **why**, **how to apply**. |
| `TEAM.md` | Roster + per-iteration workflow + standing policies. | Owner directives land here. |
| `DESIGN_NOTES.md` | Forward-looking intent not in scope yet. | Prevents good ideas dying between sessions. |
| `specs/` | Three docs per iteration (§4). | One PRD, one design spec, one contract. |

**Why this works:** context windows end, sessions end, weeks pass. A repo tells you what the code
*is*; `project/` tells you what it's *for*, what was already decided, and what was deliberately not
built. On the source project, `DECISIONS.md` reached 2,100 lines and was still worth every line —
it was the file that stopped the team re-litigating settled calls.

**Why not just CLAUDE.md:** `CLAUDE.md` is the repo guide — architecture, commands, conventions.
It's stable. `project/` is the working log — it churns every session. Mixing them means the stable
guidance gets buried under status updates. Keep `CLAUDE.md` short and let it *point at* `project/`.

### The owner
You. The owner sets scope, breaks ties the team can't, and — critically — **uses the thing** and
reports back. Owner directives are logged in `DECISIONS.md` with their reasoning, and become
standing policy in `TEAM.md` or `MANDATE.md` when they're general.

**Where an owner's own written change-list and a PRD disagree, the owner's list wins.** State this
in the PRD so it isn't re-argued.

---

## 2. Session 0 — Kickoff

### 2.1 You write an idea brief
One document, `IDEA.md` (template in `templates/IDEA.md`). Not a spec — a *brief*. What it is, who
it's for, what it must do, what it must never do, what you don't know yet, and where you want to be
pushed back on. On the source project this was ~1,300 words and it seeded every iteration that
followed. Length is not the point; **specificity about constraints and non-goals** is.

Explicitly grant the team permission to challenge you. The best calls on the source project came
from a sub-agent telling the owner an idea wouldn't work.

### 2.2 The agent goes to plan mode and interrogates
Not "reads and agrees" — *interrogates*. The kickoff prompt in `START_HERE.md` demands questions
before a plan. Expect to answer 5–15 of them. Anything ambiguous that would change the architecture
gets asked now, not discovered in It.7.

Output of plan mode is an approved plan, and the plan becomes the roadmap.

### 2.3 The agent writes `project/`
Before any product code:

- **`MANDATE.md`** — vision in one line; 5–8 **pillars** (the things that must stay true); the
  target user; the **guardrails** (architectural non-negotiables); the **non-goals** (explicit, and
  the most useful section in the file).
- **`ROADMAP.md`** — iterations `0..N`, each with a name, a one-line goal, and a status. Iteration
  0 is always *Foundation*.
- **`TEAM.md`** — copy the template, then adapt the roster to the product.
- **`DECISIONS.md`** — seed it with the architectural bets made during planning. Each entry carries
  the **why**, because in four months the why is the only part you'll need.
- **`DESIGN_NOTES.md`** — the "we know we'll want this later" list.
- **`STATE.md`** — "It.0 starting."

### 2.4 Iteration 0 is always Foundation
Repo scaffolding, language/framework choice, module boundaries, lint/format, **CI wired and green
on day one**, the test harness for *every* layer that will exist, and the `project/` docs
committed. No features.

**Do not defer a layer's test harness.** The source project shipped 762 tests in its core module
and *zero* in its client, discovered the gap 14 iterations later, and had to spend a whole
iteration retrofitting. Its client test script was literally `echo "no tests yet" && exit 0` — a
green light that tested nothing. If a layer exists at It.0, it has a real test command at It.0.

### 2.5 The first pillar-defining bet
Most projects have one architectural decision that everything else leans on. Name it out loud in
`MANDATE.md` and `DECISIONS.md` at It.0. (Source project: *all state changes flow through one pure
reducer with a seeded PRNG, so a run is reproducible from `(seed, actionLog)`* — which is what made
server-side revalidation possible 17 iterations later without a rewrite.) Yours might be
"everything is an event on the log," "the API contract is generated from one schema," or "no
business logic in the UI layer." Whatever it is, write it down as a **bet**, with what it buys and
what it costs.

---

## 3. The iteration loop

An iteration is a **numbered, spec-driven slice with a one-line goal**, sized so it can be
described in a sentence and shipped in a handful of PRs. If you can't state its goal in one line,
it's two iterations.

### Step 1 — Spec (PR 0, docs only)
The PM drafts the PRD. The designer drafts the UX spec. The engineer who owns the core writes the
interface contract. **These three land as a single docs-only PR before any implementation.** Its
review gate is simply: *do the three documents agree with each other?*

Why a docs PR: it makes the spec a reviewable artifact with a diff and a merge, rather than a
conversation that evaporates. It also gives the parallel builders a stable thing to build against.

### Step 2 — Build, in parallel
The default is **BE, FE, and QA all start at once**:

- **BE** publishes the interface contract early — exact names and shapes, even if some are still
  marked *proposed*.
- **FE** builds against the design spec and the proposed contract, reconciling names with BE
  directly as the contract firms up.
- **QA** drafts acceptance and invariant tests against the PRD, filling in exact symbols as BE
  confirms them.

Only true dependencies wait — Integration needs a wired build, so it goes last.

**Agents talk to each other directly.** Contract mismatches, final names, calibration questions —
peer-to-peer. Escalate to the lead only for a decision the owner must make, or a blocker (a pillar
violation, a contradiction in the spec).

The PRD names the **PR sequence** — typically PR 0 docs, then thin vertical slices, each
independently reviewable and mergeable. Sequence them so the contract-defining PR lands first and
settles before the surfaces build against it.

### Step 3 — Verify
- **QA** proves the invariants. Not "does the code do what it does" — *does the observable
  intention hold*. See `RULES.md` §3.
- **Integration** drives the actually-running build end to end (browser automation, HTTP calls,
  CLI invocations, whatever "real" means for the product) and confirms the layers are genuinely
  wired, not merely compiling. Integration is the **sole** owner of the automation session — two
  agents driving a browser at once collide.

### Step 4 — Review
The reviewer's verdict is one of three, stated explicitly:

- **APPROVE** — merge.
- **APPROVE-WITH-NITS** — merge; nits become tracked follow-ups in `STATE.md`.
- **REQUEST-CHANGES** — blocks.

The reviewer's job is **adversarial re-derivation from the code**. Not "does this match the spec" —
the specs can all be locally consistent and collectively wrong. Re-run the pin. Grep the built
output. Force the gate to fail and confirm it does. See `RULES.md` §4 and §9.

### Step 5 — Merge
**Standing policy:** once the reviewer approves *and* CI is green, the lead merges and then
reports. No separate go-ahead. `REQUEST-CHANGES` or red CI still blocks. This one policy removed
most of the round-trip latency on the source project.

### Step 6 — Handback (the owner review gate)

**Every iteration ends by handing it back to the owner.** This is a standard step, not a courtesy
and not something reserved for big iterations. The team does not open the next iteration until it
has happened.

The lead posts a **review packet**: what shipped in plain language, how to run/see it, the
acceptance criteria and their results, what was deliberately left out, and the specific things
worth a second opinion. Not a status dump — a thing the owner can *use*.

The owner then does the one kind of verification no agent can do: **uses the product and judges
whether it's right.** Tests prove the code does what the spec said. Only the owner can catch that
the spec was wrong, that the feel is off, or that the thing drifted from what they pictured.

The owner optionally writes a change-list at:

```
human-followups/iteration-<N>/<topic>.md
```

This is a first-class artifact. It is the owner's own words, not a filtered summary, and it is
committed to the repo so a future session can read what was actually asked for.

**Where the owner's follow-up list and a spec disagree, the owner's list wins.** Say so in the
next PRD rather than re-arguing it.

If the owner has nothing to add, they say so and the loop advances. An empty handback is a
complete handback — a skipped one is not.

### Step 7 — Close out
The lead:
1. **Triages the owner's follow-ups** (§3.1 below) — every item classified and placed before
   anything else is written.
2. Updates `STATE.md` — what shipped, the numbers (test counts, versions, PR numbers), what's next,
   and what's **carried forward**.
3. Appends to `DECISIONS.md` — every non-obvious call, with **why** and **how to apply**.
4. Flips the `ROADMAP.md` status and records any renumbering with a dated note.
5. Writes the next iteration's opening notes into `STATE.md` — literally *"Start here for It.N"*
   with the files to read and the landmines to avoid.

Close-out is not paperwork. It is the entire reason the next session doesn't cost you an hour of
re-explaining.

### Step 7.1 — Triaging the follow-ups

Every item in `human-followups/iteration-<N>/` gets classified, out loud, and none are left
unaddressed. Silence on an item is how a real request becomes a forgotten one.

| Class | What it means | Where it goes |
|---|---|---|
| **Bug in what just shipped** | It doesn't do what the accepted spec said | Fixed **now**, before the iteration closes. It isn't done |
| **Small / in-scope polish** | Real, cheap, fits the next iteration's shape | Next iteration's PRD scope |
| **Exceeds the current guardrail** | Needs work the current iteration's guardrail forbids (a data-model change inside a presentation-only pass) | **Carve it into its own iteration** — never blow the guardrail (§7) |
| **Not now** | Real, but sequenced later | `STATE.md` carry-forward, **with the reason and enough detail to act on cold** |
| **Won't do** | Conflicts with a pillar or a non-goal | Say so plainly to the owner with the reason, and log it in `DECISIONS.md` |

Report the triage back to the owner as part of close-out. They get to disagree with your
classification — and their reclassification wins.

---

## 4. The three-document spec

Every iteration produces three documents in `project/specs/`. They exist because **one document
with three owners becomes a document with no owner.**

Blank templates live in `project/specs/templates/` and stay there; each iteration copies them to
numbered siblings (`iteration-7-prd.md`) so the specs directory holds real specs, not scaffolding.

| Doc | Owner | Answers | Template |
|---|---|---|---|
| `iteration-N-prd.md` | PM | *What are we building and how do we know it's done?* | `templates/project/specs/iteration-N-prd.md` |
| `iteration-N-design.md` | Designer | *What does the user see, in every state?* | `templates/project/specs/iteration-N-design.md` |
| `iteration-N-contract.md` | Core engineer | *What are the exact names, shapes, and invariants?* | `templates/project/specs/iteration-N-contract.md` |

Every one of them opens with the same header block:

```markdown
> **Owns:** ...            (what this doc is authoritative for)
> **Does not own:** ...    (and who owns it instead)
> **Consumers:** ...       (which agents build against this)
> **Anchors:** ...         (the mandate pillars and prior decisions this must honor)
```

That header is why the three docs stay coherent: a question always has exactly one home.

**Non-negotiable sections:**
- The PRD's **acceptance criteria** are numbered and are literally the reviewer's gate. Write them
  so each one is checkable by someone who didn't build the thing.
- The PRD's **guardrails** list the invariants the reviewer verifies on every PR in the iteration.
- The design spec's **reuse / new** section per surface — this is what stops a component library
  from fragmenting.
- The contract's **invariants to encode as tests** — the handoff from BE to QA.

**Both consumers need the same answer → share the artifact. They need different answers → split
it.** That's `RULES.md` §1, and it applies to these documents as much as to code.

---

## 5. PR discipline

- **Feature branch → PR → review → merge.** Always. No direct pushes to the main branch.
- **CI gates the main branch**: typecheck, tests, lint, and *a build of the real deployable
  artifact*. A compiling codebase that can't produce a shippable build is red.
- **One PR = one reviewable idea.** The PRD's PR sequence plans this up front.
- **Run the full test suite — every workspace/package — before pushing.** Bit the source project
  twice: a gate lived in a different package than the one being changed, so the local run was green
  and CI was red (`RULES.md` §5).
- **Commit and push only when work completes**, and only when the owner has asked for it.
- Use the correct git remote alias from the start; verify with `git remote -v` after the first push.

---

## 6. Cross-session continuity

**`STATE.md` is read first and written last.** Every session. It's the handoff note to your future
self and to a fresh agent.

A good `STATE.md` entry has: what just shipped (with PR numbers and hard numbers), what's in
flight, what's next, **carry-forward items** (things deliberately deferred, so they don't become
things silently forgotten), and a *"start here"* block for the next iteration.

**Periodically write a `CATCHUP.md`** (template provided) — a full honest status overview: what
exists, what the keystone decisions were, tracked follow-ups, and — the section that matters most —
**what does *not* exist yet, verified in the code rather than in the docs.** The source project's
version of that table was the single most useful artifact for planning its first real release,
because docs drift optimistic and code doesn't.

**Prune.** When `STATE.md` grows layers of stale iteration history, cut it. The decisions are in
`DECISIONS.md`; `STATE.md` is for *now*.

---

## 7. Handling scope change

Scope will change. The method has three named moves for it:

**Insert an iteration.** A finding justifies new work (a whole test layer missing; an economy that
doesn't work; a security gap). Insert it at the right position, shift the rest, and record it.

**Carve out an iteration.** A change-list turns out to violate the current iteration's guardrail —
e.g. a "presentation-only, no core changes" iteration receives a request that needs data-model
work. Don't blow the guardrail. **Carve the item into its own iteration**, finish the current one
clean, and build the carved-out one properly.

**Renumber with a dated note.** When iterations shift, append a dated note to `ROADMAP.md`
explaining what moved and why. Never silently renumber — a stale reference to "It.12" in a comment
or a spec becomes unresolvable otherwise.

> **Prefer build-once over build-then-rework.** When two related things are coming, design both
> surfaces *first*, then build the shared surface once with the second one already in its layout
> budget. Reopening a finished surface to thread something through it is the expensive path.

---

## 8. When to escalate to the owner

**Escalate:** a decision that changes scope or cost; a tension between two mandate pillars; a
one-way door; anything about *feel*, taste, or product direction; a discovery that invalidates a
plan the owner approved.

**Don't escalate:** naming, contract details between two agents, test strategy, refactor
boundaries, which of two equivalent implementations to use. Decide, log it in `DECISIONS.md`, move
on.

When you do escalate, bring: the decision, 2–3 options with real trade-offs, a **recommendation**,
and what's reversible vs. one-way. Not a survey.

---

## 9. Definition of done

An iteration is done when **all** of these hold:

- [ ] Every numbered acceptance criterion in the PRD is verified, by someone who didn't build it.
- [ ] Every guardrail in the PRD is checked and holds.
- [ ] CI is green on a **clean checkout** — install, typecheck, test, lint, build artifact.
- [ ] Integration has driven the real build end to end.
- [ ] New behavior has tests that would **fail if the behavior were reverted** (prove it, don't
      assume it — `RULES.md` §9).
- [ ] `STATE.md` updated, `DECISIONS.md` appended, `ROADMAP.md` flipped.
- [ ] Carry-forward items are written down, not remembered.
- [ ] **The iteration was handed back to the owner, and they have used it** (§3, Step 6).
- [ ] Every item in `human-followups/iteration-<N>/` is triaged, placed, and reported back.

---

## 10. Adapting this to your product

The loop doesn't change. These pieces map to whatever you're building:

| Piece | Web app | API / service | CLI / library | Data pipeline |
|---|---|---|---|---|
| **The contract doc** | Component props + API client types | OpenAPI / proto / route schema | Public exports + flags | Table schemas + job I/O contracts |
| **Integration verification** | Browser automation on a real build | Real HTTP calls against a running instance | Spawn the built binary, assert stdout/exit codes | Run the DAG on fixture data, assert outputs |
| **The "build artifact" CI gate** | Production bundle builds | Container image builds and boots | Package builds and installs cleanly | Job compiles and dry-runs |
| **Designer role** | Full role | Usually skipped (DX/API ergonomics instead) | CLI ergonomics, help text, error copy | Dashboards/report layouts, or skipped |
| **The determinism bet** | Predictable state management | Idempotency + replayable event log | Pure core, I/O at the edges | Reproducible runs from (input, version) |

**Choosing pillars for a non-game product.** Pillars are the 5–8 statements that must stay true and
against which every PR is checked. Good ones are falsifiable and specific: *"the core module has no
I/O"*, *"every write is idempotent"*, *"no PII leaves the boundary"*, *"the CLI is usable without
network access"*, *"p95 stays under 200ms"*. Bad ones are aspirations: *"high quality"*, *"good
UX"*.

**Sizing iterations.** One line goal, a handful of PRs, ships something demonstrable. If it needs a
paragraph, split it. If it takes one PR, fold it into a neighbor.

**What scales down.** A small project can run PM + engineer + reviewer, with the lead covering
design and integration. Keep `project/`, keep the three-document spec (even if it's three sections
in one file), keep the PR gate, keep the close-out. Those four are the method. Everything else is
staffing.
