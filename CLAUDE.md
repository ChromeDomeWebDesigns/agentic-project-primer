# Agentic Project Primer — repo guide

**This repo is a method, not a product.** It holds the process we use to build software, plus the
templates and agent definitions that install it into a new project.

## Don't build product code here

Work in this repo is edits to the method itself. If you are here to build something, run
`./bootstrap.sh --profile <name> <target-dir>` and work there.

## Layout

```
spine/                 The method. Stack-agnostic and complete on its own.
  PLAYBOOK.md            kickoff → iteration loop → close-out. The main read.
  ROLES.md               lead / builder / reviewer; briefing, parallelism, lifecycle, worktrees.
  GATES.md               what a gate is, how to report one, every way one has lied.
  RULES.md               the load-bearing rules, each with the mechanism that makes it bite.
  templates/             everything bootstrap.sh installs:
    project/               MANDATE, STATE, ROADMAP, TEAM + the one spec template
    claude/agents/         builder, builder-light, code-reviewer, integration-engineer → .claude/agents/
    claude/commands/       /kickoff /iteration-start /iteration-handback /iteration-close /catchup
    claude/hooks/          the no-code-comments and no-polling hooks → .claude/hooks/
    claude/settings.json   the PreToolUse wiring for those hooks
    CLAUDE.md IDEA.md CATCHUP.md human-followups/README.md ci.yml
profiles/              What the spine cannot know: commands, driver, lanes, traps.
  README.md              the contract a profile satisfies, and how to write one
  native-mobile/         PROFILE.md + RULES.md (thick — extracted from a shipped project)
  web/                   PROFILE.md + RULES.md (thin, and says so)
  roblox/                PROFILE.md + RULES.md (thin; one project deep, marks every unverified claim)
bootstrap.sh           Installs spine + optional profile. Idempotent and non-destructive.
START_HERE.md          Copy-paste prompts for every phase.
```

## Conventions for editing the method

- **The spine is stack-agnostic.** Nothing in `spine/` may assume a product type — web, API, CLI,
  mobile, data, library. If a statement needs a toolchain to be true, it belongs in a profile.
- **A profile adds; it never contradicts.** If a profile needs to overrule a spine rule, the spine
  rule is wrong — fix it there.
- **Every rule in `spine/RULES.md` names the mechanism that makes it bite**, in the present tense:
  what goes wrong, and why nothing goes red when it does. **No chronology, no dates, no iteration
  numbers, no project references, no counts of what a past round cost.** A rule stating what is true
  of the failure is portable; a rule recounting where it was met is a story, and it ages.
  - If a proposed rule has no mechanism — only an outcome somebody observed once — it is an opinion.
    Put it in `PLAYBOOK.md` or leave it out.
- **The bar for a profile trap is that it cost an hour and will cost it again.** Not a general
  caution, and not something the stack's own documentation already says clearly. If you cannot name
  the hour it cost, leave it out.
- **Keep a profile honest about its own thinness.** A short profile that names its gaps beats a
  padded one, because the next session will trust whatever it finds here.
- **Templates are scaffolding, not prose.** Angle-bracket placeholders, headers that force the right
  questions, and inline notes on *why* a section exists.
- **Keep `bootstrap.sh` non-destructive and drive it after changing it.** Run it into a throwaway
  directory, twice, and check the second run creates nothing.
- **Changes to the method come from real projects**, but arrive stripped. A lesson graduates into
  `spine/RULES.md` or a profile as **the rule plus its mechanism** — never as the account of the
  iteration that found it.

## Remote

`git@github.com-cdwd:ChromeDomeWebDesigns/agentic-project-primer.git` — the CDWD identity. Never the
bare `git@github.com:` host; it resolves the wrong key.
