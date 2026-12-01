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

**Using an AI assistant?** It reads [AGENTS.md](AGENTS.md) (Claude Code through CLAUDE.md; most others by themselves;
else point it there).

Open an issue before anything bigger than a fix, so no one's work is wasted. The maintainer reads every issue and pull
request; a reply within a week is normal. How the code works, and where each part lives: [TECHNICAL.md](TECHNICAL.md).

### Your first pull request

1. Fork the repository on GitHub, clone your fork, and make a branch for your change.
2. Install the tools, in Linux or WSL (Ubuntu): `sudo apt install luajit gcc-mingw-w64-i686 python3`.
3. Run the tests: `bash tests/run.sh`. They need no game.
4. Make your change. `bash tools/release.sh check` runs every check and builds Windower's DLL.
5. Try it in game: `.\tools\install.ps1 -Ashita <your Ashita folder>` runs the tests and copies xikeys into
   `addons\xikeys` (`-Windower <folder>` for Windower, which also builds its DLL and tests it in Windower's own Lua).
   Then `/addon reload xikeys`. `XIKEYS_ASHITA=<folder>` in `local.env` beside the README (not committed) saves typing
   the folder.
6. Add a line for players at the end of `## Unreleased`, at the top of CHANGELOG.md (if the heading isn't there, add
   it). Lines only contributors care about start `- For contributors:`. Leave the version as it is: the maintainer
   sets it when merging.
7. Open a pull request saying what it fixes or does better, and how you checked it. GitHub runs the tests on it.

For a change to the Lua alone, there's a quicker loop: edit the files in your game's `addons\xikeys` folder, type
`/addon reload xikeys` (`//lua reload xikeys` on Windower), then copy the files back to your clone.

AI-written code is accepted if it is stated and has been run.

## Releases

Changes land on main one at a time, each tested; players get them in releases, made now and then by the maintainer.

- **A release** is three numbers (1.2.0). **A build** between releases is the last release and a fourth number
  (1.2.0.1, 1.2.0.2): each change on main raises it with `python tools/version.py next`, so every build's Windower DLL
  has its own name (a running game keeps a DLL of the same name loaded). They sort as numbers, and the update check
  compares them the same way: 1.2.0 < 1.2.0.2 < 1.2.1.
- **The changelog:** each change adds its lines at the end of `## Unreleased`, at the top of CHANGELOG.md, written for
  players. Lines only contributors care about start `- For contributors:`.
- **Making one:** `tools/release.sh release` (the next patch; `--minor`, `--major`, `--version X`) renames
  `## Unreleased` to the version and date, sets the version in both loaders' entries, runs every check, commits
  `X: release` and tags `vX`. `tools/release.sh` then packs the two zips; it refuses a build, or lines left under
  `## Unreleased`.
- **Publishing:** pushing the tag on its own, `git push origin vX`, makes the GitHub release (GitHub starts no workflow
  when more than three tags are pushed at once). `.github/workflows/release.yml`, the same file in every xirefined
  repo, runs on GitHub's Ubuntu runner: `tools/release.sh`, a check that every zip is that version's, then
  `SHA256SUMS.txt`, and the release "xikeys X" with the `## X (date)` section of CHANGELOG.md and the SHA-256s as its
  notes, the zips and `SHA256SUMS.txt` attached. It is marked a pre-release while the workflow's `PRERELEASE` is
  `'true'`. Pushing the tag is the maintainer's.

## Licence

Code you contribute is MIT, as the project.
