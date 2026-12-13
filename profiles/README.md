# Profiles

**The spine is the whole method. A profile is only what the spine cannot know.**

The spine holds the loop, the roster, the gate discipline and the rules that cost real bugs to learn.
None of it assumes a product type. A profile answers the four questions the spine deliberately leaves
open:

| A profile states | Because the spine cannot know |
|---|---|
| **The gate commands** | The exact chain, per stage, and what each stage's output looks like |
| **What integration drives** | A browser, a simulator, a device, a CLI, an HTTP client |
| **The lane rules** | Which runs cannot overlap on one machine, and what holds a lock |
| **The traps** | Platform failures that cost an hour and will cost it again |

A profile **adds**; it never contradicts the spine. If a profile needs to overrule a spine rule, the
spine rule is wrong — fix it there.

## Available

| Profile | For |
|---|---|
| **[native-mobile](native-mobile/)** | React Native / Expo shipping to iOS, Android and web from one source |
| **[web](web/)** | A browser application with no native target |
| **[roblox](roblox/)** | A Roblox experience in Luau, synced by Rojo, with its game rules in a pure core tested outside Roblox |

## Using one

`bootstrap.sh --profile <name> <target>` installs the spine plus that profile. **`PROFILE.md` and
`RULES.md` are concatenated into one `project/PROFILE.md`**, because every agent definition points at
exactly that path — a second file is a second thing to forget to read. Any `templates/` the profile
carries are installed alongside the spine's.

**A project may use no profile.** The spine alone is coherent; you will just be writing the gate
commands yourself, which is the moment to start a profile.

## Writing one

Copy the shape of `native-mobile/`:

```
profiles/<name>/
  PROFILE.md    the four answers above
  RULES.md      the traps, each with the mechanism that makes it bite and how to apply it
  templates/    files that only make sense for this stack (optional)
```

**The bar for a trap is that it cost an hour and will cost it again.** Not a general caution, not
something the documentation already says clearly. If you cannot name the hour it cost, it belongs in
the stack's own documentation, not here.

**Keep a profile honest about its own thinness.** A profile with two traps in it should say so rather
than padding to look complete — a confident-sounding profile that is mostly guesswork is worse than a
short one that names its gaps, because the next session will trust it.
