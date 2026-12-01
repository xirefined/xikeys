# Contributing to xikeys

Bug reports, screenshots of something wrong, fixes and ideas are accepted.

## How things work here

- **The code is written with AI (Claude) and tested in game.** How it works and where its numbers come from: [TECHNICAL.md](TECHNICAL.md).
- **Nothing of Square Enix's is added**, and no file of the game's is changed.
- One of the xirefined suite: xihdui, ximap, xirange, xiperf, xiwide, imguiscale, xikeys. A change that another one sees (a shared file, what they say to each other)
  is made in both.

## Bugs and ideas

`/xk report` copies what a bug report needs; paste it into a [new issue](https://github.com/xirefined/xikeys/issues/new/choose). Ideas have a
form there too.

## Code

**Using an AI assistant?** It reads [AGENTS.md](AGENTS.md) (Claude Code through CLAUDE.md; most others by themselves; else point it there).

- **The addon** is Lua: edit it in Ashita's folder or copy it there, then `/addon reload xikeys`. Most of it is shared
  with the Windower build (`addon/xikeys/xk_app.lua`, `xikeys_core.lua`): `tools\install.ps1 -Windower <folder>` builds
  that one's DLL (WSL with MinGW) and copies it, then `//lua reload xikeys`.
- **Tests:** `bash tests/run.sh` (LuaJIT); `bash tools/ci.sh` builds the DLL too (MinGW). GitHub runs `tools/ci.sh` on
  every push and pull request.
- A pull request says what it fixes or does better and how it was checked, and adds its changelog lines in
  `changes/<name>.md` ([how](changes/README.md)). It leaves the version and CHANGELOG.md alone (a release writes them;
  GitHub refuses a pull request that touches either). AI-written code is accepted if it is stated and has been run.

## Releases

Changes land on main one at a time, each tested; players get them in releases, made now and then by the maintainer.

- **The version in the repo is always a release's** (three numbers, 1.2.0): the last one, until the next is made. Only
  a release sets it, in both loaders' entries.
- **A build** between releases is the last release and a fourth number, how many commits along main's line it is from
  that release (1.2.0.7). It comes from git when you build (`python tools/xiver.py build`), never a commit:
  `tools\install.ps1` names Windower's DLL with it (a running game keeps a DLL of the same name loaded) and writes it
  into the copies it installs. They sort as numbers, and the update check compares them the same way: 1.2.0 < 1.2.0.7
  < 1.2.1.
- **The changelog:** each change says what it does for a player in a file of its own, `changes/<name>.md`
  ([how](changes/README.md)), which waits there until a release gathers it into CHANGELOG.md. Nobody edits
  CHANGELOG.md. `python tools/xiver.py pending` lists what the next release would hold.
- **Making one:** on GitHub, Actions, **prepare release**, Run workflow on main: patch (1.2.0 to 1.2.1), minor, major
  or an exact version ("dry run" makes and tests it, pushing nothing). It gathers the change files into CHANGELOG.md
  as `## X (date)` and sets X in both entries (`tools/xiver.py release`), runs `tools/ci.sh` and `tools/release.sh` on
  that, then commits `X: release` and pushes it with its tag `vX` (nothing if main moved on meanwhile: run it again).
  `.github/workflows/release.yml` then packs the zips from the tag (`tools/release.sh`, which packs only a release as
  made: `tools/xiver.py packable`) and makes the release "xikeys X": its notes the `## X (date)` section and the
  SHA-256s, the zips and `SHA256SUMS.txt` attached, a pre-release while the workflow's `PRERELEASE` is `'true'`. Pull
  main afterwards. Making a release is the maintainer's.
- If main is protected so GitHub Actions may not push to it: a `RELEASE_TOKEN` repository secret (a token that may),
  or let GitHub Actions bypass the rule. A release whose publishing failed after its tag was pushed: Actions,
  **release**, Run workflow with the tag.
- **A fix for a released version** that can't wait: a branch from its tag, the fix and its `changes/` file, then
  `python tools/xiver.py release X`, a commit `X: release` and its tag `vX`, the tag pushed on its own (that runs
  `release.yml`), and the branch merged back into main.
- The three workflows and `tools/xiver.py` (with its tests) are the same files in every xirefined repo (xihdui's
  `tools/suite.py` keeps them so); `tools/ci.sh` and `tools/release.sh` are xikeys's own.

## Licence

Code you contribute is MIT, as the project.
