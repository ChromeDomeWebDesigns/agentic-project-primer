# Profile — native mobile (React Native / Expo)

**For:** one source tree shipping to iOS, Android and web. Expo Router, Continuous Native
Generation, a local database, a browser end-to-end suite and a native driver.

This profile is thick because it was extracted from a project that shipped this exact stack to a real
device over nineteen iterations. Read `RULES.md` beside it for the traps.

---

## The gate

```sh
npm ci && npm run typecheck && npm test && npm run lint && npm run build
CI=1 npx playwright test
```

**`npm run build` is `expo export` for every platform plus a native prebuild check.** That is the
real deployable artifact, and it belongs in the gate: a tree that typechecks and tests green can
still fail to produce an app.

**Per-stage notes that have each cost a gate:**

- **`npm test` at the repo root is the full-repo command.** Never the per-package one — repo-wide
  integrity checks live in one workspace and scan the others.
- **Lint from the repo root only.** Invoked inside a workspace, the linter resolves a different
  working directory and false-positives cross-package rules.
- **Two test runners is normal and must be reported per workspace.** A monorepo with an app and
  shared packages typically ends up with jest for anything rendering components and vitest for the
  pure packages. Derive the set from the integrity script, never from the architecture section of a
  guide.
- **The app's jest suite runs from the app directory**, not the repo root — from the root it fails
  wholesale in the router harness, and the working directory is the bug, not the code. It also needs
  `--forceExit`: it finishes and never exits, which through a pager reads as a hang.
- **Clear the web build directory before a re-gate.** `expo export` can keep a previous entry bundle,
  which reds a provenance check on an otherwise clean tree.

## What integration drives

Three surfaces, and **they are three claims, never one average**:

| Surface | Driven by | Reports |
|---|---|---|
| **Web** | The browser suite against the **exported** build, served over a secure context | green / red / NOT-RUN with arm counts |
| **iOS** | Simulator, and a real device once signing exists | Per-criterion pass/fail plus console |
| **Android** | Emulator, and a real device once a keystore exists | Per-criterion pass/fail plus console |

**Integration is the sole owner of every one of them.** A simulator, an emulator and a browser
context are stateful: two agents on one produce readings whose owner cannot be determined afterwards,
and a read-only screencap is still exposed.

## Lane rules

- **The lane is CPU, not ports.** A jest or vitest suite binds nothing, so a full suite is invisible
  to a port check. While a full end-to-end run or a native build is in flight, nobody else runs a
  suite or a build.
- **One agent per device.** Always.
- **Check the dev server port before an end-to-end run.** A stale bundler makes the browser suite run
  nothing and exit 0.

## Release reality

**Say out loud which of these you have, because they are routinely conflated:**

| Claim | What it actually requires |
|---|---|
| "It runs" | A debug build fetching from the bundler |
| "The release bundle path works" | A Release build with the bundler **stopped** |
| "It is signed" | A certificate, a provisioning profile and a team — **only needed for a device** |
| "It is on a device" | All of the above, plus the device |

A simulator or emulator release build needs **no certificate, no provisioning profile and no team**.
One project carried "the release path needs signing we do not have" as a blocker for weeks; it was
false for those destinations, and the *reason* had to be corrected as well as the status, or the next
reader re-derives the same wrong conclusion.

**No device for one platform is not the same decision as not building for it.** Build against the
emulator; release when a device exists. Say which.
