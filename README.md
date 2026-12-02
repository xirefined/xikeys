# xikeys

FINAL FANTASY XI's **+** and **5** shortcuts on a keyboard without a numeric keypad.

Ashita v4 and Windower 4 · pre-release · MIT · changes no game files · on Ashita, checks GitHub once a day for a newer
version

The game's hints say "+" ("+ : Sort", "+ : Manage Settings", "Press + to generate a random name"), but the game only
listens to the numeric keypad's +. On a tenkeyless or laptop keyboard, the key with a + on it does nothing. (The
game's "-" works from both, which is why the menu opens.) xikeys makes the top row's keys count there.

<!-- screenshots: the maintainer adds them here (taken by hand; none generated) -->

## What you get

| Key (top row) | Where | What it does |
|---|---|---|
| **+** (on a US keyboard, the = key, no Shift needed) | Any menu with a "+" hint: items, storage, equipment, search... | What the hint says: sort, options |
| **+** | Character list | Manage Settings |
| **+** | Character creator, the name | Makes up a random name |
| **5** | Character creator, every screen but the name | Changes the view |

- **One press is one press** of the key the game listens for. Nothing is pressed for you.
- **Only where it counts:** not while you type (a + in chat is a +; on Ashita, in another addon's text box too), and
  not with no menu open. The keys keep what they do everywhere else.
- **Your numeric keypad**, if you have one, works as before.
- **Any keyboard layout:** xikeys finds the + on the layout the game's window uses (a German keyboard's is in a
  different place from a US one's), and follows a switch to another (Alt+Shift) within about 2 seconds.

## Requirements

- [Ashita v4](https://www.ashitaxi.com/) or [Windower 4](https://www.windower.net/). Nothing else.
- Windows. Linux and Wine: untested.
- Like every addon that changes the game, it's outside Square Enix's terms of service: use it at your own risk.
  Private servers have their own rules for addons, so check yours first.

## Install

### Ashita

1. Download `xikeys-<version>.zip` from [Releases](https://github.com/xirefined/xikeys/releases). Take the zip under
   Assets, not the green Code button.
2. Extract it into your Ashita folder, the one with `ashita-cli.exe` in it (on HorizonXI: `HorizonXI\Game`). The files
   land in `addons\xikeys`.
3. In game, type `/addon load xikeys`.
4. Check it works: open your items and press the top row's +. The list sorts, and `/xk status all` counts the press.

Optional: to load it every time, add `/addon load xikeys` to your Ashita script. That's the `.txt` file in Ashita's
`scripts` folder that your launcher profile runs (often `default.txt`). To load the whole suite, see
[Works with](#works-with).

### Windower

1. Download `xikeys-<version>-windower.zip` from [Releases](https://github.com/xirefined/xikeys/releases).
2. Extract it into your Windower folder, the one with `Windower.exe` in it. The files land in `addons\xikeys`.
3. In game, type `//lua load xikeys`.
4. Check it works: open your items and press the top row's +. The list sorts, and `//xk status all` counts the press.

Optional: to load it every time, add `lua load xikeys` to `Windower\scripts\init.txt`.

## Update

1. Download the new zip.
2. Extract it where you extracted the first one, over the old files.
3. Type `/addon reload xikeys` (Windower: `//lua reload xikeys`).

Your setting is kept. On Ashita, xikeys says in the chat log when a newer release is out. It checks GitHub at most
once a day and reads only the version number. `/xk update off` turns the check off. Windower has no update check.

## Commands

Type `/xikeys` or `/xk` on Ashita, `//xikeys` or `//xk` on Windower.

| Command | What it does |
|---|---|
| `/xk` | Says its main commands |
| `/xk on` / `off` | Turns it on or off. Remembered |
| `/xk status` | Says the build running and when it loaded, then whether xikeys is on, and anything that isn't working |
| `/xk status all` | The same, then what it sees, for a bug report: the menu open, the + key, the presses counted |
| `/xk report` | Makes a bug report (see [Troubleshooting](#troubleshooting)) |
| `/xk update on` / `off` / `now` | Turns the daily check for a newer release on or off, or checks at once (Ashita) |

## Settings

On or off is the only setting, on by default: `/xk on`, `/xk off`. There's no settings window.

- **On Ashita** it's kept for each character, in `config\addons\xikeys` in your Ashita folder. Before you log in (the
  title screen, the character list, the creator) it has a setting of its own. A character with no setting yet starts
  on, whatever you set before logging in.
- **On Windower** it's kept once for all characters, in `addons\xikeys\data\settings.xml`. You can also set it before
  you log in, on the character list or in the character creator.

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
- **Other addons:** xikeys only reads which menu is open and presses the keypad's key, so it doesn't get in their way.

## Troubleshooting

- **Nothing happens after loading it:** the folder must be `addons\xikeys`, not `addons\xikeys\xikeys` or
  `addons\xikeys-main`. Move the files so `xikeys.lua` is directly in `addons\xikeys`.
- **A + hint still does nothing:** type `/xk status` with the menu open. If it says it couldn't find the game's menus,
  a game update has moved them, and xikeys needs an update too. Please report it (below).
- **The game misses a very quick press now and then:** it does with the keypad's keys too. Hold the key a moment
  longer.
- **Change View doesn't work on the creator's name screen:** the game doesn't change the view there, with any keyboard.
- **Windower says "Couldn't load its DLL":** `xikeys-<version>-windower.dll` from the zip must be in
  `addons\xikeys`, beside `xikeys.lua`, and of the same version. Extract the whole zip into your Windower folder again.
  `//xk status all` says why it didn't load.
- **To report a problem:** type `/xk report`, open a [new issue](https://github.com/xirefined/xikeys/issues/new/choose)
  and paste it. It's on the clipboard, and in `addons\xikeys\report.txt`. On Windower, `//xk report` writes
  `addons\xikeys\data\report.txt`: attach that file. The report holds the versions, the menu open and the addons
  loaded, and no paths or names.

## Uninstall

1. Type `/addon unload xikeys` (Windower: `//lua unload xikeys`).
2. Close the game, then delete `addons\xikeys`: on Windower its DLL stays in use until the game closes.
3. Remove its line from your Ashita script (Windower: `scripts\init.txt`).
4. Optional, on Ashita: delete `config\addons\xikeys` too. It holds your setting and the update check's on/off.

## Build it yourself

In Linux or WSL (Ubuntu: `sudo apt install luajit gcc-mingw-w64-i686 python3`), from a clone at a release tag (main
holds changes waiting for the next release, and the packer refuses it):

```bash
git checkout v<version>
bash tools/release.sh       # tests, Windower's DLL, then build/release/xikeys-<version>.zip and -windower.zip
```

`bash tools/ci.sh` runs every test and builds the DLL; none needs the game. One more test runs the DLL in
Windower's own Lua, on Windows: `tools\install.ps1 -Windower <Windower folder>` runs it before it installs. GitHub
builds each release's zips the same way from its tag (`.github/workflows/release.yml`). More:
[TECHNICAL.md](TECHNICAL.md#build-and-install-from-source).

## Contributing

Reports, ideas and fixes are welcome: see CONTRIBUTING.md in the [repository](https://github.com/xirefined/xikeys/blob/main/CONTRIBUTING.md).

## Credits and licence

MIT ([LICENSE](LICENSE)). The code is written with AI (Claude, by Anthropic) and tested in game. The
pattern that finds the game's open menu is the one other Ashita addons use (minimapcontrol among them).
How it works: [TECHNICAL.md](TECHNICAL.md). Changes: [CHANGELOG.md](CHANGELOG.md).
