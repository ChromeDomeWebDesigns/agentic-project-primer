# Iteration <N> — <Name> (PRD)

> **Status:** PR 0 deliverable. **Author:** PM (`pm<N>`).
> **Owns:** the problem statement, goals/non-goals, guardrails, the feature list, numbered
> acceptance criteria (§7 = the Reviewer's gate), the build PR sequence.
> **Does not own:** exact symbol names + interface shapes (BE, `be<N>`, in
> `iteration-<N>-contract.md`); the visual/interaction design (Designer, `design<N>`, in
> `iteration-<N>-design.md`).
> **Consumers:** `design<N>`, `be<N>`, `fe<N>`, `qa<N>`, `int<N>`, `reviewer<N>`.
> **Anchors:** MANDATE pillars <#, #>; `DECISIONS.md` <date>; carry-forward items in `STATE.md`.

---

## 1. Why this iteration exists

<The problem, in the owner's framing where possible. What's broken, missing, or newly possible.
If a prior iteration surfaced this, say which and how it surfaced.>

## 2. Goals & non-goals

**Goals**
1. <Outcome, not implementation.>
2. ...

**Non-goals**
- <Explicitly out of scope, with the reason. This section prevents scope creep more than any
  other in the document.>
- <Things deferred to a named later iteration.>

## 3. Users & the change in their experience

<Before → after, from the user's or caller's point of view. One paragraph.>

## 4. The work

For each item: what it is, why, and — where relevant — the **lean** on a key implementation
question (*reuse the existing surface* vs *new mechanism*; *pure display of something that already
exists* vs *new core hook*). The lean is a recommendation with a reason; the owning role decides.

### 4.1 <Item>
**What:** <...>
**Why:** <...>
**Lean:** <recommendation + reason. Name who makes the final call.>

### 4.2 <Item>
...

## 5. Guardrails — the non-negotiables the Reviewer checks

1. **<Invariant>.** <Statement + how it could be violated *silently*.>
2. **<Invariant>.** <e.g. "No schema-version change; the `<core>` diff is additive only.">
3. **<Invariant>.** <e.g. "Nothing may bypass `<the single entry point>`.">

## 6. Build PR sequence

Ordered so the contract-defining PR lands and settles before surfaces build against it.

- **PR 0 — docs.** This PRD + design spec + contract. **No code.** Gate: the three documents agree.
- **PR 1 — <core/contract>.** <Scope.> Tests: <the invariants QA pins here.>
- **PR 2 — <surface>.** <Scope.>
- **PR 3 — <surface / hardening>.** <Scope.>

<State explicitly what must NOT be reopened later — the build-once claim.>

## 7. Acceptance criteria — the Reviewer's gate

Numbered, each independently checkable by someone who didn't build it.

1. <Observable behavior: the concrete condition and the expected result.>
2. ...

Engineering invariants:
N. **Determinism / idempotency / replay:** <the pin>.
N+1. **Schema version** stays `<X>` (or bumps `<X>`→`<Y>` with a migration proven by test).
N+2. **CI green on a clean checkout:** install → typecheck → test → lint → build artifact.

## 8. Open questions for the owner

Each with options, a **recommendation**, and whether it's reversible.

1. **<Question>** — Options: <A> / <B>. **Recommend <A>** because <...>. Reversible: <yes/no>.

## 9. Coordination notes

- **`be<N>`** owns <...>. Open confirm: <...>.
- **`design<N>`** designs <...> against this PRD + the contract.
- **`fe<N>` / `qa<N>` / `int<N>`** build and verify against the settled contract; §7 is the gate.
