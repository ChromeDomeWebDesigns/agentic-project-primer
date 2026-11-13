# MANDATE — <Project Name>

> North-star doc. Read this first every session. Distilled from `IDEA.md` and the approved kickoff
> plan. Everything else defers to this. **Changes here are owner decisions and they are recorded IN
> PLACE** — the ruling becomes the pillar or guardrail's own words, with a note beneath it only where
> the ruling leaves a standing constraint the clause itself does not carry. There is no decision log.

## Vision

<2–4 sentences. What this is, who it's for, and what makes it worth building.>

**One-line:** *<the elevator sentence>*

## Pillars

The 5–8 statements that must stay true. Every PR is checked against these. Make them falsifiable —
"the core module performs no I/O" is a pillar; "high quality" is not. Write the falsifier under each
one, as the test or the observation that would disprove it.

**Do not name a mechanism in a pillar.** A pillar that names one outlives it: three separate pillars
on one project had to be amended because they promised a scanner, a seeded catalog and an encryption
layer that the product later did not have. Say what the user gets and how fast; leave *how* to the
product.

**And a pillar is written in the present tense about what is true now.** A forward-looking promise
belongs in `ROADMAP.md` — a pillar asserting something untrue is the one thing in this file that
cannot be allowed, and **narrowing a falsifiable claim until the build passes it is the failure the
word *falsifiable* exists to prevent.** When what shipped falsifies a pillar, that is an escalation
to the owner, not a licence to edit the clause.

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

<Name the one decision everything else leans on. What it buys, what it costs, and what would have to
be true for it to be wrong.>

**Then enforce it with a lint rule rather than a convention, wherever it can be.** If the bet is "one
writer", a rule that fails the build on a second writer is worth more than any amount of prose,
because the failure mode is invisible.>

## Explicit non-goals

The most useful section in this file. Say what this is **not**, so nobody builds it.

- Not <...>
- No <...> until explicitly requested.
- Not <...>

## The loop in one breath

<A single paragraph describing the primary user journey end to end. If you can't write it, the
product isn't defined yet.>
