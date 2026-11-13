# human-followups/

**The owner's own words, committed to the repo.** Nothing in here is written by an agent except this
file.

Every iteration ends by being handed back to the owner. They use what shipped and — optionally —
write a change-list here:

```
human-followups/<round>/<topic>.md
```

A **round** is an iteration, or the release the iterations belong to. One directory per round, flat,
one file per topic. There is no required shape: a list, a paragraph, a screenshot reference, or one
line.

**Undated and flat on purpose.** Dated per-iteration directories accumulate into a tree nobody reads
and that has to be deleted later; the round is the only grouping that stays useful.

## What goes in

Anything noticed while using the thing — a defect, an annoyance, something that feels wrong, a
decision only the owner can make.

**Where it disagrees with a spec, the owner's list wins.** The next spec states that rather than
re-arguing it.

## What the Lead does with it

Every item is triaged into exactly one class and reported back:

| Class | Meaning |
|---|---|
| **Fix now** | This round. The iteration is not done |
| **Next iteration** | Scoped into the next spec |
| **Carve out** | Real, but deliberately its own iteration — with the reason |
| **Carry-forward** | Recorded in `project/STATE.md` as open work |
| **Won't do** | Declined, with the reason, to the owner's face |

The owner's reclassification wins. **No item goes unaddressed** — silence on an item is how a real
request becomes a forgotten one.

**An empty handback is complete. A skipped one is not.**
