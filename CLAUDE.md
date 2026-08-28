# Agentic Team Primer — repo guide

**This repo is a method, not a product.** It holds the process we use to build software, plus the
templates and agent definitions that install it into a new project.

## Don't build product code here

Work in this repo is edits to the method itself: the playbook, the rules, the roles, the templates.
If you're here to build something, run `./bootstrap.sh <target-dir>` and work there.

## Layout

```
PLAYBOOK.md            The method: kickoff → iteration loop → close-out. The main read.
ROLES.md               The agent roster, briefing template, parallelism, lifecycle.
RULES.md               The load-bearing rules; each with the incident that produced it.
START_HERE.md          Copy-paste prompts for every phase.
bootstrap.sh           Installs the scaffolding into a project (idempotent, non-destructive).
templates/
  project/             The durable-memory docs (MANDATE, STATE, ROADMAP, DECISIONS, TEAM,
                       DESIGN_NOTES) + the three per-iteration spec templates.
  claude/agents/       Role sub-agent definitions → .claude/agents/
  claude/commands/     /kickoff, /iteration-start, /iteration-close, /catchup → .claude/commands/
  CLAUDE.md            Repo-guide template for the new project.
  IDEA.md              The idea-brief template the owner fills in.
  CATCHUP.md           The honest, code-verified status-overview template.
  github/ci.yml        CI shape: install → typecheck → test → lint → build the real artifact.
```

## Conventions for editing the method

- **Domain-agnostic.** Nothing here may assume a product type — web, API, CLI, mobile, data,
  library. Where a step needs adapting, say how (see `PLAYBOOK.md` §10).
- **Every rule in `RULES.md` carries its incident.** A rule without the story behind it gets
  ignored the first time it's inconvenient. If a new rule has no incident, it's an opinion — put
  it in `PLAYBOOK.md` instead.
- **Templates are scaffolding, not prose.** Angle-bracket placeholders, section headers that force
  the right questions, and inline notes on *why* a section exists.
- **Keep `bootstrap.sh` non-destructive.** It must stay safe to run in an existing repo.
- Changes to the method come from real projects. When an iteration teaches a transferable lesson,
  it graduates from that project's `DECISIONS.md` into `RULES.md` here.
