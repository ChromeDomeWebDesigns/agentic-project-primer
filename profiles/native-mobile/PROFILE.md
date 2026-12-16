# Profile — native mobile (React Native / Expo)

**For:** one source tree shipping to iOS, Android and web. Expo Router, Continuous Native
Generation, a local database, a browser end-to-end suite and a native driver.

Read `RULES.md` beside it for the traps.

---

## The gate

```sh
npm ci && npm run typecheck && npm test && npm run lint && npm run build
CI=1 npx playwright test
```

**`npm run build` is `expo export` for every platform plus a native prebuild check.** That is the
real deployable artifact, and it belongs in the gate: a tree that typechecks and tests green can
still fail to produce an app.

**The chain above is the full tier.** The gate script (`spine/GATES.md`) runs it as
`--tier full`, and runs the fast tier as:

```sh
npm ci && npm run typecheck
npm run test --workspace <each affected workspace>   # plus the cheap root checks
npm run lint
CI=1 npx playwright test --project=chromium --grep @smoke
```

The affected set comes from each workspace's `package.json` dependencies, walked to every dependent.
The script clears the web build directory before it starts, and checks the dev server and any
emulator ports are free before the e2e stage.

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
  to a port check.
- **Every native build and every simulator or emulator run takes the gate's lane lock**, through the
  same wrapper as the gate — an `xcodebuild`, a Gradle build, an `expo run:*`, a native driver suite.
  A native build saturates every core for minutes, and one outside the lock starves a gate into
  timeouts that read like defects, while a second emulator collides with the first on its ports.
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
So "the release path needs signing we do not have" is false for those destinations, and a blocker
recorded that way outlives its own correction unless the **reason** is corrected with the status.

**No device for one platform is not the same decision as not building for it.** Build against the
emulator; release when a device exists. Say which.

## Distribution — from a release build to the store

**Decide these before the first real user installs, because each is expensive or impossible to
change afterwards.** Each one goes in `app.json` and is asserted by `npm run build`, like any native
setting (`RULES.md`, *Native projects are generated*).

| Decision | Why it cannot wait |
|---|---|
| **The bundle identifier** | A changed identifier is a different app with its own sandbox. Nothing installed under the old one can be read by the new one; users move only through an export the app already ships. |
| **Which devices** (`ios.supportsTablet`) | Declaring tablet support makes the store demand tablet screenshots and review on a tablet layout. Pin the value the store listing assumes, exactly, not "falsy". |
| **The version and build number** | The marketing version and the build number are read from `app.json` into the generated plist. Every upload needs a build number higher than the last one uploaded; the store refuses a repeat after the archive has already been built. |
| **Export compliance** (`ITSAppUsesNonExemptEncryption`) | An app that bundles its own cryptography answers this on every upload unless the plist states it. The honest answer can depend on which countries the app is sold in — decide availability first, then set the key. |
| **The privacy manifest and the store's privacy answers** | Generate the manifest from config and keep the store's answers consistent with it and with every SDK's own manifest. A reviewer compares them. |

**The store asks for what the build cannot carry.** A support URL that resolves, a privacy policy URL,
a review account when the app has sign-in, age-rating answers, and screenshots at the exact pixel sizes
of each required device class — a larger class's images are refused by a smaller class's slot, not
scaled. Put each in a checklist the owner can follow field by field, and record what the console
actually asked for, because it is not what the documentation lists.

**Record the platform SDK floor at every upload.** The store raises the minimum SDK on a fixed
schedule and warns at upload. An update shipped after the deadline cannot be built with the toolchain
that built the release, and the warning is shown once.
