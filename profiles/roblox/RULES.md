# Roblox traps

**Rule, mechanism, how to apply.** Every one of these fails silently or reports a convincing wrong
answer. Each platform claim is confirmed on an official page, cited under **Source**; where the
mechanism is general engineering rather than platform behaviour, the entry says so; where it is
Studio behaviour seen while driving it and not documented, the entry says **Observed**, and a Studio
update can change it.

**Thin, and honest about it.** Platform rules the official docs already state plainly
are not traps until they cost an hour; they live in `PROFILE.md`'s pre-launch checklist.

---

## Every remote argument is hostile, and NaN passes every comparison

A remote handler receives whatever the client chooses to send. A negative amount turns a charge into a
payment. NaN compares false against everything, so `if cost > balance then return end` lets it
through, and the balance that NaN touches is saved as NaN and stays that way. Nothing errors.

**How to apply.** One validation layer in front of every handler: check `typeof`, reject NaN and
infinities, check range and integrality, and drop the request on any failure. The client sends
*intent* — "buy upgrade 3" — never amounts, prices or results; the server computes those from the core.
Pin the layer with NaN, negative, huge and wrong-type fixtures.

**Source:** create.roblox.com/docs/scripting/security/security-tactics ("Assume every piece of data
sent from the client has been manipulated"). NaN and negative-amount behaviour is IEEE-754 arithmetic,
not platform behaviour.

## A remote can arrive before the player's data has loaded

Loading saved data yields, and a client can fire a remote the moment it starts. A handler that reads
player data before the load finishes reads nothing — and one that writes creates state the load then
overwrites. *General engineering:* an async load with no readiness gate.

**How to apply.** Every handler waits on, or refuses before, a per-player ready signal set when the
load completes. The client waits for the server to say the player is ready before it sends anything.

## A connection made after an event has fired never sees it

`Players.PlayerAdded` fires for players who join after the connection is made; a player already in the
server when the script connects is never processed. The same holds for `CharacterAdded` and a
character that already exists. *General engineering;* Roblox's own samples handle it.

**How to apply.** Connect, then process everyone already present — `Players:GetPlayers()`, and
`player.Character` if it exists. Give each lifecycle event **one** owner that other modules register
with, and initialise that owner last so every registration exists before the first player is
processed.

**Source:** the `GetPlayers` samples on create.roblox.com/docs/reference/engine/classes/Players.

## A number is a double, so an incremental runs out of integers

Luau numbers are 64-bit floats with about 15 significant digits. Past that, adding a small amount to a
large balance changes nothing, and nothing errors — the incremental genre exists to cross that line.
The docs state the precision; what they do not say is the cost of finding out late. Changing how a
balance is stored after saves have shipped is a data migration on every player's save, run on live
data, with no way to take it back.

**How to apply.** Decide the big-number representation — and how it is saved — **before the first save
ships**, in the core, with tests at and beyond the precision limit. Formatting for display is a
separate concern from storage, and solving one does not solve the other.

**Source:** create.roblox.com/docs/luau/numbers.

## An instance that lives only in Studio does not exist for anyone else

Git cannot diff it, `rojo build` does not produce it, an agent cannot read it, and a review cannot see
it. A place that depends on one builds green and fails when it runs. A fix made inside a binary `.rbxm`
is unreviewable for the same reason.

**How to apply.** The fully managed place in `PROFILE.md`. No `$ignoreUnknownInstances` on a folder
the code reads; Studio-authored assets exported as text.

## A Rojo sourcemap leaves out everything that is not a script

`rojo sourcemap` excludes non-script instances by default. A type checker reading that sourcemap
cannot see the remotes, models or UI the code reaches for. What luau-lsp then reports for them is
UNVERIFIED until it is installed and driven.

**How to apply.** Generate the sourcemap with `--include-non-scripts`. Verified on rojo 7.4.4: a
`RemoteEvent` defined in a `.model.json` appears only with the flag.

**Source:** `rojo sourcemap --help`.

## A selene older than its cached standard library cannot lint at all

selene caches a generated Roblox standard library and regenerates it on its own. Definitions generated
for a newer selene carry a `lua_versions` field, added in selene 0.28.0, which older versions refuse —
`unknown field lua_versions` — and every lint run fails before checking a line. Reproduced with selene
0.27.1. A lint stage that cannot start is easy to mistake for a stage that was skipped on purpose.

**How to apply.** Pin selene 0.28.0 or later. Drive the lint stage red with a planted violation, so a
stage that fails to start is told apart from one that found nothing.

**Source:** github.com/Kampfkarren/selene/blob/main/CHANGELOG.md (0.28.0, "Adds `lua_versions` to
standard library definitions").

## Two toolchain managers on one PATH, and a Rokit link that blames Aftman

A machine that once used Aftman keeps `~/.aftman/bin`, and an interactive shell can list it before
`~/.rokit/bin`. A bare `rojo`, `selene` or `stylua` then runs Aftman's older copy, not the pinned one —
and an old selene cannot lint at all (above). Separately, each Rokit tool is a link that resolves its
version from the nearest `rokit.toml`; run from a directory with no manifest above it, such as a
scratch directory, it fails with an error naming **Aftman** and `aftman.toml`. It reads like a broken
Aftman, not a missing manifest. Verified on macOS with zsh.

**How to apply.** By hand, always type `~/.rokit/bin/<tool>`; the gate calls every tool by that
absolute path and records each version it ran. `zsh -i -c 'command -v rojo selene stylua lune'` shows
which copy each bare name runs. Run every tool from the repo root and point it at scratch paths by
argument.

## luau-lsp analyze exits 0 when it could not load its inputs

`luau-lsp analyze` prints `[ERROR] Failed to load <sourcemap>` or `[ERROR] Failed to read definitions
file`, then typechecks without them and exits 0. A stage that reads only the exit code is green on a
typecheck that never saw the Roblox types or the instance tree.

**How to apply.** The typecheck stage reds on a non-zero exit **or** any line beginning `[ERROR]` in
that command's own output. Drive it red with a missing definitions file.

## Later rojo accepts a project file that is not JSON

rojo 7.7 parses `default.project.json` as lenient JSONC: a missing comma between two members builds
green. Every other consumer of the file rejects it.

**How to apply.** The build stage runs `jq empty <project file>` before `rojo build`, for every
project file the gate builds.

## `lune setup` rewrites `.luaurc` in the working directory

Where the install runs `lune setup`, it rewrites `.luaurc` in the current directory with its `lune` alias and two-space
indentation. A committed `.luaurc` in any other format is a dirty tree after every install.

**How to apply.** Commit `.luaurc` in the exact form `lune setup` writes, and keep a clean-tree check
after the gate's run so a drift reds.

## `TextWrapped = false` turns `TextScaled` off

Setting `TextWrapped = false` on a text object turns its `TextScaled` off, and the text falls back to
its `TextSize` — tiny on a large label. Set the other way round, `TextScaled` forces `TextWrapped`
back on. A source pin asserting `TextScaled = true` stays green over a screen of unreadable text,
because it reads the value the code wrote, not the one the engine kept. **Observed** in Studio.

**How to apply.** Never write `TextWrapped = false` on a scaled label, and pin its absence. Confirm
scaling in Play by reading `TextScaled` and `TextBounds` back from the running client.

## `screen_capture` leaves out billboards and can return a stale frame

The Studio MCP's `screen_capture` draws ScreenGuis and SurfaceGuis but not BillboardGuis — floating
labels, gain pops, ProximityPrompt billboards — so a look that depends on them reads as missing, or
as fine when it is broken. Its first frame after a camera move can predate the move. **Observed.**

**How to apply.** Judge a look from a screenshot of the real Studio window (a computer-use window
capture) and from live property reads in Play, and re-capture before calling a bug.

## A Studio capture snaps the camera back

`execute_luau` and `screen_capture` both reset `Camera.CameraType` to `Custom` when they return, so a
camera placed in one call is gone by the next. A place's lighting can also render dark for seconds
after a camera jump. **Observed.**

**How to apply.** Per view, in one `execute_luau` call, set `CameraType` to `Scriptable` and the
camera's CFrame, then wait a few seconds; then call `screen_capture` with its own camera position and
look-at point.

## Input sent through the MCP is not a player's input

`user_mouse_input` measures y from below Studio's top inset, not from the top of the window, so a
click aimed at a computed screen point lands short. Device Simulator taps do not arrive through it at
all, so a touch-only control cannot be driven. A ProximityPrompt is pressed for real by
`user_keyboard_input` of its key while in range, not by calling the trigger. **Observed.**

**How to apply.** Project a world target with `Camera:WorldToScreenPoint` and click there. A
touch-only path is a check only a person can run: hand it over with a line in `STATE.md`
(`spine/PLAYBOOK.md`, *6 — Handback*).

## A toolbox "cube3D" model is a script

The toolbox's stylized cube3D models are scripted procedural models: their parts are built by a script
at run time. Stripped of scripts, as a fully managed place requires, they render as red frames.
**Observed.**

**How to apply.** Skip them. Generate the mesh instead (`PROFILE.md`, *Making assets*).

## A weak-keyed table drops Instance keys

A table with `__mode = "k"` keyed by Instances lost its entries in Studio while the Instances still
existed, so whatever the table tracked silently stopped. **Observed.**

**How to apply.** Key Instances in a strong table and clear each entry on `Destroying` or
`DescendantRemoving`.

## The project file's `Technology` decides the lighting style

`Lighting.Technology` cannot be set from a script, and server code setting `LightingStyle` is refused
for lacking a capability. On load, Studio rewrites `LightingStyle` and `PrioritizeLightingQuality`
from the project file's `Technology`, whatever the file says for them; a lone `LightingStyle` is
ignored. Deleting the block reds nothing and loads Studio's default look. **Observed;** the
`Lighting` reference marks `Technology` deprecated and Studio-only.

**How to apply.** Set the look in the project file as `Technology` plus the two values it loads as,
then read both back in a playtest.

## A SurfaceGui's `Face` is the part's face, not the viewer's

A SurfaceGui draws on the face of its part that `Face` names. On a panel built facing the player,
that is often `Back`, and the board renders on the side nobody sees. Nothing errors.

**How to apply.** Compute each board's face where the layout is computed, carry it as data, and pin
that it points at where the player stands.

**Source:** create.roblox.com/docs/reference/engine/classes/SurfaceGui.
