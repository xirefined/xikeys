# xikeys: guide for AI coding assistants

The guide for people is [CONTRIBUTING.md](CONTRIBUTING.md).

## What it is

xikeys, of the xirefined suite, for Ashita v4 and Windower 4. How it works and where each part lives: the Map in
[TECHNICAL.md](TECHNICAL.md). **No game file is changed.**

The suite's shared files (TECHNICAL.md's Invariants list them: `xireport.lua`, `xiupdate.lua`, `xi_find.h`,
`xi_chain.c`, `xiver.py` and others, and the workflows) are changed only in xihdui, then copied here by
`python tools/suite.py sync` there. xikeys hooks nothing, so `xi_chain.c` is kept but not built.

## Making a change

1. Work on a branch. Check `git status` first, and leave uncommitted work that is not yours alone.
2. Follow the style of the code around it (comment density, names, idiom). Comments say why.
3. Check it (below), and in the game where it can be seen. State what was checked and what could not be.
   - **Facts about the game come from the game, never a guess:** a menu's name and the pattern that finds it, a key's
     code, how a key behaves in each screen (what the game takes there, typed or not). Read them from it (`/xk status all`
     shows the menu open; a private test server for the rest) before building on them, and say where each came from.
     Not measured yet? Say so and measure first; don't ship a guess as a fact.
   - **A picture or video of a fix is of the build that has it:** `/xk status` (`//xk status`) starts with the build
     running and when it loaded. Reload after installing, and check that before asking anyone to look.
4. Say what it does for a player in `changes/<name>.md`: lines starting `- `, as they will read in the changelog
   (`- For contributors: ` for lines players need not read). Never edit `CHANGELOG.md` or `addon.version`: a release
   writes them. A build's version (1.2.0.7) comes from git, never a commit (`python tools/xiver.py build`). Releases
   are the maintainer's, made on GitHub (CONTRIBUTING.md "Releases"): never start one unasked.

## Checks

| Check | Command | Who |
|---|---|---|
| Lua tests | `bash tests/run.sh` (needs luajit; WSL on Windows) | anyone |
| Those, the DLL built (warnings are errors), nothing that must not be shared | `bash tools/ci.sh` (MinGW: WSL on Windows) | anyone |
| The version, the change files waiting, this checkout's build; the version tool's tests | `python tools/xiver.py check` (`pending`, `build`); `python tools/test_xiver.py` | anyone |
| A syntax check, then copies the addon to Ashita (and to Windower, with `XIKEYS_WINDOWER` in `local.env`) | `tools\install.ps1` (`-AshitaOnly`: Ashita's alone) | anyone with Ashita |
| Builds the DLL, runs it in Windower's own Lua, copies the addon to Windower | `tools\install.ps1 -Windower <folder>` (add `-Ashita <folder>` for both) | anyone with Windower and WSL (MinGW) |

GitHub runs the checks marked anyone (`.github/workflows/checks.yml`) on every push and pull request, refuses game files
and built files, and refuses a pull request that sets a version or edits CHANGELOG.md. Installing: `tools\install.ps1`.
Install both loaders from one run, never two: the version comes from git, and a commit in between names the second
run's files with another. Set `XIKEYS_WINDOWER` in `local.env` and a plain run does both.

## Rules specific to xikeys

- What both builds do is in the shared files; an entry or host holds only what its loader alone can do. The shared files
  and Windower's are plain Lua 5.1 (`tests/lua51_check.lua`): no ffi, no `bit`, nothing of Ashita's.
- One press of the player's is one press of the key the game listens for: never a press of its own, never a repeat.
- A key only ever counts as another where the game has a menu open that asks for it; never while a line is typed, but for the
  creator's name screen (TECHNICAL.md has the table). A new place: look up its menu's name in game, add it to the tests.
- Anything that fails leaves the keys as the game has them, and a key xikeys holds is always let go (Windower: on
  unload, off, and when Windows has the key up or the game's window loses focus).
- On Windower a test cannot press the top row's key: `setkey` presses never reach Windower's `keyboard` event. Check
  there what can be (menus read, `//xk status all`, `setkey numpad+` itself), and ask a person to press = for the rest.

## Docs: part of every change

A change isn't done until every doc that states what it changed says the new thing. The docs are public: short
sentences, "you", plain words, and no one's name, path or PC; "the maintainer" where a role is needed.

| When you change | Also update |
|---|---|
| A command, its arguments or its reply | the README's Commands table; the reply or help text in the code |
| A setting or its default | the README's Settings |
| Anything a player sees or does differently | a `changes/<name>.md` line, and the README section that describes it |
| A message the addon prints | the README's Troubleshooting, if it quotes the message |
| A file, folder, build or test command | TECHNICAL.md (its Map and build section), CONTRIBUTING.md's steps, this file's Checks |
| How it works (threads, hooks, the game's code) | TECHNICAL.md, and its Invariants if one changes |
| Something only on Ashita, or only on Windower | say which, wherever the fact is stated |

Before you finish, search the docs for the old name, value or message (`git grep -n "<old>" -- "*.md"`) and fix every
hit. Then say in your report which docs you changed, or why none needed it.

`python3 tools/docscheck.py` checks what a script can: every relative link and #anchor, every command the code
answers named in the docs and every documented command still in the code. `tools/ci.sh` runs it
on every pull request, and `.claude/settings.json` runs it when Claude Code stops, after a change: it hands back any
fault once. A command left out of the docs on purpose goes in its `undocumented` list, with why.

## Never

- Commit or share anything of Square Enix's, a capture, or a built file.
- Write to the game's files, or automate play on the live servers. Game input is for a private test server only.
- Put anyone's name, e-mail, path or chat in the repo. `/xk report` strips them.
- Rewrite history, push, publish, or make a release unasked.
- Say something works that was not run.

## Pitfalls

- Backslashes in shell heredocs get eaten. Write scripts to a file.
- Line endings are mixed: keep each file's own. Windows PowerShell 5.1's `Get-Content`/`Set-Content` corrupt UTF-8.
- Every command says what it did, or what it takes; a mistyped one is refused, not ignored.

## Committing

Use your own name, and say in the pull request if AI wrote the code and that it was run. A commit made by an assistant names the
assistant as author and committer.
