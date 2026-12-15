#!/bin/bash
# Packs xikeys's release in build/release/ (docs: CONTRIBUTING.md, "Releases"). A release is made on GitHub (Actions,
# "prepare release": .github/workflows/prepare-release.yml), which runs this on the result; .github/workflows/release.yml
# runs it again on the release's tag to make the GitHub release. The version is the entries' (tools/xiver.py current).
#
#   tools/release.sh
#       Packs the release that is checked out, after the checks below (refused unless it is a release as made:
#       tools/xiver.py packable, nothing waiting in changes/ and the changelog's newest section this version's):
#         xikeys-<version>.zip           Ashita v4's: addons/xikeys/ xikeys.lua, xikeys_core.lua, xk_app.lua,
#                                        xk_host_ashita.lua, xiupdate.lua, xireport.lua
#         xikeys-<version>-windower.zip  Windower 4's: addons/xikeys/ the files windower/MANIFEST lists (its DLL among them)
#       each with LICENSE, README.md, TECHNICAL.md, CHANGELOG.md, docs/ai.md. Extracted into an Ashita v4 folder or a Windower
#       folder, each lands in addons\xikeys.
#       On GitHub (XIREFINED_CI=1) it runs the same: nothing in it needs the game.
#   tools/release.sh check
#       Only the checks: the Lua's syntax, the tests, Windower's DLL built (dll/build.sh: MinGW, warnings are errors).
set -e
root="$(cd "$(dirname "$0")/.." && pwd)"
# python3, else python (on Windows python3 can be the Store's stub, which runs nothing).
py=; for p in python3 python; do "$p" -c '' 2>/dev/null && { py=$p; break; }; done
[ -n "$py" ] || { echo "no Python (tools/xiver.py, the zips)"; exit 1; }
ver() { "$py" "$root/tools/xiver.py" "$@"; }

checks() {
    local v lj; v="$(ver current)" || return 1
    # LuaJIT and MinGW from the PATH, else in WSL (as install.ps1 does), run from the folder so the paths need no
    # translating. Each failure returns.
    if command -v luajit >/dev/null; then lj=(luajit); elif command -v wsl >/dev/null; then lj=(wsl -e luajit);
    else echo "no LuaJIT to check the Lua: install luajit, or WSL with luajit in it"; return 1; fi
    for f in "$root"/addon/xikeys/*.lua "$root"/windower/xikeys/*.lua; do
        (cd "$(dirname "$f")" && "${lj[@]}" -e "assert(loadfile([[$(basename "$f")]]))") || { echo "syntax error in $f"; return 1; }
    done
    for t in test_core test_addon test_windower lua51_check test_xireport; do
        (cd "$root/tests" && "${lj[@]}" $t.lua >/dev/null) || { echo "tests failed (tests/$t.lua)"; return 1; }
    done
    "$py" "$root/tools/test_xiver.py" >/dev/null || { echo "tests failed (tools/test_xiver.py)"; return 1; }
    if command -v i686-w64-mingw32-gcc >/dev/null; then (cd "$root" && bash dll/build.sh "$v") || return 1;
    elif command -v wsl >/dev/null; then (cd "$root" && wsl -e bash dll/build.sh "$v") || return 1;
    else echo "no MinGW to build Windower's DLL"; return 1; fi
}

case "${1:-}" in
check)
    checks || exit 1; echo "checks pass ($(ver current))"; exit 0 ;;
"") ;;
*)
    sed -n '2,16p' "$0"; exit 1 ;;
esac

# (only a release as made is packed; xiver.py says why not)
ver packable || exit 1
v="$(ver current)"
checks || exit 1
mkdir -p "$root/build/release"
rm -f "$root"/build/release/*.zip     # (only this version's zips there: GitHub's release workflow attaches them all)
"$py" - "$root" "$v" <<'EOF'
import sys, zipfile
root, ver = sys.argv[1:]
docs = [('LICENSE', 'LICENSE'), ('README.md', 'README.md'), ('TECHNICAL.md', 'TECHNICAL.md'), ('CHANGELOG.md', 'CHANGELOG.md'),
        ('docs/ai.md', 'docs/ai.md')]
ashita = [(f'addon/xikeys/{f}', f) for f in ('xikeys.lua', 'xikeys_core.lua', 'xk_app.lua', 'xk_host_ashita.lua', 'xiupdate.lua', 'xireport.lua')]
windower = []
for line in open(f'{root}/windower/MANIFEST', encoding='utf-8'):
    p = line.strip().replace('{ver}', ver)
    if p: windower.append((p, p.rsplit('/', 1)[-1]))
for name, files in ((f'xikeys-{ver}.zip', ashita), (f'xikeys-{ver}-windower.zip', windower)):
    with zipfile.ZipFile(f'{root}/build/release/{name}', 'w', zipfile.ZIP_DEFLATED) as z:
        for src, n in files + docs:
            z.write(f'{root}/{src}', f'addons/xikeys/{n}')
EOF
echo "packed build/release/xikeys-$v.zip and xikeys-$v-windower.zip"
