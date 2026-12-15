# Contributing to xikeys

Bug reports, screenshots of something wrong, fixes and ideas are accepted.

## How things work here

- **The code is written by AI (Claude).** [How AI is used and tested](docs/ai.md). How it works and where its numbers come from: [TECHNICAL.md](TECHNICAL.md).
- **Nothing of Square Enix's is added**, and no file of the game's is changed.
- One of the xirefined suite: xihdui, ximap, xirange, xiperf, xiwide, imguiscale, xikeys. A change that another one sees (a shared file, what they say to each other) is made in both.

## Bugs and ideas

`/xk report` copies what a bug report needs; paste it into a [new issue](https://github.com/xirefined/xikeys/issues/new/choose). On Windower, `//xk report` writes it to `addons\xikeys\data\report.txt` instead: attach that file. Ideas have a form there too.

## Code

**Using an AI assistant?** It reads [AGENTS.md](AGENTS.md) (Claude Code through CLAUDE.md; most others by themselves; else point it there).

Open an issue before anything bigger than a fix, so no one's work is wasted. The maintainer reads every issue and pull request; a reply within a week is normal. How the code works, and where each part lives: [TECHNICAL.md](TECHNICAL.md).

### Your first pull request

1. Fork the repository on GitHub, clone your fork, and make a branch for your change. Only the maintainer can push to the repository itself, so changes come from a fork. For a small fix you can skip the clone: edit the file on GitHub's website, and GitHub makes the fork for you and offers to open the pull request.
2. Install the tools, in Linux or WSL (Ubuntu): `sudo apt install luajit gcc-mingw-w64-i686 python3`.
3. Run the tests: `bash tools/ci.sh`, then `python tools/test_xiver.py` and `python tools/xiver.py check`. None needs the game.
4. Make your change, and run them again.
5. Try it in game: `.\tools\install.ps1 -Ashita <your Ashita folder>` runs the tests and copies xikeys into `addons\xikeys` (`-Windower <folder>` for Windower, which also builds its DLL and tests it in Windower's own Lua). Then `/addon reload xikeys`. `XIKEYS_ASHITA=<folder>` in `local.env` beside the README (not committed) saves typing the folder; with `XIKEYS_WINDOWER=<folder>` there too, one run installs both loaders, with one version (`-AshitaOnly`: Ashita's alone). `/xk status` then starts with the build running and when it loaded.
6. Say what changes for players in a small file of its own, `changes/<name>.md`: the changelog's lines as they should read ([how](changes/README.md)). Lines only contributors care about start `- For contributors:`. Leave CHANGELOG.md and the version alone: a release writes them, and a pull request that touches either is refused.
7. Open a pull request saying what it fixes or does better, and how you checked it. GitHub runs the tests on it.

For a change to the Lua alone, there's a quicker loop: edit the files in your game's `addons\xikeys` folder, type `/addon reload xikeys` (`//lua reload xikeys` on Windower), then copy the files back to your clone.

AI-written code is accepted if it is stated and has been run.

## Releases

Changes land on main one at a time, each tested; players get them in releases, made now and then by the maintainer.

- **The version in the repo is always a release's** (three numbers, 1.2.0): the last one, until the next is made. Only a release sets it, in both loaders' entries.
- **A build** between releases is the last release and a fourth number, how many commits it has since that release, merged branches' too (1.2.0.7). It comes from git when you build (`python tools/xiver.py build`), never a commit: `tools\install.ps1` names Windower's DLL with it (a running game keeps a DLL of the same name loaded) and writes it into the copies it installs. They sort as numbers, and the update check compares them the same way: 1.2.0 < 1.2.0.7
  < 1.2.1.
- **The changelog:** each change says what it does for a player in a file of its own, `changes/<name>.md` ([how](changes/README.md)), which waits there until a release gathers it into CHANGELOG.md. Nobody edits CHANGELOG.md. `python tools/xiver.py pending` lists what the next release would hold.
- **Making one:** on GitHub, Actions, **prepare release**, Run workflow on main: patch (1.2.0 to 1.2.1), minor, major or an exact version ("dry run" makes and tests it, pushing nothing). It gathers the change files into CHANGELOG.md as `## X (date)` and sets X in both entries (`tools/xiver.py release`), runs `tools/ci.sh` and `tools/release.sh` on that, then commits `X: release` and pushes it with its tag `vX` (nothing if main moved on meanwhile: run it again). `.github/workflows/release.yml` then packs the zips from the tag (`tools/release.sh`, which packs only a release as made: `tools/xiver.py packable`) and makes the release "xikeys X": its notes the `## X (date)` section and the SHA-256s, the zips and `SHA256SUMS.txt` attached, a pre-release while the workflow's `PRERELEASE` is `'true'`. Pull main afterwards. Making a release is the maintainer's.
- If main is protected so GitHub Actions may not push to it: a `RELEASE_TOKEN` repository secret (a token that may), or let GitHub Actions bypass the rule. A release whose publishing failed after its tag was pushed: Actions, **release**, Run workflow with the tag.
- **A fix for a released version** that can't wait: a branch from its tag, the fix and its `changes/` file, then `python tools/xiver.py release X`, a commit `X: release` and its tag `vX`, the tag pushed on its own (that runs `release.yml`), and the branch merged back into main.
- The three workflows and `tools/xiver.py` (with its tests) are the same files in every xirefined repo (xihdui's `tools/suite.py` keeps them so); `tools/ci.sh` and `tools/release.sh` are xikeys's own.

## Licence

Code you contribute is MIT, as the project.
