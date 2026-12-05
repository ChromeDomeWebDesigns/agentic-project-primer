# Iteration <N> — <name>

> **The approved artifact is the spec.** Point at it in the first line and keep this document to what
> the artifact cannot say. **A second specification document is a REQUEST-CHANGES.**
>
> **Cap: 150 non-blank prose lines — and the measure is this command, not this sentence.** Run it and
> quote its number; a rule nobody can run is a rule everybody re-derives, and four agents have drawn
> four numbers from the same file.
>
> ```sh
> f=project/specs/iteration-<N>-spec.md
> s=$(grep -n '^## 4\.' "$f" | cut -d: -f1); e=$(grep -n '^## 5\.' "$f" | cut -d: -f1)
> echo $(($(grep -cvE '^$' "$f") - $(awk -v s=$s -v e=$e 'NR>s&&NR<e' "$f" | grep -cvE '^$')))
> ```
>
> It subtracts **§4 as a block**, which is why §4 holds nothing but criteria and why no continuation
> filter is applied document-wide: outside §4 every indented line is a bullet continuation that **is**
> prose, and an unscoped indent filter would exempt all of them.

**The artifact:** `<path>`. Open it. Where this document and the artifact disagree, **the artifact
wins**.

---

## 0. Owns / Does not own / Consumers / Anchors

A four-row table. **A question has exactly one home.** Name what this document decides, what belongs
to the builder (symbol names, signatures, column shapes — **the contract is CODE**), and what belongs
to the owner and the artifact (visual design, density, copy). Then the agents that consume it, and the
sections of `ROADMAP.md` / `STATE.md` / `TEAM.md` / `MANDATE.md` it anchors to.

## 1. How to use the artifact

**Where the iteration adds no new surface there is NO artifact** — say so here, name the running app
as the reference, and delete the rest of this section. Do not invent one to satisfy the step.

- What it shows, and **which parts this iteration builds** — name them; an artifact usually spans more
  than one iteration on purpose.
- What in it is a known defect not to copy.
- Where its reasoning lives (notes panel, comments) — that is the part worth preserving.

## 2. What the owner decided

One row per directive, dated and attributed to **the owner or the Lead**. **Do not re-litigate and do
not re-derive.** If one seems wrong, that is an escalation, not a liberty. **These rows are the
rulings' only home** — there is no decision log, so a row cites nothing outside itself.

**Write a criterion after the ruling, never from a paraphrase of it.** Criteria drafted from the
owner's words alone invent sites and misattribute the ask.

| Decision | Where |
|---|---|
| | |

## 3. How we build

The PR sequence. **One coherent change per PR**, and **the screens land the real schema** — no
throwaway adapters.

A PR merges on **TWO** greens — reviewer APPROVE and a **green full-tier gate record at the SHA that
merges**, the e2e stated as one of **green / red / NOT-RUN**. Rounds before it run the fast tier. **A PR does not merge on a
NOT-RUN:** it is a third *answer*, never a third *pass*. Integration's run is the one that closes it,
**on the head that actually merges**.

**The owner sees the iteration ONCE, at the handback.** The judgement calls that would have been the
per-PR questions go into the round's follow-ups directory **as they are taken**, never written from
memory at the end.

The Builder column is `builder` or `builder-light`, and `builder-light` only where the brief can name
every change.

| PR | What | Builder | Gate |
|---|---|---|---|
| | | | |

## 4. Acceptance criteria

**Numbered, independently checkable, and assigned to a role that is actually staffed.** This is the
reviewer's gate. **An assignment to an unstaffed role is a check owed by nobody.**

1.
2.

## 5. What the artifact does not cover

The things in scope that nobody can see in the artifact — states, responsive behaviour, motion,
accessibility floors, copy.

## 6. What will bite you

Only things **found the hard way in this project**, each with the mechanism that bites. Not a list of
general cautions, and **not a catalogue of defects in reference data we are free to fix.**
