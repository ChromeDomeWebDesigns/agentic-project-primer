---
description: Write an honest, code-verified status overview of the whole project.
---

Write a status overview to the session scratch dir — **never the repo root**. $ARGUMENTS

**The rule for this document: every claim is verified in the code, not in the docs.** Docs drift
optimistic. Grep, open the config, run the build, check the file's git history.

Cover:

1. **Where it actually sits** — what runs today, what a user can actually reach, and the real figures
   read from the gate's own output rather than from prose.
2. **The keystones** — the architectural bet and whether it is holding; which recent findings change
   how the next work should be done.
3. **What does NOT exist yet** — a table with an **evidence column**. This is the section that matters.
   Check each one in the source: is there a build config? Is the app identity still template defaults?
   Does the migration path preserve data? Is there error reporting, onboarding, settings, auth? Docs
   will not tell you; the code will.
4. **What *done* should mean here**, and the tiered task list to get there — blockers, strongly
   recommended, makes it feel finished.
5. **If you only do three things next.**

Then report the honest headline to the owner — including anything that is worse than the docs suggest.
Delete the file by name when they are done with it.
