# Start Here — the prompts

Copy-paste. Each assumes the project was bootstrapped, which installs `/kickoff`,
`/iteration-start`, `/iteration-handback`, `/iteration-close` and `/catchup` as slash commands — but
the prompts work standalone.

Replace `<primer>` with `~/Documents/Projects/agentic-project-primer`.

---

## 1. New project, from an idea

```sh
mkdir -p ~/Projects/<name> && cd ~/Projects/<name> && git init
<primer>/bootstrap.sh --profile <native-mobile|web|roblox> .
```

Fill in `IDEA.md`, then open Claude Code there and paste:

> We build software using the method in `<primer>`. Read its `spine/PLAYBOOK.md`, `spine/ROLES.md`,
> `spine/GATES.md` and `spine/RULES.md`, then `project/PROFILE.md` in this repo — that is how we
> work, and I do not want to re-explain it each session.
>
> Then read `IDEA.md` **completely — do not skim**.
>
> Go to plan mode and come back with questions before you propose anything. Ask me everything
> ambiguous that would change the architecture, the scope or the sequencing — I would rather answer
> fifteen questions now than discover it in iteration seven. Tell me what you would push back on,
> and mark which questions are one-way doors.
>
> Then propose: the architectural bet, the stack (with your reasoning, and where you are choosing
> versus where I already fixed it), the pillars as falsifiable statements, the non-goals, and the
> iteration roadmap.
>
> Once I approve, write `project/` and `CLAUDE.md` before any product code, then run iteration 0.
> You are the lead; you do not build it solo and you write no product code. **Three things iteration
> 0 must settle and write down: whether this project has a runner, both hooks driven once with a
> planted violation, and the gate script and lane wrapper built to `spine/GATES.md`.**

## 2. Existing project — adopt the method

Run `bootstrap.sh` in it (nothing is overwritten), then:

> We are adopting the method in `<primer>` for this repo. Read its `spine/` documents.
>
> Then read this codebase — the actual code, not the docs — and back-fill `project/`:
>
> - `MANDATE.md` — the vision, pillars and guardrails this code *already implies*. Ask me where you
>   are inferring rather than reading, and make every pillar falsifiable.
> - `ROADMAP.md` — what has shipped, and the iterations you would propose next.
> - `STATE.md` — where we actually are, with the **landmines that fail silently** and what pins each.
> - `PROFILE.md` — the real gate commands, verified by running them, and what integration drives.
> - `CLAUDE.md` — architecture, the exact commands, conventions.
>
> **Do not write a decision log.** Then give me an honest status overview, especially the "what does
> NOT exist yet" table with every row verified in the code. Tell me what is worse than I think.

## 3. Any later session

> Read `project/STATE.md` and continue.

That is genuinely it — if close-out was done properly. If it was not, that is the signal.

## 4. Start an iteration

`/iteration-start 7` — or:

> Open iteration 7: <one-line goal>.
>
> Spec it yourself as one capped document with numbered acceptance criteria, each assigned to a role
> that is actually staffed. Do not write a second spec document; where this adds a surface, point at
> the artifact I approved and treat it as the design spec.
>
> Then run the builders in parallel, one per PR, each in its own worktree with a real install, named
> `it7-builder-pr<N>`. A reviewer per PR, talking to its builder directly. Escalate to me only
> decisions I have to make.

## 5. Hand an iteration back (standard — every iteration)

`/iteration-handback 7` — or:

> Iteration 7 is merged and green. Hand it back to me before you close it or start anything else.
>
> Give me a review packet: what shipped in plain language, exactly how to run and see it, the
> acceptance criteria with pass/fail and **how** each was verified, what you deliberately left out,
> and the specific calls you want my judgement on. Tell me anything you are not confident about.
>
> And quote **every directive I gave this iteration, verbatim**, with what you built on it — that is
> the one claim no reviewer can check.
>
> Then create the round's follow-ups directory and stop.

## 6. Close an iteration

`/iteration-close 7` — or:

> I have reviewed it; my follow-ups are in `human-followups/<round>/`. Close out iteration 7.
>
> Triage every item first — fix now / next iteration / carve out / carry-forward / won't do — and
> report the classification back before you do anything else. Anything that exceeds this iteration's
> guardrail gets carved out, not crammed in.
>
> Then update `STATE.md` — enumerate its sections before you edit and diff the row set afterwards,
> and delete closed work rather than striking it through — flip the roadmap, and give me an honest
> two-line retro: what the roster caught that no gate would have, and anything reported green
> without being verified.

## 7. Before a release, or when planning goes stale

`/catchup` — or:

> Write me an honest status overview in the scratch directory. Verify every claim in the code, not
> the docs. I especially want the "what does NOT exist yet" table with an evidence column, and the
> tiered task list for what "release" actually means here.

## 8. Useful one-liners

| Say this | To get |
|---|---|
| *"A review with no driven control is not a review."* | The reviewer's actual job |
| *"What did you plant, and what went red?"* | The difference between reading and verifying |
| *"Did the mutation land?"* | The control's own control |
| *"Green, red, or not-run?"* | The third answer, which is the one that hides |
| *"Arm counts, not exit codes."* | The suite that ran nothing and exited 0 |
| *"Command and pushed SHA, both."* | A gate that says which tree it tested |
| *"Re-derive that from the code, don't tell me what the spec says."* | Verification instead of agreement |
| *"Did you run that, or are you relaying it?"* | The claim with borrowed authority |
| *"Sweep it — a guard is not a census."* | The rest of the list |
| *"Is that a gate, or a config entry nothing runs?"* | Enforcement, not decoration |
| *"Split it — those two consumers won't always want the same answer."* | The bug with a delay |
| *"Fresh agent for this PR."* | No context bloat, no stale self-trust |
| *"Escalate decisions, not status."* | Choices with recommendations attached |
| *"Hand it back before you close it."* | The review gate, when a session tries to skip it |
| *"My list wins where it disagrees with the spec."* | Ends a re-litigation mid-iteration |
| *"Keep the rule, cut the story."* | A `project/` that stays readable |
