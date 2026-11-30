# Changelog

## Unreleased

- The update check costs a frame almost nothing once it is done: whether the release it found is newer than yours
  is worked out once, when it is read or found, not every frame, and whether you are in game is asked only while
  there is something to say (about 2 microseconds less a frame, in each of the suite's addons).

## 1.2.0 (2026-11-29)

- On Windower, `//xk on` and `//xk off` are kept for all characters, and also when typed before you log in (on the
  character list or in the character creator, where xikeys matters most): they were kept for the character alone, and
  not at all before logging in.
- The update check and `/xk report` point at the suite's new home on GitHub, github.com/xirefined/xikeys.
- `/xk report` lists only the suite's current DLL names.
- On Windower, the game's menu is found only where the pattern for it is in the game's code exactly once: after a game
  update that leaves it unclear, the keys stay as the game has them instead of reading the wrong place.
- For contributors: Windower's DLL uses the suite's shared search (`dll/xi_find.h`, from xihdui); GitHub's checks build
  it with MinGW, and warnings are errors there and in `dll/build.sh`.
- For contributors: releases are their own step (`tools/release.sh release`); between them the version has a fourth
  number, raised by each change (`python tools/version.py next`). See CONTRIBUTING.md.
- For contributors: the README follows the suite's layout, with the shared load block.
- Loaded before the game had finished starting (from a loader's start-up script), xikeys now finds the game's menus
  once they are there, instead of staying off until reloaded.
- Windower: if the game's window loses focus while the top row's + or 5 is down, the keypad's key is let go as soon as
  Windows has the key up, instead of staying held until the key is pressed again.

## 1.1.0 (2026-11-29)

- A Windower 4 build (`xikeys-<version>-windower.zip`, `//xk`): the same keys in the same places. Windower's Lua cannot read
  the game's memory, so it brings a small DLL for the menu's name; the keypad's keys are held with Windower's `setkey`.
  No update check there; `//xk report` writes `data\report.txt`.
- `/xk status`: what it sees (the menu, the + key, the presses), in the chat.
- The logic is shared by both builds (`xk_app.lua`, `xikeys_core.lua`, plain Lua 5.1); each loader has a thin entry and host.

## 1.0.2 (2026-11-25)

- `update` says why a check failed (no connection, timed out), not "none published", and switched on it checks the same session.
- `report` lists xikeys.

## 1.0.1 (2026-11-24)

- On keyboards whose + is a digit's key with Shift (Swiss, Hungarian), the digit alone no longer counts as +.

## 1.0.0 (2026-11-24)

- The top row's + (=) counts as the numeric keypad's in menus (sort, options, the character list's Manage Settings) and on
  the character creator's name screen (a random name); its 5 changes the creator's view. Not while typing, nor with no menu
  open. `/xk on` and `off`.
