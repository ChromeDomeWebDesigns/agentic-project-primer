# MANDATE — <Project Name>

> North-star doc. Read this first every session. Distilled from `IDEA.md` and the approved kickoff
> plan. Everything else defers to this. Changes here are **owner decisions** and get logged in
> `DECISIONS.md`.

## Vision

<2–4 sentences. What this is, who it's for, and what makes it worth building.>

**One-line:** *<the elevator sentence>*

## Pillars

The 5–8 statements that must stay true. Every PR is checked against these. Make them falsifiable —
"the core module performs no I/O" is a pillar; "high quality" is not.

1. **<Pillar name>.** <What it means, and why it matters. Include the tension it resolves.>
2. **<Pillar name>.** ...
3. ...

## Target user

- **Primary:** <who, and what they're trying to do>
- **Secondary:** <who else>
- **Assumes:** <what prior knowledge/setup you can and cannot count on>

## Guardrails

The architectural non-negotiables. These constrain *how* we build, not what.

- **<Guardrail>.** <Statement + why. e.g. "All state changes flow through one entry point, so every
  change is auditable and replayable.">
- **<Guardrail>.** <e.g. "Client-first, server-later — nothing may be designed that can't be
  revalidated server-side.">
- **When <pillar A> and <pillar B> tension, protect <A>.** <The standing tie-break.>

## The architectural bet

<Name the one decision everything else leans on. What it buys, what it costs, and what would have
to be true for it to be wrong. Log the same thing in DECISIONS.md at It.0.>

## Explicit non-goals

The most useful section in this file. Say what this is **not**, so nobody builds it.

- Not <...>
- No <...> until explicitly requested.
- Not <...>

## The loop in one breath

<A single paragraph describing the primary user journey end to end. If you can't write it, the
product isn't defined yet.>
