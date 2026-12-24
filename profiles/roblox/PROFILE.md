# Profile — Roblox

**For:** a Roblox experience built in Luau, synced with Rojo, with every instance the code depends on
defined in the repository. Game rules live in a pure Luau core that runs and is tested outside Roblox;
Roblox code is a thin layer over it.

Read `RULES.md` beside it for the traps.

**This profile is thin and says so.** One project has driven it end to end. Each claim below is
marked **verified** (run, with a planted red where it is a gate stage) or **UNVERIFIED** (taken from
official documentation, or seen once and not re-driven). Studio, its MCP server and the asset tools
change under it; re-drive a verified claim before leaning on it after a Studio update.

---

## Sources

**The strict rule is for engineering — code, APIs, platform behaviour.** For market, game-design and
player-behaviour evidence, community sources — DevForum design threads, developer postmortems,
devlogs, analytics sites, game wikis — are real input: label each by its source type and weigh it,
never discard it. **A timed session played in a live game** is first-hand evidence the written
sources lack. Roblox draws the game on one canvas, so a computer-use driver needs full-screen
control, and steering a character from screenshots is unreliable; drive the game's own UI where it
has one. Never spend currency from the account.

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
~/.rokit/bin/luau-lsp analyze --platform roblox --sourcemap sourcemap.json --definitions @roblox=<globalTypes.None.d.luau> src
~/.rokit/bin/luau-lsp analyze --platform standard <core>
~/.rokit/bin/lune run test
~/.rokit/bin/selene src && ~/.rokit/bin/stylua --check src
jq empty default.project.json && ~/.rokit/bin/rojo build default.project.json -o <scratch>/game.rbxl
```

| Stage | Command | Status |
|---|---|---|
| **Install** | `rokit install` — every tool the gate runs, pinned in `rokit.toml` | UNVERIFIED |
| **Typecheck** | `luau-lsp analyze --platform roblox` against a Rojo sourcemap and the Roblox definitions (pinned, fetched and checksummed by the install stage); `--platform standard` over the core with no Roblox definitions; `--!strict` on every first-party file and `"languageMode": "strict"` in `.luaurc` | luau-lsp 1.70.1 verified red on a string assigned to a `number` local, in both analyzes. Reds on a non-zero exit **or** an `[ERROR]` line (`RULES.md`) |
| **Test** | `lune run` on the pure core, through a runner the project writes: each spec in its own child under a time limit, ending in one result line with files, passed, failed, skipped and total | verified red on a failing arm, a spec that cannot load, zero arms and a child past its limit. No community test framework was needed |
| **Lint** | `selene` (selene **0.28.0 or later**) and `stylua --check`, over every first-party folder, from the repo root | stylua 0.20.0 verified red on an unformatted file; selene 0.33.0 verified red on an unused local |
| **Build** | `jq empty` on the project file, then `rojo build` to a scratch path, never the repo | rojo 7.4.4 verified red on a malformed project file. rojo 7.7.1 alone accepts a file missing a comma, and the `jq empty` step reds it (verified) |
| **Core boundary** | selene with a `luau` standard library and the standard analyze over the core, plus a sweep for Roblox globals (below) | verified: a planted `game:GetService` in the core reds selene and the sweep together. The sweep verified with BSD grep 2.6.0 and ugrep 7.8.4 |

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
"game" reds it, and a Roblox type it does not list (`Vector3`, `TweenInfo`) passes it. **The proof is
selene with a config whose `std` is `luau`, and `luau-lsp analyze --platform standard`, over the
core:** an unknown global reds both, and a local named `delay` reds neither (verified). Keep the
sweep beside them as the cheap tripwire. Where the owner edits a data file in the core by hand, blank
its string literals before sweeping, so a display name containing a swept word passes.

**Requires resolve the same in both runtimes through a mirrored tree** (verified in Lune and Studio).
Core modules require each other by relative path. The project file mirrors the repository's folders
under one service, so a relative path lands on the same module in both runtimes; Roblox-only code
requires by instance path, which luau-lsp types through the sourcemap. A `.luaurc` alias does not
resolve in a place. The core never needs `script`, so it is in the sweep.

## An incremental's economy starts from the engine

**An incremental game's economy starts from the roblox-incremental-engine**
(`git@github.com-cdwd:ChromeDomeWebDesigns/roblox-incremental-engine.git`): a pure Luau core that plays an
economy described as data forward under Lune, and reports its pacing. Read the guide in the engine
repo's handoff folder before kickoff.

- **Pin it as a git submodule at a tag**, `v1.0.0` or later. A submodule clone is empty until
  `git submodule update --init`, and the pin moves only when the game repo commits the new SHA.
- **The game runs the engine's code and never copies it.** Rojo maps the submodule's core into the
  place, and the game's own economy is a data file in the game repo. A copied module drifts from the
  one the engine's gate tests, and nothing goes red when it does.
- **An engine fix is made upstream**, in the engine repo under its own gate, then tagged and
  re-pinned here. A patch made inside the submodule is lost on the next update.
- **The gate's install stage checks the pin**: the submodule is checked out at a release tag that the
  engine's remote holds at that commit, with the clone's `origin` equal to `.gitmodules`' URL.
- **Never `git submodule deinit` inside a worktree.** The submodule's config is shared with the main
  checkout, which loses its engine, and the next gate reds at install.
- **Balance comes from the simulation, not from feel.** A purchase line's price is one geometric
  curve whose knobs are its first price, ratio and cap; a pacing change moves a knob, re-runs the
  simulation and reports the measured before and after. A recorded run by a real player confirms the
  simulation; it does not replace it. The engine's simulation has predicted a real player's run
  closely enough to price from (verified once).

## Fully managed place

**Everything the code depends on is defined in the repository and built by `rojo build`.**

- **Remotes** are `*.model.json` files, or are created by server code from a list in a data file.
  Rojo's documentation names `RemoteEvent` as the case JSON models exist for. Verified on rojo
  7.4.4: a `RemoteEvent` defined in a `.model.json` builds into the place.
- **UI is built in code**, from data, so a review can read it and an agent can change it.
- **Meshes, textures, sounds, terrain and lighting** are the only assets made outside the code.
  Uploaded ones are referenced by asset id from data files; anything else is committed as text —
  `.rbxmx` or `.model.json` — never as binary `.rbxm`, stripped of scripts. Every asset id lives in a
  data file. No gate stage can validate an id against Roblox; integration sees a bad one as a boot
  warning, so the loader must warn by name.
- **No `$ignoreUnknownInstances`** on a folder the code reads. It is how a place comes to depend on
  something git has never seen.

## Making assets

**The world and its UI are generated in code from data; the owner picks and judges** (`spine/ROLES.md`,
*the owner directs and picks*). The pipelines below work from Studio's MCP server. Each was driven
in one project; the generative tools are Roblox-side services and can fail for reasons outside the
repo.

- **Meshes: `generate_mesh`** (text to a stylized mesh) returns a Model holding one MeshPart with a
  `MeshId` and a `TextureID`. It sometimes misses the prompt; regenerate rather than repair.
  **Recolour a mesh** by clearing `TextureID` and setting `Color` and `Material`, so one mesh serves
  every palette. Upload it to the owner's account and reference it by asset id.
- **Load meshes at boot, by id, with `AssetService:CreateMeshPartAsync`**, each in a `pcall`, **all
  at once** rather than one after another, under **one time limit** after which the missing ones are
  skipped by name. **Hold character spawning until the world exists** (`Players.CharacterAutoLoads`
  off until the build returns, then load everyone already present): a character that spawns first
  has nothing to stand on. Release the hold on every path, a failed boot included,
  and pin that: a hold released only on success turns one bad data row into a server nobody can
  spawn in. Nothing loads a model at runtime by `InsertService` or `GetObjects`.
- **Textures:** `generate_material` and Studio's Material Generator have failed on the owner's
  account (UNVERIFIED whether they work now). Drawing seamless tiles in a script (Python with PIL)
  and uploading them with the MCP's `upload_image` works. **`upload_image` takes an http(s) URL
  only**: serve the folder read-only from a local HTTP server for the upload, then stop it. A file
  path fails. Serve on `http://localhost:<port>`, verified; `127.0.0.1` is UNVERIFIED and
  was refused in one session, so try it only as a fallback before debugging anything else. It returns Image asset ids.
- **Toolbox models:** see `RULES.md`, *a toolbox "cube3D" model is a script*.

## Sound

- **Upload sound effects through the MCP's `open_cloud_invoke`**: `POST /assets/v1/assets`,
  multipart, `assetType` Audio, the creator the owner's user id; then read the returned operation
  until it is done. **It needs a published place open in Studio**: a local place carries no asset
  scopes, and the upload is refused. The upload limit met was 2,000 per 30 days with ID
  verification and 100 without (UNVERIFIED against the docs; check before planning a batch).
- **Studio reads a local file only from a folder granted** in the Start Page → MCP → Permissions →
  Local File Access list. A path outside it fails as if the file were missing.
- **A licensed sound pack stays out of a public repository**: a single-user licence forbids
  redistributing the files. Commit the asset ids, never the sources.
- **Music is Roblox's licensed library**, referenced by asset id, with nothing to upload.
- **Play through the Audio API**: an `AudioPlayer` wired to one `AudioFader` per bus (music,
  effects), each fader wired to one `AudioDeviceOutput`, so a settings slider is one fader's volume.
  Cap the voices playing at once and reserve some for the sounds that must never drop.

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

- **A sub-agent may have no Studio tools.** The spine's `builder`, `builder-light` and
  `integration-engineer` definitions name no MCP tools, so an agent staffed as one cannot drive
  Studio and may improvise its own client for the MCP server. Add the Studio MCP tools to
  integration's definition, or staff Studio work as an agent type that can load them.
- **Launch Studio with `open -a /Applications/RobloxStudio.app <file>`** and note its pid with
  `pgrep -n RobloxStudio`. A bare `open -a RobloxStudio` with no file starts a stub that exits at
  once; a Studio binary started straight from a shell call dies when the call returns; `open -a` may
  first run the installer to update Studio, so take the pid again once that exits.
- **The MCP tools appear only while Studio runs with a place open.** Before then the client sees no
  Studio tools, which reads like a server that is not enabled. Build the place into the scratch
  directory, launch Studio on it (`open -a /Applications/RobloxStudio.app <file>`), then `list_roblox_studios` and
  `open_place` with that file.
- **Drive a scratch build only**, never a place someone else works in, and never publish.
  `execute_luau` and `save_place` write into whatever place is open; a scratch build is rebuilt from
  git, and anyone's working copy is not.
- **A Studio instance id changes whenever a place closes or opens.** Re-list Studios before a call
  that names one; a stale id fails or reaches the wrong place.
- **`execute_luau` freezes Studio until the code yields.** Build a large world in chunks, parenting
  each chunk before a `task.wait()`.
- **In Edit, `execute_luau`'s `require` returns the cached module**, so a module changed on disk
  reads as its old self. Test a changed module in Play, which loads fresh.
- **Rojo overwrites Studio edits.** While Rojo is connected, an edit in Studio's Edit DataModel is
  overwritten, or with two-way sync carried back into the repository. Code lives in the repository;
  Studio is read and played, never edited. `execute_luau` in Edit is for reads; run-time probes go in
  Play, which Stop discards. Keep two-way sync off.
- **Data stores through the MCP need the experience's data-store write scopes.** Without them a
  write from `execute_luau` fails with `Access forbidden` even with Studio API access on. Read the
  MCP's permissions before blaming the code.
- **`close_place` waits on Studio's save prompt**, which no MCP tool answers, so the call hangs.
  `save_place` the scratch copy first, then close.
- **No MCP tool quits Studio**, and an idle Studio keeps its memory and CPU, which contends with every
  lane. **Quit only a Studio you launched.** After `close_place`, quit it by its noted pid (`kill`,
  then `kill -9` if it ignores that) and confirm with `pgrep -l RobloxStudio`; `osascript -e 'quit
  app "RobloxStudio"'` targets every Studio by name and is safe only when yours is the only one. Then
  delete the scratch place by name.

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
| "Saves work" | A playtest against the **test** data store: write, leave, rejoin, read back. **A Rojo-built local place has no experience**, so its data store fails; a save library that falls back to an in-memory mock then passes a leave and rejoin without touching any store. Reach the real test store by opening the published test place and syncing the build into it with Rojo |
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
