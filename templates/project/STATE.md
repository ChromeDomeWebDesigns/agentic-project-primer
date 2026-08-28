# Project State

> The living "where are we" doc. **Read this first each session; update it last.**
> For architecture/commands see root `CLAUDE.md`; for vision see `MANDATE.md`; for the reasoning
> behind past calls see `DECISIONS.md`.

**Last updated:** <YYYY-MM-DD>

---

## ▶ Now

**It.<N> — <Name>: <STATUS>.** <2–5 sentences: what shipped, with PR numbers and hard numbers
(test counts, schema versions, coverage). What's in flight. What the next PR is.>

## ▶ Next

**It.<N+1> — <Name>.** <One line on why it's next.>

## Start here for It.<N+1>

1. Read this file, `MANDATE.md` (esp. pillar <#>), `ROADMAP.md`, `DECISIONS.md` (the <date> entry),
   `TEAM.md`.
2. Read the specs: `specs/iteration-<N+1>-prd.md` (§<X> acceptance criteria = the reviewer's gate),
   `specs/iteration-<N+1>-design.md`, `specs/iteration-<N+1>-contract.md`.
3. **The goal:** <one line>.
4. **Landmines** — things that fail *silently*:
   - <the trap, why it's silent, and what pins it>
5. **PR sequence:** PR 0 docs → PR 1 <...> → PR 2 <...>

## Carry-forward

Deliberately deferred, not forgotten. Each with enough detail to act on cold.

- **<Item>** — <what, why deferred, where it's specified, what it blocks.>

## Shipped

| It. | Name | Result |
|---|---|---|
| 0 | Foundation | <PRs, what landed> |

<Prune the older entries periodically — the reasoning lives in DECISIONS.md; this file is for now.>
