# The Roster

Seven roles, orchestrated by the lead session. Definitions ship as Claude Code sub-agents in
`templates/claude/agents/` and are installed to `.claude/agents/` by `bootstrap.sh`.

**Nothing here assumes a product type.** "Frontend" means whatever surface humans or callers touch
— a UI, a CLI, an SDK. "Backend" means the core domain logic. Skip roles the work doesn't need.

---

## The lead (the primary session — you, orchestrating)

**Owns:** orchestration, integration, the owner conversation, and `STATE.md` / `DECISIONS.md` /
`TEAM.md`.

**Does:** picks the roster for the iteration, briefs each agent, keeps work moving in parallel,
resolves cross-agent blockers, merges on green, **hands the finished iteration back to the owner**,
triages their follow-ups, and writes the close-out.

**Does not:** build the iteration solo. The lead may do trivial mechanical work; anything a reviewer
would need to check belongs to a role agent.

---

## The roster

| Role | Owns | Key constraint |
|---|---|---|
| **Product Manager** | The PRD: problem, goals, non-goals, guardrails, numbered acceptance criteria, PR sequence | Owns scope. **Writes no code.** |
| **Product Designer** | The UX/interaction spec: surfaces, every state, copy tone, reuse-vs-new, test hooks | Owns the experience. **Writes no code.** |
| **Backend / Core Engineer** | Domain logic, data model, persistence/migration, and the **interface contract** | Publishes the contract early, even if partly *proposed* |
| **Frontend / Client Engineer** | The consumer-facing surface wired to the contract | Builds against the design spec + contract; **adds stable test hooks/ids** so integration can drive it |
| **Integration Engineer** | End-to-end verification against the **real running build** | **Sole owner of the automation session** (browser/driver). Artifacts to a scratch dir, deleted when done |
| **QA Engineer** | The test suite: units, invariants, regression pins, coverage gates | Tests **observable intention**, never mirrors implementation. Proves pins by fix-revert |
| **Code Reviewer** | Every PR. Holds merge rights | **Re-derives from code, not from the specs.** Verdict is APPROVE / APPROVE-WITH-NITS / REQUEST-CHANGES |

---

## Parallelism

```
PM ──────────────► PRD ──┐
                          ├──► BE  ──► contract ──┐
Designer ──────► design ──┘                        ├──► Integration ──► Reviewer ──► merge
                          ├──► FE  ────────────────┤
                          └──► QA  ────────────────┘
                  (BE ∥ FE ∥ QA all start together)
```

**Start BE, FE, and QA at the same time.** BE posts the contract early; FE builds design-driven
surfaces meanwhile and reconciles names as the contract firms; QA drafts acceptance and invariant
tests against the PRD and fills in exact symbols as BE confirms them. Only Integration genuinely
waits — it needs a wired build.

**Agents talk peer-to-peer.** Contract mismatches, final names, calibration questions get resolved
directly between the agents that own them. Route to the lead only for an owner decision or a
blocker. When briefing an agent, **name its peers** so it knows who to message.

---

## Agent lifecycle

- **One agent per PR** (or per tight cluster), stopped the moment the PR lands. Long-lived agents
  bloat context and start trusting their own stale conclusions. (`RULES.md` §7)
- **Unique names with an iteration suffix**: `pm7`, `design7`, `be7`, `fe7`, `int7`, `qa7`,
  `reviewer7`. Never reuse a name across iterations.
- **Brief from `project/`, not from a transcript.** Every agent's first instruction is to read the
  durable docs. That's what makes them disposable.
- **Concurrent writers get isolated git worktrees.** (`RULES.md` §8)

---

## The briefing template

Copy this for every agent you spawn. It is deliberately explicit about *authority* — the failure
mode is an agent that quietly makes a decision that wasn't theirs.

```markdown
You are `<name>`, the <role> for Iteration <N> — <iteration one-line goal>.

## Read first (in this order)
- project/STATE.md, project/MANDATE.md, project/TEAM.md
- project/specs/iteration-<N>-prd.md          (the gate is §<X> acceptance criteria)
- project/specs/iteration-<N>-design.md       (if your work touches the surface)
- project/specs/iteration-<N>-contract.md     (the interface you build against)
- project/DECISIONS.md — the <date> entry, plus anything tagged for this area
- CLAUDE.md — architecture, commands, conventions

## Your task
<one paragraph. The specific deliverable, and the PR it lands as.>

## You own
<the decisions this agent makes without asking>

## You do NOT own
<what belongs to whom — name the peer agent>

## Peers — message them directly
- `<name>` (<role>) — for <what>
- `<name>` (<role>) — for <what>
Resolve contract/name/calibration questions with them. Come to me only for an owner
decision or a blocker.

## Guardrails (non-negotiable)
<the PRD guardrails that constrain this specific agent>

## Definition of done
- <the acceptance criteria numbers this agent is responsible for>
- Full repo test command green (not just your package)
- Branch pushed, PR opened against the plan in the PRD's PR sequence

## Report back
What you built, what you verified and HOW, what you decided, what you could not
resolve. Be honest about anything unverified.
```

---

## Per-role charters

### Product Manager
Writes the PRD. Frames the problem and *why this iteration exists*. Sets goals and — more
importantly — **non-goals**. Writes the guardrails the reviewer will check. Writes numbered
acceptance criteria that someone who didn't build the thing can verify. Proposes the PR sequence.
Flags decisions needing the owner, with a recommendation.

Does not decide implementation, naming, or visual design.

### Product Designer
Writes the design spec: every surface, **every state** (empty, loading, error, partial, maxed),
copy tone, responsive/accessibility floors, and per-surface **reuse vs. new** so the component
system doesn't fragment. Specifies stable test hooks/ids for integration. For non-UI products this
role becomes DX/ergonomics: command shapes, error message copy, API surface feel — or is skipped.

Does not write code or decide engine/data-model behavior.

### Backend / Core Engineer
Owns domain logic, data model, persistence, and migrations. **Publishes the interface contract
early** — exact names and shapes, marked *proposed* where unsettled — because FE and QA are
building against it in parallel. Enumerates the invariants QA should encode as tests. Owns
schema/version bumps and their migration paths.

### Frontend / Client Engineer
Builds the consumer surface against the design spec and the contract. Reconciles names with BE
directly. **Never re-derives an engine-owned rule in the client** — if a threshold or a business
rule lives in the core, consume it; don't reimplement it. Adds stable, documented test hooks.

### Integration Engineer
Verifies the real, running, wired build — not the unit tests, not the types. Drives it the way a
user or caller would. **Sole owner of the automation session.** Reports console/log cleanliness.
All artifacts (screenshots, exports, dumps) go to a scratch directory and are deleted when the
check is done.

### QA Engineer
Owns the suite. Writes to **observable intention and invariants**, never mirroring implementation.
Proves every regression pin by fix-revert. Owns coverage gates — and proves each gate actually
fails when violated (`RULES.md` §9). Pushes back when a request would produce a vacuous test.

### Code Reviewer
The gate. Reads the code, not the specs — the specs can be locally consistent and collectively
wrong. Re-runs the checks that matter rather than trusting the report. Verifies each PRD acceptance
criterion and guardrail. Verdict is one of the three, stated explicitly. Nits that don't gate become
tracked follow-ups in `STATE.md`.

---

## The owner (not a sub-agent — the human)

The owner isn't staffed, but they are part of the loop, and the loop stalls without them.

**Every iteration ends by being handed back.** The lead posts a review packet — what shipped in
plain language, how to see it, the acceptance criteria with results, what was deliberately left
out, and the calls worth a second opinion. The owner uses it and optionally writes a change-list at
`human-followups/iteration-N/<topic>.md`.

**This gate exists because of what agents structurally cannot check.** Tests prove the code does
what the spec said. The reviewer proves the code matches itself. Only the owner can catch that
**the spec was wrong** — that the feel is off, that it drifted from what they pictured, that the
thing works exactly as designed and the design was the problem.

**Where the owner's change-list disagrees with a spec, the owner's list wins.** Every item is
triaged into exactly one class — fix now / next iteration / carve out / carry-forward / won't do —
and reported back. An empty handback is complete; a skipped one is not.

---

## Scaling the roster down

Small project or small iteration? Collapse it:

- **Solo-ish:** lead + one engineer + reviewer. Lead writes the PRD; reviewer covers QA. Keep the
  three-document spec as three *sections* of one file.
- **Backend-only iteration:** PM, BE, QA, reviewer. No designer, no FE.
- **Docs/spec iteration:** PM + reviewer. The gate is "the documents agree."

What never collapses: `project/` as durable memory, a spec before code, the PR gate, someone who
didn't build it checking that it works, and **the handback to the owner**.
