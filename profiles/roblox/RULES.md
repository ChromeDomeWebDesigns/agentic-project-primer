# Roblox traps

**Rule, mechanism, how to apply.** Every one of these fails silently or reports a convincing wrong
answer. Each platform claim is confirmed on an official page, cited under **Source**; where the
mechanism is general engineering rather than platform behaviour, the entry says so.

**Young, and honest about it.** Platform rules the official docs already state plainly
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
