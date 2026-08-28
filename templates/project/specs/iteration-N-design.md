# Iteration <N> — Design Spec

> **Author:** Designer (`design<N>`). **Owns:** surfaces, states, layout, copy tone, reuse-vs-new,
> test hooks, accessibility/responsive floors.
> **Does not own:** the underlying behavior (BE, `iteration-<N>-contract.md`) or scope (PM, PRD).
> **Consumers:** `fe<N>` (builds this), `int<N>` + `reviewer<N>` (verify against §<acceptance>).
> **Anchors:** the existing design system / conventions; MANDATE pillar <#>.
>
> *For non-UI products this doc becomes the **ergonomics spec**: command shapes, output formats,
> error copy, API surface feel. Same structure — surfaces and states are just different things.*

---

## 0. TL;DR — the surfaces, one line each

1. **<Surface>** — <one line>.
2. ...

## 1. Surface 1 — <Name>

### 1.1 Placement
<Where it lives, and what it replaces or extends. Prefer upgrading an existing surface over adding
a new one; say which and why.>

### 1.2 States
Every state, not just the happy one:

| State | Condition | Appearance / output |
|---|---|---|
| Default | <...> | <...> |
| Empty | <...> | <the honest empty message — never a fake zero> |
| Loading | <...> | <...> |
| Error | <...> | <...> |
| Edge / maxed | <...> | <...> |

### 1.3 Copy
<Exact strings where they matter. Tone. What must never be said (e.g. a number that would leak
hidden state).>

### 1.4 Reuse / new
- **Reuse:** <existing components/patterns this must use.>
- **New:** <the primitives this iteration adds — and why an existing one wouldn't do.>
- **Test hooks:** `<stable-id-1>`, `<stable-id-2>` — so `int<N>` can drive it.

### 1.5 Responsive / accessibility floors
<Minimum width, both themes, contrast, keyboard/screen-reader requirements.>

## 2. Surface 2 — <Name>
...

## 8. Contract coordination

<Fields this design needs from `iteration-<N>-contract.md`, and the resolution status of each.
Mark RESOLVED / OPEN with the peer agent named.>

## 9. Per-surface acceptance hooks

For `int<N>` and the Reviewer — how to *see* each surface is right.

1. **Surface 1:** <the concrete check.>
2. ...
