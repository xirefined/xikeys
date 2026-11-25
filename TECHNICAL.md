# xikeys: technical details

How it works, and how to build and release it. For installing and using xikeys, see the [README](README.md).

## How it works

The game reads the keyboard's state through DirectInput: 256 bytes, one a key, the top bit set while it is down. Ashita
hands that state to addons as the game asks for it (`key_state`). While the top row's + or 5 is down, and counts (below),
xikeys sets the keypad's + (0x4E) or 5 (0x4C) down in it too. The key pressed is left as it is.

What counts (`xikeys_core.lua`, tested without the game) follows two things, looked at each frame:

- the menu the game has open, by its name in memory (`menu    inventor`), found with the pattern other addons use
- whether a line is being typed (`IsInputOpen`: 17 in chat, 33 on the creator's name screen)

| Menu | Typing | + | 5 |
|---|---|---|---|
| none | | no | no |
| any | no | yes | in the creator (`chmkrace`, `chmkface`, `chmkhair`, `chmksize`, `chmkjobs`) |
| `chmkname` (the creator's name) | yes | yes | no: the game does not change the view there (measured: 0 of 10 presses of the keypad's own) |
| any other | yes | no | no |

Names seen: `loby2win` the title screen, `dbnamese` the character list, `menuwind` the command menu, `inventor` items,
`inline` the chat line, `logwindo` the log.

The top row's + is found by the keyboard's layout (`VkKeyScan` and `MapVirtualKey`, a scan code, which is DirectInput's
number), once as it loads; the US layout's if that fails.

If the pattern is not found (the game updated), nothing counts and the keys are the game's.

## Where it came from

It was made in xihdui (which draws those hints) and taken out before it was released there: xihdui draws, and this is keys.
There the screens were told by the text drawn; here by the menu's name, so it needs no other addon.

## Build and install from source

```
.\tools\install.ps1 [-Ashita <ashita folder>]
```

Checks the Lua (LuaJIT, in WSL), runs the tests and copies it to `addons\xikeys`. The Ashita folder defaults to
`XIKEYS_ASHITA`, from the environment or from `local.env` beside the README (not committed), one line:
`XIKEYS_ASHITA=<folder>`.

## Release

```
bash tools/release.sh
```

Packs `build/release/xikeys-<version>.zip` (`addons/xikeys/`: the addon, `LICENSE`, the README), the file to attach to a
GitHub release tagged `v<version>`.
