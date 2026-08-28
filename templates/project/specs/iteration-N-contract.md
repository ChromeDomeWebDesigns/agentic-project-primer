# Iteration <N> — Interface Contract

> **Author:** Core/Backend engineer (`be<N>`). **Owns:** exact names, shapes, semantics, and the
> invariants that must be encoded as tests.
> **Does not own:** scope (PM) or presentation (Designer).
> **Consumers:** `fe<N>` builds against this; `qa<N>` pins the invariants in §<X>;
> `reviewer<N>` checks the surface matches.
> **Status convention:** every symbol is marked **SHIPPED** / **PROPOSED** / **OUT**. Publish this
> early with PROPOSED entries so FE and QA are unblocked — that's the point of the doc.
>
> *"Interface" means whatever the boundary is: exported functions, HTTP routes, message schemas,
> DB tables, CLI flags, generated types.*

---

## 0. TL;DR — the verdict

<The one-paragraph answer to "how much new surface does this iteration actually need?" Being able
to say "one small additive change plus UI" is a good outcome; say so loudly when it's true.>

| Item | Category | New surface |
|---|---|---|
| <item> | pure-display / additive-derived / new-mechanism | <none / field / endpoint / table> |

## 1. <Symbol or endpoint name> — **<STATUS>**

### 1.1 Shape

```ts
// or JSON schema, SQL DDL, proto, CLI usage — whatever the boundary speaks
```

### 1.2 Semantics
<Exact meaning of each field. Units. Ranges. Null/absent behavior. What it is NOT.>

### 1.3 Derivation
<If derived, the exact rule — so FE never re-derives it and QA can pin it.>

### 1.4 Guardrails
<What must remain true about this symbol. Anything it must never expose or depend on.>

## 2. <Next symbol>
...

## <X>. Invariants to encode as tests

The handoff to `qa<N>`. Each one stated so it can be written as a test without further questions.

1. **<Invariant>** — <the property, and the concrete case that would violate it.>
2. **Determinism / idempotency** — <the replay or re-run pin.>
3. **No leak** — <the field that must never appear in output; assert on the rendered/serialized
   result, not on the source.>
4. **Migration** — <old shape → new shape, and the test proving old data still loads.>

## <Y>. Schema / version impact

- **Version:** stays `<N>` / bumps `<N>`→`<N+1>`.
- **Migration:** <additive? destructive? what happens to existing data?>
- **Proof:** <the test that loads pre-migration data and asserts the result.>

## <Z>. Open items

Display-shape or naming questions only — anything ambiguous at the *behavior* level is a blocker,
not an open item. Name the peer who decides each.
