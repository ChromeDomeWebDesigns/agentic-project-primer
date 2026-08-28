---
description: Write an honest, code-verified status overview of the whole project.
---

Write `CATCHUP_OVERVIEW.md` (or update it) with the structure below.
$ARGUMENTS

**The rule for this document: every claim is verified in the code, not in the docs.** Docs drift
optimistic. Grep, open the config, run the build, check the git history of the file.

Cover:
1. **Where it actually sits** — what runs today, the real numbers (tests per layer, schema
   version, coverage, PRs merged), what a user can actually reach.
2. **The keystones** — the architectural bet and whether it's holding; the build arc in one line
   per iteration; which recent findings change how the next work should be done.
3. **The process rules we paid for** — the load-bearing lessons, each with its incident.
4. **What does NOT exist yet** — a table with an **evidence column**. This is the section that
   matters. Check each one in the source: is there a build config? Is the app identity still
   template defaults? Does the migration path preserve data? Is there error reporting, onboarding,
   settings, auth? Docs won't tell you; the code will.
5. **What "done"/"release" should mean here**, and the tiered task list to get there — 🔴 blockers,
   🟡 strongly recommended, 🟢 makes it feel finished.
6. **If you only do three things next.**

Then report the honest headline to the owner — including anything that's worse than the docs
suggest.
