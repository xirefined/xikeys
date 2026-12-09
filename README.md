# xikeys

Makes FINAL FANTASY XI's + and 5 shortcuts work on a keyboard without a numeric keypad.

<!-- screenshots: the maintainer adds them here (taken by hand; none generated) -->

The game's hints ask for +, as in **"+ : Sort"**, **"+ : Manage Settings"** and **"Press + to generate a random
name"**, but the game only takes the numeric keypad's +. The character creator's Change View likewise takes only the
keypad's 5. So on a tenkeyless or laptop keyboard, these shortcuts do nothing. xikeys makes the top row's + and 5 count
as the keypad's where the game asks for them. That's every menu with a + hint, the character list and the character
creator. On a US keyboard the + is the = key, with no Shift needed.

Each press of the top row's key is one press of the keypad's. While you type in the chat line, or on Ashita in another
addon's text box, the keys type as usual. With no menu open they do what they always did. A numeric keypad, if you have
one, works as before. xikeys finds the + on the keyboard layout the game's window uses, and follows a switch to another
layout (Alt+Shift) within about 2 seconds.

It has been tested on Windows with a US keyboard, with Ashita and with Windower. Not tested yet: keyboard layouts
other than US; holding + down, typing in chat and the character creator on Windower; and Linux or Wine.

## Requirements

- [Ashita v4](https://www.ashitaxi.com/) or [Windower 4](https://www.windower.net/).
- Like every addon that changes the game, it's outside Square Enix's terms of service: use it at your own risk.
  Private servers have their own rules for addons, so check yours first.

## Install

### Ashita

1. Download `xikeys-<version>.zip` from [Releases](https://github.com/xirefined/xikeys/releases). Take the zip under
   Assets, not the green Code button.
2. Extract it into your Ashita folder, the one with `ashita-cli.exe` in it (on HorizonXI: `HorizonXI\Game`). The files
   land in `addons\xikeys`.
3. Add `/addon load xikeys` to your Ashita script, so it loads every time. That's the `.txt` file in Ashita's `scripts`
   folder that your launcher profile runs (often `default.txt`). If the game is already running, also type
   `/addon load xikeys`.
4. Check it works: `/xk status` says the version and **"On: the top row's + and 5 count as the keypad's where the game
   asks for them."** Open your items and press the top row's +, and the list sorts.

### Windower

1. Download `xikeys-<version>-windower.zip` from [Releases](https://github.com/xirefined/xikeys/releases). It holds a
   small DLL that reads which menu is open, since Windower's Lua can't read the game's memory.
2. Extract it into your Windower folder, the one with `Windower.exe` in it. The files land in `addons\xikeys`.
3. Add `lua load xikeys` to `Windower\scripts\init.txt`, so it loads every time. If the game is already running, also
   type `//lua load xikeys`.
4. Check it works: `//xk status` says the version and **"On: the top row's + and 5 count as the keypad's where the game
   asks for them."** Open your items and press the top row's +, and the list sorts.

## Update

1. Download the new zip.
2. Extract it where you extracted the first one, over the old files.
3. If the game is running, type `/addon reload xikeys` (Windower: `//lua reload xikeys`). Otherwise the new version
   loads the next time you start the game.

Your setting is kept. On Ashita, xikeys tells you in the chat log when a newer release is out. It checks GitHub at most
once a day and reads only the version number. `/xk update off` turns the check off. Windower has no update check.

## Commands

Type `/xikeys` or `/xk` on Ashita, `//xikeys` or `//xk` on Windower.

| Command | What it does |
|---|---|
| `/xk` | Says its main commands |
| `/xk on` / `off` | Turns xikeys on (the default) or off. Remembered |
| `/xk status` | The version and when it loaded, and whether xikeys is on. It adds a line if the DLL didn't load, the game's menus weren't found, or it caught an error |
| `/xk status all` | The same, plus the menu open, the + key and keyboard layout, and the presses counted (for bug reports) |
| `/xk report` | Makes a bug report (see [Troubleshooting](#troubleshooting)) |
| `/xk update on` / `off` / `now` | Turns the daily update check on or off, or checks now. Ashita only |

## Settings

xikeys has one setting, on or off (on by default).

On Ashita it's kept for each character, in `config\addons\xikeys` in your Ashita folder. Before you log in (the title
screen, the character list and the creator) it has a setting of its own. A character with no setting yet starts on,
whatever you set before logging in.

On Windower one setting covers every character, in `addons\xikeys\data\settings.xml`. Setting it on the character list
or in the creator is kept too.

## Works with

xikeys is part of [xirefined](https://github.com/xirefined), a set of FFXI addons.

<!-- xirefined:load (the same in every xirefined README; xihdui's tools/suite.py checks it) -->
The xirefined addons all work together. If you use several, load them in this order.

On Ashita, in your Ashita script, right after `/load addons` (xihdui first, so the title screen doesn't flicker):

```
/addon load xihdui
/addon load imguiscale
/addon load xiperf
/addon load xiwide
/addon load xirange
/addon load ximap
/addon load xikeys
```

On Windower, in `Windower\scripts\init.txt` (imguiscale is Ashita only):

```
lua load xihdui
lua load xiperf
lua load xiwide
lua load xirange
lua load ximap
lua load xikeys
```
<!-- /xirefined:load -->

## Troubleshooting

| What you see | What to do |
|---|---|
| Nothing happens after loading it | The folder must be `addons\xikeys`, not `addons\xikeys\xikeys` or `addons\xikeys-main`. Move the files so `xikeys.lua` is directly in `addons\xikeys`. |
| On Windower, **"Couldn't load its DLL, so the keys are as the game has them."** | Extract the whole zip into your Windower folder again. `xikeys-<version>-windower.dll` must be in `addons\xikeys` beside `xikeys.lua`, with the same version. `//xk status all` says why it didn't load. |
| A + hint still does nothing, and `/xk status` says **"Couldn't find the game's menus (the game may have been updated)"** | A game update moved the menus, so xikeys needs an update too. Report it. |
| `/xk status` says **"It caught an error."** | Report it, with `/xk report`. |
| The game misses a very quick press now and then | It does with the keypad's keys too. Hold the key a moment longer. |
| 5 doesn't change the view on the creator's name screen | The game doesn't change the view there with any keyboard. Use 5 on the creator's other screens. |

To report a problem, type `/xk report` and open a [new issue](https://github.com/xirefined/xikeys/issues/new/choose).
On Ashita the report is on your clipboard, so paste it in. On Windower, attach `addons\xikeys\data\report.txt`. The
report holds the versions, the menu open and xikeys' status, and no paths or names.

## Uninstall

1. With the game closed, delete `addons\xikeys`. On Windower, that takes your setting with it.
2. Remove its line from your Ashita script (Windower: `scripts\init.txt`).
3. Optional, on Ashita: delete `config\addons\xikeys` too. It holds your setting and the update check setting.

## Build it yourself

In Linux or WSL (Ubuntu: `sudo apt install luajit gcc-mingw-w64-i686 python3`), from a clone at a release tag:

```bash
git checkout v<version>
bash tools/release.sh       # tests, Windower's DLL, then build/release/xikeys-<version>.zip and -windower.zip
```

`bash tools/ci.sh` runs every test and builds the DLL, and none needs the game. One more test runs the DLL in
Windower's Lua, on Windows: `tools\install.ps1 -Windower <Windower folder>` runs it before it installs. GitHub builds
each release's zips the same way from its tag. More in [TECHNICAL.md](TECHNICAL.md#build-and-install-from-source).

## Contributing

Bug reports and pull requests go to the [repository](https://github.com/xirefined/xikeys). How to set up and send a
change is in [CONTRIBUTING.md](https://github.com/xirefined/xikeys/blob/main/CONTRIBUTING.md).

## Credits and licence

MIT ([LICENSE](LICENSE)). The code is written with AI (Claude, by Anthropic) and tested in game. The pattern that finds
the game's open menu is the one other Ashita addons use (minimapcontrol among them).
How it works: [TECHNICAL.md](TECHNICAL.md). Changes: [CHANGELOG.md](CHANGELOG.md).
