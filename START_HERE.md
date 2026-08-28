# Start Here — the prompts

Copy-paste. Each one assumes the project was bootstrapped (`bootstrap.sh`), which installs
`/kickoff`, `/iteration-start`, `/iteration-close`, and `/catchup` as slash commands — but the
prompts work standalone too.

---

## 1. New project, from an idea

```bash
mkdir -p ~/Projects/<name> && cd ~/Projects/<name> && git init
~/Documents/Projects/agentic-team-primer/bootstrap.sh .
```

Fill in `IDEA.md`, then open Claude Code in that directory and paste:

> We build software using the method in `~/Documents/Projects/agentic-team-primer`. Read its
> `PLAYBOOK.md`, `ROLES.md`, and `RULES.md` first — that's how we work, and I don't want to
> re-explain it each session.
>
> Then read `IDEA.md` in this repo **completely — don't skim**; there's a lot of basis in there to
> load into context.
>
> Go to plan mode and come back with questions before you propose anything. Ask me everything
> ambiguous that would change the architecture, the scope, or the sequencing — I'd rather answer
> fifteen questions now than discover it in iteration seven. Tell me what you'd push back on.
>
> Then propose: the architectural bet, the stack (with your reasoning, and where you're choosing
> vs. where I already fixed it), the pillars, the non-goals, and the iteration roadmap.
>
> Once I approve, write `project/` and `CLAUDE.md` before any product code, then run iteration 0.
> Use the role sub-agent team from the primer — you're the lead, you don't build it solo. Feature
> branch → PR → review → merge, with CI gating main.

---

## 2. Existing project — adopt the method

Run `bootstrap.sh` in it (nothing is overwritten), then:

> We're adopting the method in `~/Documents/Projects/agentic-team-primer` for this repo. Read its
> `PLAYBOOK.md`, `ROLES.md`, and `RULES.md`.
>
> Then read this codebase — the actual code, not just the docs — and back-fill `project/`:
>
> - `MANDATE.md` — the vision, pillars, and guardrails this code *already implies*. Ask me where
>   you're inferring rather than reading.
> - `ROADMAP.md` — what's shipped (mark Done), and the iterations you'd propose next.
> - `DECISIONS.md` — the non-obvious calls already baked into the code, each with the *why* as
>   best you can reconstruct it. Mark reconstructions as such.
> - `STATE.md` — where we actually are right now.
> - `CLAUDE.md` — architecture, the exact commands, conventions.
>
> Then write me an honest `CATCHUP_OVERVIEW.md` (primer template) — especially the **"what does
> NOT exist yet"** table, with each row verified in the code. Tell me what's worse than I probably
> think.

---

## 3. Any later session

> Read `project/STATE.md` and continue.

That's genuinely it — if close-out was done properly. If it wasn't, that's the signal that the
previous session skipped step 6.

---

## 4. Start an iteration

`/iteration-start 7` — or:

> Open iteration 7: <one-line goal>.
>
> Spec it first as a docs-only PR — PM writes the PRD with numbered acceptance criteria and
> guardrails, the designer writes the UX spec, the core engineer writes the interface contract.
> Three docs, declared owners, and the gate is that they agree with each other.
>
> Then run BE, FE, and QA in parallel against the contract. Let them message each other directly
> for names and shapes — escalate to me only decisions I have to make. Fresh agents named with the
> iteration suffix, one per PR, stopped when it lands. Isolated worktrees for concurrent writers.

---

## 5. Hand an iteration back (standard — every iteration)

`/iteration-handback 7` — or:

> Iteration 7 is merged and green. Hand it back to me before you close it or start anything else.
>
> Give me a review packet: what shipped in plain language, exactly how to run and see it, the
> acceptance criteria with pass/fail and how each was verified, what you deliberately left out, and
> the specific calls you want my judgment on. Tell me anything you're not confident about.
>
> Then create `human-followups/iteration-7/` and stop. I'll review it and either write a
> change-list there or tell you there's nothing.

---

## 6. Close an iteration

`/iteration-close 7` — or:

> I've reviewed it; my follow-ups are in `human-followups/iteration-7/`. Close out iteration 7.
>
> Triage every item first — fix-now bug / next-iteration scope / carve into its own iteration /
> carry-forward / won't-do — and report the classification back to me before you do anything else.
> Anything that exceeds this iteration's guardrail gets carved out, not crammed in.
>
> Then update `STATE.md` (including the "start here for It.8" block and the landmines that fail
> silently), append the decisions with their *why* and *how to apply*, flip `ROADMAP.md`, and give
> me an honest two-line retro: what the roster caught that no gate would have, and anything
> reported green without being verified.

---

## 7. Before a release, or when planning goes stale

`/catchup` — or:

> Write me a `CATCHUP_OVERVIEW.md`. Verify every claim in the code, not the docs. I especially
> want the **"what does NOT exist yet"** table with an evidence column, and the tiered task list
> for what "release" actually means here.

---

## 8. Useful one-liners

| Say this | To get |
|---|---|
| *"Escalate decisions, not status."* | Fewer check-in questions, more actual choices with recommendations |
| *"Re-derive that from the code, don't tell me what the spec says."* | The reviewer's actual job |
| *"Prove that pin by fix-revert."* | A regression test that has been seen to fail |
| *"Run the full repo test command, not just that package."* | The gate that lives somewhere else |
| *"Is that a gate, or a config entry nothing runs?"* | Enforcement, not decoration |
| *"Split it — those two consumers won't always want the same answer."* | The `RULES.md` §1 fix |
| *"Fresh agent for this PR."* | No 900k-token context bloat |
| *"Is coverage adequate, honestly?"* | The honest "no, it's a foundation" that starts real work |
| *"Hand it back before you close it."* | The review gate, when a session tries to skip it |
| *"My list wins where it disagrees with the spec."* | Ends a re-litigation mid-iteration |
