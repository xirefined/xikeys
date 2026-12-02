# xikeys: technical details

How it works, and how to build and release it. For installing and using xikeys, see the [README](README.md).

## Map

### Contents

- [How it works](#how-it-works) says what counts as the keypad's key, where, and how each loader presses it.
- [Checked in game](#checked-in-game) lists what was tested in game on each loader, and what was not.
- [Build and install from source](#build-and-install-from-source) gives the install commands and the tests.
- [Release](#release) says how the zips are packed and how a release is made on GitHub.

### Codemap

| File | Loader | What |
|---|---|---|
| `addon/xikeys/xikeys_core.lua` | both | what counts where, the keyboard's + (no game in it, so it is tested) |
| `addon/xikeys/xk_app.lua` | both | the menu read from memory, each frame's look, the presses, the commands, the report's lines |
| `addon/xikeys/xikeys.lua`, `xk_host_ashita.lua` | Ashita | its events and settings; memory through `ashita.memory`, the layout through ffi |
| `addon/xikeys/xiupdate.lua`, `xireport.lua` | Ashita | the suite's update check and bug report |
| `windower/xikeys/xikeys.lua`, `xk_host_windower.lua` | Windower | its events, `config` settings (`data\settings.xml`), `setkey` |
| `windower/xikeys/xk_cdef.lua`, `dll/` | Windower | the DLL and its exports' declarations; `dll/xi_find.h` is the suite's search |
| `windower/MANIFEST` | Windower | the files in Windower's zip and install, its DLL among them |
| `dll/build.sh` | Windower | builds the DLL and `build/test_wmodule.exe` |
| `dll/xi_chain.c` | | the suite's hook chain, kept in step with the others; xikeys hooks nothing and does not build it |
| `tests/` | | the tests, listed in [Build and install from source](#build-and-install-from-source) |
| `tools/install.ps1` | | checks, tests and installs for Ashita, Windower or both |
| `tools/xiver.py`, `changes/`, `tools/release.sh` | | the version and changelog (a release gathers `changes/`), the zips |
| `tools/ci.sh` | | the checks GitHub runs, none needing the game |
| `.github/workflows/` | | `checks.yml` on every push and pull request; `prepare-release.yml` and `release.yml` make a release |

Windower's Lua cannot read the game's memory, so on Windower a small DLL does. `dll/xikeys.c` holds the pattern
search, a read, Windows' `VkKeyScanEx` and `MapVirtualKeyEx` in the game window's layout, `GetAsyncKeyState` and
`GetForegroundWindow`. The search is the suite's own
(`dll/xi_find.h`, xihdui's, described in its `docs/PROTOCOL.md`). It looks only through the game's code, and takes a
pattern only when it is there exactly once, as the menu's is. The DLL is a Lua C module (`dll/windower/lua_module.c`,
ximap's module), loaded with `package.loadlib`. It is linked against Windower's `LuaCore.dll` through an import library
made from `dll/windower/luacore.def` at build time, so nothing of Windower's is in the repository. Its one caller binds
each export from its declaration in `xk_cdef.lua`. Ashita's build has no DLL.

### Invariants

- **Invariant:** one rule decides on both loaders. `core.wanted` in `xikeys_core.lua` says which keypad keys should be
  down. Ashita applies it to the keyboard's state (`core.apply`), and Windower presses and lets go by it.
- **Invariant:** the key pressed is never changed, and nothing is pressed for you. The keypad's key is down only while
  the top row's key is down where it counts. On Windower it is let go as soon as that stops, on an error, and at unload.
- **Invariant:** the files both loaders share are plain Lua 5.1, since Windower's Lua has no ffi and no LuaJIT. They
  hold nothing of either loader's; each loader's host file answers for it. `tests/lua51_check.lua` reads every file
  `windower/MANIFEST` lists for what only LuaJIT takes.
- **Invariant:** the game's menu is found by its pattern (`app.MENU_PATTERN` in `xk_app.lua`), never by an address.
  While it is not found, nothing counts and the keys are the game's.
- **Invariant:** the suite's files are changed only in xihdui, whose `tools/suite.py` copies them here. They are
  `dll/xi_chain.c`, `dll/xi_find.h`, `addon/xikeys/xiupdate.lua`, `addon/xikeys/xireport.lua`,
  `tests/lua51_check.lua`, `tests/test_xireport.lua`, `tools/xiver.py`, `tools/test_xiver.py` and the three workflows.

## How it works

The game reads the keyboard's state through DirectInput: 256 bytes, one a key, the top bit set while it is down. Ashita
hands that state to addons as the game asks for it (`key_state`). While the top row's + or 5 is down, and counts (below),
xikeys sets the keypad's + (0x4E) or 5 (0x4C) down in it too. The key pressed is left as it is.

Windower 4 hands addons no such state, only the keys as events (`keyboard`, by DirectInput's numbers). There xikeys
keeps the keys it follows from those events, and holds the keypad's key down with Windower's own `setkey numpad+ down`
(`numpad5`) while the same rule says it counts, and `up` as soon as it no longer does: the key let go, the menu closed, a
line typed, `//xk off`, the addon unloaded. The rule is the same function on both (`core.wanted`).

What counts (`xikeys_core.lua`, tested without the game) follows two things, looked at each frame:

- the menu the game has open, by its name in memory (`menu    inventor`), found with the pattern other addons use
- whether a line is being typed (Ashita: `IsInputOpen`, 17 in chat, 33 on the creator's name screen; Windower: `get_info().chat_open`)

| Menu | Typing | + | 5 |
|---|---|---|---|
| none | | no | no |
| any | no | yes | in the creator (`chmkrace`, `chmkface`, `chmkhair`, `chmksize`, `chmkjobs`) |
| `chmkname` (the creator's name) | yes | yes | no: the game does not change the view there (measured: 0 of 10 presses of the keypad's own) |
| any other | yes | no | no |

A text box that is not the game's has the keys, and nothing counts, whatever the menu (the creator's name screen too).
On Ashita that is any ImGui text field (`imgui.GetIO().WantTextInput`, read in `d3d_present`): another addon's settings
field or command box, which the game's `IsInputOpen` does not see. On Windower no such flag is known: its console
(Insert) is not seen as typing, so = typed there with a menu open behind it may press the keypad's + for the game (not
checked in game).

Names seen: `loby2win` the title screen, `dbnamese` the character list, `menuwind` the command menu, `inventor` items,
`inline` the chat line, `logwindo` the log.

The top row's + is found by the keyboard's layout (`VkKeyScanEx` and `MapVirtualKeyEx`, a scan code, which is
DirectInput's number); the US layout's if that fails. Windows keeps a layout for each thread, and neither loader runs
xikeys on the game window's thread (Ashita's load runs on a thread of its own, Windower's Lua on another), so the layout
read is the game window's (`GetKeyboardLayout` of its thread). It is read as xikeys loads, then looked at again every
120 frames (about 2 s): another one picked in game (Alt+Shift) is followed.

If the pattern is not found, nothing counts and the keys are the game's. It is looked for again about every 2 s
(120 frames) until it is found: a loader's start-up script can load xikeys before the game has unpacked its code. A game
update that changes the code around it leaves it not found for good.

On Windower a key-up can go missing: a key let go while the game's window has no focus never reaches the `keyboard`
event, which would leave the keypad's key held. Each frame, two signs of one are looked at, through the DLL:

- the window in front is not the game's (`GetForegroundWindow`): every key xikeys has as down counts as up;
- Windows has had a key up for two frames running (`GetAsyncKeyState`): that key counts as up.

Either could be blind to the game, and a blind one would cut every press short (`GetAsyncKeyState` saw no key in game
on Ashita, in another addon of the suite; on Windower it is not measured). So each is trusted only once it has seen
the game: the window, once the game's has been in front since loading; a key's state, once Windows has had that key
down during the press. A blind call is never trusted, and the other still catches a lost key-up. `//xk report` says
what each has seen (`Windows saw N presses down; the game's window seen in front: true`).

## Checked in game

On the test server, 2026-11-29 (1.1.0.2), with the whole suite loaded in the load block's order and other addons beside
it.

**Ashita**, driven by a test addon pressing keys:

- In every menu of the Commands list (18), the top row's = does what the keypad's + does (Sort in Items, the item list
  in Equipment, nothing in the others), and the top row's 5 changes nothing.
- `/xk off`: = does nothing. Held 2.5 s: one press, Sort once. The chat line open: typing, nothing pressed.
- Reloaded, unloaded and loaded, every other mod of the suite reloaded, all unloaded and loaded in either order: Sort
  opens each time (and without xikeys it does not).
- 20 minutes, 438 presses: Sort opened every time; xikeys's Lua memory stayed at 3.0 MB.
- Frame time over 15 s, loaded and not: 149.2 and 149.4 fps, median 6.05 and 6.03 ms (the same, within noise).

**Windower**: its DLL loads, the menus' names are read (`menuwind`, `inventor`, `prty1`, `link5`, `statcom2`), `//xk
off` and `on` are kept in `data\settings.xml` (for all characters: `config.save(s, 'all')`, since Windower's
`config.save(s)` saves for the character logged in and nothing before you log in; checked on the character list too,
2026-11-30), and reloads (its own, and the suite's others') leave it working with no
errors and no key held. Windower's `keyboard` event does not hear keys pressed with `setkey`, so a test cannot press
the top row's = there: that was checked by hand on 1.1.0 (= in the item list opens Sort, and the keypad's + is let go
after). That was before the lost key-up check came in (1.1.0.2), and no real = has been pressed on Windower since: a
held = and quick presses with the frame rate uncapped are not checked there. Not checked on Windower in game either:
the creator's 5 and name screen, typing, a layout whose + needs Shift, and a key-up lost to a focus change (the
stand-in test covers them).

**Not checked on either loader:** a layout other than US, two layouts with the game's window on another than the one
Windows starts programs with, and a layout switched in game (the stand-in test covers the switch on Windower).

## Build and install from source

```
.\tools\install.ps1 [-Ashita <ashita folder>]        (with XIKEYS_WINDOWER set: Windower's too)
.\tools\install.ps1 -AshitaOnly                      (Ashita only)
.\tools\install.ps1 -Windower <Windower folder>      (Windower only; add -Ashita for both)
```

Checks the Lua (LuaJIT, in WSL), runs the tests and copies it to `addons\xikeys`. The folders default to
`XIKEYS_ASHITA` and `XIKEYS_WINDOWER`, from the environment or from `local.env` beside the README (not committed), a
line each: `XIKEYS_ASHITA=<folder>`, `XIKEYS_WINDOWER=<folder>`. With `XIKEYS_WINDOWER` set, a plain run installs both
loaders. Install both from one run, never two: the version comes from git, and a commit between two runs names the
second's files with another. One run takes the version once, and builds and checks everything before it copies
anything. For Windower it first builds the DLL in WSL with MinGW (`dll/build.sh`, into `build\`), runs
it through Windower's own Lua outside the game (`build\test_wmodule.exe` with `tests\test_wmodule.lua`, when the folder
has `plugins\LuaCore.dll`), then copies the files `windower\MANIFEST` lists. The DLL is copied first, before any file of
either loader: a running Windower keeps a loaded one open, so a copy that fails stops the run with nothing installed.
The DLL builds to the same bytes from the same source (no build time in it, a fixed image base), so one of the same
version already there is the same file, and is left alone. The version it installs is this checkout's build
(`tools\xiver.py build`: the release, or between releases the release and a fourth number from git, 1.2.0.7): the DLL
is named with it and it is written into the copies installed, never into the repo's files.

| Test | What |
|---|---|
| `tests/test_core.lua` | what counts where, the keyboard's + |
| `tests/test_addon.lua` | Ashita's entry on a stand-in Ashita: the keyboard's state, typing, the commands, and the messages short (one line at load, the status at most 6 lines, the rest in `status all`, help one line) |
| `tests/test_windower.lua` | Windower's entry on a stand-in Windower and DLL: `setkey` pressed and let go, a lost key-up, every command and its messages (as Ashita's), the settings, no DLL |
| `tests/lua51_check.lua` | Windower's files: plain Lua 5.1 |
| `tests/test_xireport.lua` | the suite's bug report (a shared file) |
| `tools/test_xiver.py` | the version tool (a shared file): build numbers, the release made in the files, what may be packed, a pull request's rules (Python 3, git) |
| `tests/test_wmodule.lua` | the DLL in Windower's own Lua (Windows, with Windower) |

`bash tests/run.sh` runs the Lua tests; `bash tools/ci.sh` runs them, builds the DLL (warnings are errors) and refuses
files that must not be shared (that check needs git: where git can't read the checkout, a worktree made on Windows
run from WSL, it says it skipped, and on GitHub that fails). GitHub runs `tools/ci.sh`, `tools/test_xiver.py` and `python3 tools/xiver.py check` on
every push and pull request (`.github/workflows/checks.yml`), and `tools/xiver.py pr` on a pull request: it may not
set a version or edit CHANGELOG.md.

## Release

How versions and releases work: [CONTRIBUTING.md](https://github.com/xirefined/xikeys/blob/main/CONTRIBUTING.md#releases).
A release is made on GitHub (Actions, "prepare release": `.github/workflows/prepare-release.yml`); `tools/xiver.py`
(the same file in every xirefined repo) does the version and the changelog: `current`, `build`, `pending`, `release X`
(the `changes/` files gathered into CHANGELOG.md as `## X (date)`, X set in both entries), `check`.

```
bash tools/release.sh
```

packs two zips in `build/release/`: `xikeys-<version>.zip` (Ashita's: `addons/xikeys/`, the addon, `LICENSE`, the
documents) and `xikeys-<version>-windower.zip` (Windower's: the files `windower/MANIFEST` lists, its DLL among them,
and the same documents), after the checks. It packs only a release as made (`tools/xiver.py packable`: nothing waiting
in `changes/`, the changelog's newest section this version's).

"prepare release" runs it on the release it makes, then pushes the commit `X: release` and its tag `vX`;
`.github/workflows/release.yml` (the same file in every xirefined repo) runs it again from the tag on GitHub's Ubuntu
runner, checks every zip is that version's, writes `SHA256SUMS.txt`, and creates the release "xikeys X", its notes the
`## X (date)` section of CHANGELOG.md and the SHA-256s, with the zips and `SHA256SUMS.txt` attached. It is marked a
pre-release while the workflow's `PRERELEASE` is `'true'`.
