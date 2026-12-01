# xikeys

Final Fantasy XI's **+** and **5** shortcuts on a keyboard without a numeric keypad.

The game's hints say "+" ("+ : Sort", "+ : Manage Settings", "Press + to generate a random name"), but it only listens
to the numeric keypad's. On a tenkeyless or laptop keyboard the key with a + on it does nothing. (Its "-" works from
both, which is why the menu opens.) xikeys makes the top row's keys count there.

<!-- screenshots: the maintainer adds them here (taken by hand; none generated) -->

## What you get

| Key (top row) | Where | What it does |
|---|---|---|
| **+** (the = key, no Shift needed) | Any menu with a "+" hint: items, storage, equipment, search... | What the hint says: sort, options |
| **+** | Character list | Manage Settings |
| **+** | Character creator, the name | Makes up a random name |
| **5** | Character creator, every screen but the name | Changes the view |

- One press is one press of the key the game listens for. Nothing is pressed automatically.
- Only where it counts: not while you type (a + in chat is a +), and not with no menu open. The keys keep what they do.
- The numeric keypad, if you have one, works as ever.
- It finds the + of your keyboard's layout (a German keyboard's is elsewhere than a US one's).

## Requirements

- [Ashita v4](https://www.ashitaxi.com/) or [Windower 4](https://www.windower.net/)
- Windows. Linux/Wine: untested.

## Install

### Ashita

1. Download `xikeys-<version>.zip` from [Releases](https://github.com/xirefined/xikeys/releases) (not the green Code
   button).
2. Extract it into your Ashita folder: the one with `ashita-cli.exe`, `addons` and `scripts` in it (on HorizonXI:
   `HorizonXI\Game`). It lands in `addons\xikeys`.
3. In game: `/addon load xikeys`. To load it every time, add that line to your Ashita script.

### Windower

1. Download `xikeys-<version>-windower.zip` from [Releases](https://github.com/xirefined/xikeys/releases).
2. Extract it into your Windower folder: the one with `Windower.exe` and `addons` in it. It lands in `addons\xikeys`.
3. In game: `//lua load xikeys`. To load it every time, add `lua load xikeys` to `Windower\scripts\init.txt`.

## Update

On Ashita, xikeys tells you in the chat when a newer release is out. It checks GitHub at most once a day and only reads
the version number; nothing is downloaded. `/xk update off` turns the check off. The Windower build has no update check.

To update, extract the new zip over your `addons\xikeys` folder, then `/addon reload xikeys` (on Windower
`//lua reload xikeys`). Your settings are kept.

## Commands

| Command | What it does |
|---|---|
| `/xikeys`, `/xk` | Shows what it is doing |
| `/xk on` / `off` | On or off, remembered |
| `/xk status` | What it sees: the menu open, the + key, the presses counted |
| `/xk report` | Copies a bug report to the clipboard |
| `/xk update [on \| off \| now]` | The check for a newer xikeys on GitHub (once a day; it only tells you) |

On Windower, type `//xikeys` or `//xk` in place of `/xk`. `//xk report` saves the bug report to
`addons\xikeys\data\report.txt` (attach it to the issue). There is no `update` command.

## Settings

On or off is the one setting (on by default), set with `/xk on` and `/xk off`. On Ashita it is kept for each
character, in Ashita's `config\addons\xikeys`; on Windower once for all characters, in
`addons\xikeys\data\settings.xml`, and kept when set before you log in too (on the character list or in the
character creator). There is no settings window: every setting is a command. (The update check's on or
off, `/xk update on | off`, is kept beside it on Ashita.)

## Works with

<!-- xirefined:load (the same in every xirefined README; xihdui's tools/suite.py checks it) -->
- Works on its own, and with the rest of the suite: xihdui, ximap, xirange, xiperf, xiwide, imguiscale, xikeys. To load
  them all on Ashita, put these lines in your Ashita script in this order, xihdui first, right after `/load addons`
  (so the title screen never flickers):

  ```
  /addon load xihdui
  /addon load imguiscale
  /addon load xiperf
  /addon load xiwide
  /addon load xirange
  /addon load ximap
  /addon load xikeys
  ```

  On Windower, add `lua load xihdui`, `lua load xiperf`, `lua load xiwide`, `lua load xirange`, `lua load ximap` and
  `lua load xikeys` to `Windower\scripts\init.txt`, in that order. imguiscale is Ashita only.
<!-- /xirefined:load -->

xikeys only reads which menu is open and presses the keypad's key, so it does not get in the way of other addons. Like
every addon that changes the game, it's outside Square Enix's terms of service. Use at your own risk.

## Troubleshooting

- **A + hint still does nothing:** type `/xk` with the menu open. If it says it could not find the game's menus, the game
  has been updated and xikeys needs to be.
- **The game drops a quick press now and then:** it does with the keypad's keys too.
- **Change View on the creator's name screen:** the game does not change the view there, with any keyboard.
- **Windower says its DLL could not be loaded:** the zip's `xikeys-<version>-windower.dll` must be in
  `addons\xikeys` beside `xikeys.lua`, the one of the same version. Extract the whole zip again.
- **A problem to report:** type `/xk report`, open a
  [new issue](https://github.com/xirefined/xikeys/issues/new/choose) and paste it (it's on the clipboard, and in
  `addons\xikeys\report.txt`). It holds the versions, the menu open and the addons loaded, and no paths or names. On
  Windower `//xk report` writes `addons\xikeys\data\report.txt`: attach that file.

## Uninstall

`/addon unload xikeys` (`//lua unload xikeys`), delete `addons\xikeys`, and remove the line from your Ashita script
(`Windower\scripts\init.txt`).

## Build it yourself

In Linux or WSL (Ubuntu: `sudo apt install luajit gcc-mingw-w64-i686 python3`), from a clone at a release tag (main
carries a build number between releases, and the packer refuses it):

```bash
git checkout v<version>
bash tools/release.sh       # tests, Windower's DLL, then build/release/xikeys-<version>.zip and -windower.zip
```

`bash tools/release.sh check` runs every test and builds the DLL; none needs the game. One more test runs the DLL in
Windower's own Lua, on Windows: `tools\install.ps1 -Windower <Windower folder>` runs it before it installs. GitHub
builds each release's zips the same way from its tag (`.github/workflows/release.yml`). More:
[TECHNICAL.md](TECHNICAL.md#build-and-install-from-source).

## Contributing

Reports, ideas and fixes are welcome: see CONTRIBUTING.md in the [repository](https://github.com/xirefined/xikeys/blob/main/CONTRIBUTING.md).

## Credits and licence

MIT ([LICENSE](LICENSE)). The code is written with AI (Claude, by Anthropic) and tested in game. The
pattern that finds the game's open menu is the one other Ashita addons use (minimapcontrol among them).
How it works: [TECHNICAL.md](TECHNICAL.md). Changes: [CHANGELOG.md](CHANGELOG.md).
