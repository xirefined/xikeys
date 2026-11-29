# Changelog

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
