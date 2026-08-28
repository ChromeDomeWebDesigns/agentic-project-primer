# Team & Workflow

This project is built by a **team lead** (the primary session) orchestrating focused **role
sub-agents**. All members read `project/` as shared context before acting.

The full method is in the primer (`PLAYBOOK.md`, `ROLES.md`, `RULES.md`). This file is the
project-specific version: the roster we actually use, the standing policies, and the rules that
have bitten *us*.

## Roster

| Role | Responsibility | Notable constraint |
|---|---|---|
| **Team Lead** | Orchestrates, integrates, talks to the owner; owns `STATE.md` + `DECISIONS.md` + `TEAM.md`. | Does not build the iteration solo. |
| **Product Manager** | The iteration PRD in `project/specs/`. | Owns scope. No code. |
| **Product Designer** | Surfaces, states, copy, reuse-vs-new, test hooks. | Design specs. No code. |
| **Backend / Core Engineer** | Domain logic, data model, migrations, the interface contract. | Publishes the contract early. |
| **Frontend / Client Engineer** | The consumer-facing surface, wired to the contract. | Adds stable test hooks. Never re-derives a core-owned rule. |
| **Integration Engineer** | End-to-end verification of the real running build. | **Sole owner of the automation session.** Artifacts → scratch dir, deleted when done. |
| **QA Engineer** | The test suite: units, invariants, regression pins, coverage gates. | Tests observable intention. Proves pins by fix-revert. |
| **Code Reviewer** | Reviews every PR; holds merge rights. | Re-derives from code, not from specs. |

## Per-iteration flow

1. **PM** drafts the PRD (`specs/iteration-<N>-prd.md`, from `specs/templates/`) with numbered
   acceptance criteria.
2. **Designer** produces the UX spec; **BE** produces the interface contract. All three land as a
   **docs-only PR 0**; its gate is *the three documents agree*.
3. **BE + FE + QA start in parallel** against the contract and the design spec.
4. **QA** proves the invariants; **Integration** verifies the wired build end to end.
5. **Reviewer** reviews each PR: APPROVE / APPROVE-WITH-NITS / REQUEST-CHANGES.
6. **Lead** merges on green + approve, then **hands the iteration back to the owner** — a review
   packet, and an invitation to write `human-followups/iteration-N/<topic>.md`. **Standard, every
   iteration. The loop does not advance until the owner has reviewed.**
7. **Lead** triages the follow-ups, updates `STATE.md` + `DECISIONS.md` + `ROADMAP.md`, and opens
   the next iteration.

## The handback

Tests prove the code does what the spec said. Only the owner can catch that **the spec was wrong**,
that the feel is off, or that the work drifted from what they pictured. That's why this gate is
standard rather than occasional.

The owner's change-list lives at `human-followups/iteration-N/<topic>.md` — committed, in their own
words. **Where it disagrees with a spec, the owner's list wins**; the next PRD states that rather
than re-arguing it. Every item is triaged into exactly one class (fix now / next iteration / carve
out / carry-forward / won't do) and reported back. An empty handback is complete; a skipped one is
not. See `human-followups/README.md`.

## Parallelism & cross-agent communication

**Run roles concurrently and let sub-agents talk directly — don't serialize what can overlap.**

- BE posts the contract early (marked *proposed* where unsettled); FE builds design-driven surfaces
  meanwhile; QA drafts acceptance tests against the PRD and fills in exact symbols as BE confirms.
- Agents resolve contract mismatches, final names, and calibration questions **peer-to-peer**.
  Escalate to the Lead only for an owner decision or a blocker.
- The Lead names each agent's peers in its brief.

## Agent lifecycle

- **One agent per PR**, stopped the moment it lands. Long-lived agents bloat context and start
  trusting their own stale conclusions.
- **Names carry the iteration suffix** — `pm7`, `be7`, `fe7`, `qa7`, `reviewer7`. Never reused.
- **Concurrent writers get isolated git worktrees.** The shared checkout is not safe for two.

## Standing policies

- **Auto-merge:** once the Reviewer approves (APPROVE or APPROVE-WITH-NITS with no gating issues)
  **and** CI is green, the Lead merges and then reports. No separate go-ahead. Non-gating nits
  become tracked follow-ups in `STATE.md`. REQUEST-CHANGES or red CI still blocks.
- **Every unit of work:** feature branch → PR → review → merge. CI gates the main branch.
- **Run the full repo test command before pushing** — the same command CI runs, not the local
  package's.
- **Acceptance criteria live in the PRD**; QA + Integration verify against them before merge.
- **Commit/push only as work completes.** Remote: `<git@github.com-alias:org/repo.git>`.

## Rules that have bitten us

<Append project-specific incidents here as they happen. Each: the rule, the incident, how to apply.
Start from the primer's RULES.md and keep only what's live for this project.>

## The briefing template

Copy this for every agent spawned. It is deliberately explicit about **authority** — the failure
mode is an agent quietly making a decision that wasn't theirs.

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
<one paragraph: the specific deliverable, and the PR it lands as.>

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
- Branch pushed, PR opened per the PRD's PR sequence

## Report back
What you built, what you verified and HOW, what you decided, what you could not
resolve. Be honest about anything unverified.
```
