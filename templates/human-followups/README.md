# human-followups/

**The owner's own words, committed to the repo.**

Every iteration ends by being handed back to the owner (`PLAYBOOK.md` §3, Step 6). The owner uses
what shipped and — optionally — writes a change-list here:

```
human-followups/iteration-<N>/<topic>.md
```

One file per topic or surface when there are several; one file per iteration when there aren't.

```
human-followups/
  README.md                              this file
  templates/iteration-N-followups.md     the blank — stays put, reused each time
  iteration-3/ui-gripes.md               your actual change-lists
  iteration-4/followups.md
```

## Why this is a file and not a chat message

1. **It survives.** A change-list given in conversation is gone the next session. A committed file
   is readable by an agent in three weeks that has none of this context.
2. **It's unfiltered.** The owner's framing, not the lead's summary of it. Summaries lose the part
   that turns out to matter.
3. **It's citable.** The next PRD can point at it, and the reviewer can check the build against it.

## The precedence rule

**Where this list and a spec disagree, this list wins.** The PRD says so explicitly rather than
re-litigating it mid-iteration.

## How the team consumes it

At close-out, every item is triaged into exactly one class, out loud, and reported back:

| Class | Where it goes |
|---|---|
| **Bug in what just shipped** | Fixed now — the iteration isn't done |
| **Small / in-scope polish** | Next iteration's PRD scope |
| **Exceeds the current guardrail** | Carved into its own iteration; never blow the guardrail |
| **Not now** | `STATE.md` carry-forward, with the reason and enough detail to act on cold |
| **Won't do** | Said plainly, with the reason, logged in `DECISIONS.md` |

No item is left unaddressed. Silence on an item is how a real request becomes a forgotten one. The
owner can disagree with any classification, and their reclassification wins.

## Notes for the owner

Write it however you want — bullets, numbered gripes, screenshots, half-sentences. It does not need
to be well-formed; that's the team's job. Raw and specific beats tidy and vague.

An empty handback is a complete handback: "nothing, ship it" is a valid answer and the loop
advances.
