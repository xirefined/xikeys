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
- **Tests:** `bash tests/run.sh` (LuaJIT, Python 3); `bash tools/release.sh check` builds the DLL too. GitHub runs them
  on every pull request.
- A pull request says what it fixes or does better, how it was checked, and the lines for the changelog. AI-written code is accepted if it is stated
  and has been run.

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
