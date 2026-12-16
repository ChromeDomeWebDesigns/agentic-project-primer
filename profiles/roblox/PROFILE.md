# Profile — Roblox

**For:** a Roblox experience built in Luau, synced with Rojo, with every instance the code depends on
defined in the repository. Game rules live in a pure Luau core that runs and is tested outside Roblox;
Roblox code is a thin layer over it.

Read `RULES.md` beside it for the traps.

**This profile is young and says so.** Each command below is marked **verified** (run on this
machine, including a planted red) or **UNVERIFIED** (taken from the tool's official documentation and
not yet run). The first project's foundation iteration verifies the rest and rewrites this file.

---

## Sources

**The strict rule is for engineering — code, APIs, platform behaviour.** For market, game-design and
player-behaviour evidence, community sources — DevForum design threads, developer postmortems,
devlogs, analytics sites, game wikis — are real input: label each by its source type and weigh it,
never discard it.

**For engineering, official channels only.** Roblox's own documentation (`create.roblox.com/docs`, including the Engine
API reference and Open Cloud), `luau.org`, the `Roblox` GitHub organization, and each tool's own
repository and documentation. On the DevForum, only announcements by Roblox staff.

**No forum code, community snippets, tutorials or videos**, and **no community library by default**.
A community library — a data-store wrapper, a big-number type, a test framework fork — is an explicit
kickoff decision, weighed against writing our own on the official API, and the choice and its reason
go in `MANDATE.md`.

*Why:* a copied snippet arrives with the poster's authority and none of their verification
(`spine/RULES.md`, *every claim gets checked by someone who did not make it*). Most Roblox community
code is written by people learning the platform, and nothing goes red when it is wrong. A platform
claim enters a spec, a rule or the code only once an official page confirms it, and the page is cited.

## The gate

```sh
~/.rokit/bin/rokit install
~/.rokit/bin/rojo sourcemap default.project.json --include-non-scripts -o sourcemap.json
~/.rokit/bin/luau-lsp analyze --sourcemap sourcemap.json <roblox definitions> src
~/.rokit/bin/lune run test
~/.rokit/bin/selene src && ~/.rokit/bin/stylua --check src
jq empty default.project.json && ~/.rokit/bin/rojo build default.project.json -o <scratch>/game.rbxl
```

| Stage | Command | Status |
|---|---|---|
| **Install** | `rokit install` — every tool the gate runs, pinned in `rokit.toml` | UNVERIFIED |
| **Typecheck** | `luau-lsp analyze` against a Rojo sourcemap and the Roblox definitions; `--!strict` on every first-party file | UNVERIFIED — the README names `luau-lsp analyze` and defers flags to `--help`. Reds on a non-zero exit **or** an `[ERROR]` line (`RULES.md`) |
| **Test** | `lune run` on the pure core, through a runner that prints its arm counts | UNVERIFIED — the runner is chosen on the foundation iteration |
| **Lint** | `selene src` (selene **0.28.0 or later**) and `stylua --check src`, from the repo root | stylua 0.20.0 verified red on an unformatted file; selene UNVERIFIED on a current version |
| **Build** | `jq empty` on the project file, then `rojo build` to a scratch path, never the repo | rojo 7.4.4 verified red on a malformed project file. rojo 7.7.1 alone accepts a file missing a comma, and the `jq empty` step reds it (verified) |
| **Core boundary** | a sweep of the core folder for Roblox globals (below) | verified with BSD grep 2.6.0 and ugrep 7.8.4, including a red on a planted `game:GetService` |

**Rokit, not Aftman.** Aftman's repository is archived and its README says it is no longer
maintained. Rokit is maintained under the `rojo-rbx` organization and states drop-in compatibility
with `aftman.toml` and `foreman.toml`. Foreman is Roblox's own, but Rokit's README describes it as
angled toward Roblox's internal use; Rokit is the choice until that changes.

**The build is the real artifact** only because the place is fully managed (below). A place that
depends on instances living in Studio builds green and cannot run.

**Fast and full tiers.** The fast tier is install, typecheck, the core tests, lint and the boundary
check. The full tier adds the build and the engine checks below. There are no workspaces to map a diff
onto until the project has more than one package; until then the fast tier runs every core test,
which is cheap because the core does no I/O.

**The smoke subset is NOT-RUN until engine checks exist.** `spine/GATES.md` puts a tagged end-to-end
smoke subset in the fast tier. Until the project has a way to run tests inside the engine, the gate
records that stage as NOT-RUN — never omits it, and never reports it green.

## The pure core, and the line that enforces it

**The economy, the formulas, the progression rules and the save-data migrations live in one folder
that never touches Roblox.** Time, randomness and player state are arguments. That is what lets the
test stage run under Lune with no engine, in seconds, on every round — and it is the only part of the
game an agent can test without Studio.

The line is enforced by a sweep, because a convention that a module "should be pure" is the
*unenforced* gate shape (`spine/GATES.md`):

```sh
grep -rnwE "(game|workspace|plugin|shared|Instance|Enum|task|Random|DateTime|tick|time|elapsedTime|wait|delay|spawn|os)" <core>
grep -rnE "math\.random" <core>
```

**Read grep's exit code, all three values:** 0 is a hit and reds the gate, 1 is clean, and 2 — a
mistyped path, an unreadable file — is NOT-RUN and reds it too. A wrapper that only negates the
result reports a missing folder as clean. **Give the sweep its positive control** — plant a
`game:GetService` in a core file, watch it red, restore — because a sweep that matches nothing looks
exactly like a clean tree.

**It is a tripwire, not a proof.** It matches words, so a local named `delay` or a string containing
"game" reds it, and a Roblox type it does not list (`Vector3`, `TweenInfo`) passes it. The foundation
iteration should replace it with a lint or typecheck of the core against a standard library that has
no Roblox globals, so an unknown global reds and a local does not. UNVERIFIED which tool does that
best.

**Open on the foundation iteration:** how core modules require each other in both runtimes. Whether
Lune and Roblox resolve one require style the same way is UNVERIFIED; settle it from each runtime's
official documentation, then add `script` to the sweep if the answer lets the core avoid it.

## An incremental's economy starts from the engine

**An incremental game's economy starts from the incremental-sandbox engine**
(`git@github.com-cdwd:ChromeDomeWebDesigns/incremental-sandbox.git`): a pure Luau core that plays an
economy described as data forward under Lune, and reports its pacing. Read the guide in the engine
repo's handoff folder before kickoff.

- **Pin it as a git submodule at a tag**, `v1.0.0` or later. A submodule clone is empty until
  `git submodule update --init`, and the pin moves only when the game repo commits the new SHA.
- **The game runs the engine's code and never copies it.** Rojo maps the submodule's core into the
  place, and the game's own economy is a data file in the game repo. A copied module drifts from the
  one the engine's gate tests, and nothing goes red when it does.
- **An engine fix is made upstream**, in the engine repo under its own gate, then tagged and
  re-pinned here. A patch made inside the submodule is lost on the next update.

## Fully managed place

**Everything the code depends on is defined in the repository and built by `rojo build`.**

- **Remotes** are `*.model.json` files, or are created by server code from a list in a data file.
  Rojo's documentation names `RemoteEvent` as the case JSON models exist for. Verified on rojo
  7.4.4: a `RemoteEvent` defined in a `.model.json` builds into the place.
- **UI is built in code**, from data, so a review can read it and an agent can change it.
- **Meshes, terrain and lighting** are the only Studio-authored assets. They are exported as text —
  `.rbxmx` or `.model.json` — never as binary `.rbxm`, and every asset ID lives in one data file that a
  gate stage validates against the place.
- **No `$ignoreUnknownInstances`** on a folder the code reads. It is how a place comes to depend on
  something git has never seen.

## What integration drives

| Surface | Driven by | Reports |
|---|---|---|
| **Studio playtest** | Roblox Studio's built-in MCP server, enabled from Assistant's menu: Manage MCP Servers → Enable Studio as MCP server. Its tools include `execute_luau`, `start_stop_play`, `get_studio_state`, `get_console_output` and `screen_capture` | Per-criterion pass/fail plus the console and a `screen_capture`. Verified on macOS, by the steps below |
| **Engine checks without Studio** | Open Cloud Luau Execution against a dedicated **test place**, from the pre-launch iteration on | green / red / NOT-RUN with arm counts. UNVERIFIED |
| **The deploy** | A real client on the published place, exercising data save and load, and a purchase in a test place | Its own result, never folded into the gate |

**Integration is the sole owner of Studio and of the MCP session.** Every MCP tool call names a
Studio instance; two agents in one Studio produce readings whose owner cannot be determined.
**Source:** create.roblox.com/docs/studio/mcp.

**Driving Studio** (verified on macOS):

- **The MCP tools appear only while Studio runs with a place open.** Before then the client sees no
  Studio tools, which reads like a server that is not enabled. Build the place into the scratch
  directory, launch Studio on it (`open -a RobloxStudio <file>`), then `list_roblox_studios` and
  `open_place` with that file.
- **Drive a scratch build only**, never a place someone else works in, and never publish.
  `execute_luau` and `save_place` write into whatever place is open; a scratch build is rebuilt from
  git, and anyone's working copy is not.
- **`close_place` waits on Studio's save prompt**, which no MCP tool answers, so the call hangs.
  `save_place` the scratch copy first, then close.
- **No MCP tool quits Studio**, and an idle Studio keeps its memory and CPU, which contends with every
  lane. After `close_place`, run `osascript -e 'quit app "RobloxStudio"'`, confirm with
  `pgrep -l RobloxStudio`, then delete the scratch place by name.

**The playtest place reads the test data store, never production.** Roblox's data-store guide says not
to enable Studio access to API services on a live experience, and to use a separate test version
instead.

## Lane rules

- **One Studio, one MCP session, one playtest at a time.** All three are stateful.
- **One `rojo serve` per port**, and one sync session per Studio. What two sync servers into one
  Studio do is UNVERIFIED; do not find out on the gate's time.
- **Lune core tests bind nothing and are cheap** — they still go through the lane wrapper with
  everything else, because the lane is CPU, not ports.
- **Open Cloud runs execute against one shared test place**; they go through the lane wrapper so two
  agents do not run against it at once.

## Release reality

**Say out loud which of these you have; they are routinely conflated:**

| Claim | What it actually requires |
|---|---|
| "The core is correct" | The Lune suite green with its arm counts |
| "It builds" | `rojo build` green — says nothing about whether it runs |
| "It runs" | The built place playtested in Studio with a clean console |
| "Saves work" | A playtest against the **test** data store: write, leave, rejoin, read back |
| "Purchases work" | A developer-product purchase in a test place granted through `ProcessReceipt`, and a pass owned before joining recognised on join |
| "It is live" | The published place, joined from a real client |

## Before launch — from the official docs, not yet paid for

**These are not traps yet**: the official docs state each one plainly, and none has been driven on a
live place. Each is checked before a release, with the evidence beside it. One that costs an hour
graduates to `RULES.md` with its mechanism.

- [ ] **Developer products are granted only in `MarketplaceService.ProcessReceipt`**, never from
      `PromptProductPurchaseFinished`, whose firing does not mean the player paid. Grant, make it
      durable, then return `PurchaseGranted`; `NotProcessedYet` makes Roblox try again when the player
      next joins. A receipt delivered twice grants once — pinned by a test.
      *create.roblox.com/docs/production/monetization/developer-products*
- [ ] **Passes are checked on join**, because a pass bought outside the game arrives already owned.
      Permanent grants read `GetPassOwnershipAsync(...).Owned`; `UserOwnsGamePassAsync` answers yes
      during a free trial. *create.roblox.com/docs/production/monetization/passes*
- [ ] **Every `UpdateAsync` callback returns a value on every path.** Returning nil cancels the write
      without an error, and the callback cannot yield. *create.roblox.com/docs/cloud-services/data-stores*
- [ ] **Playtests use a separate test experience.** Studio access to API services is never enabled on
      the live one, and the data-store name comes from one config value per environment.
      *create.roblox.com/docs/cloud-services/data-stores*
- [ ] **Every formula lives once, in the core**, and the client only displays the server's result —
      `spine/RULES.md`, *share an artifact when both consumers need the same answer*.
