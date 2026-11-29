#!/bin/bash
# Checks the Lua, runs the tests, builds Windower's DLL (dll/build.sh: MinGW), then packs two zips for a GitHub release,
# in build/release/:
#   xikeys-<version>.zip           Ashita v4's: addons/xikeys/ xikeys.lua, xikeys_core.lua, xk_app.lua, xk_host_ashita.lua,
#                                  xiupdate.lua, xireport.lua
#   xikeys-<version>-windower.zip  Windower 4's: addons/xikeys/ the files windower/MANIFEST lists (its DLL among them)
# each with LICENSE, README.md, TECHNICAL.md, CHANGELOG.md. Extracted into an Ashita v4 folder or a Windower folder,
# each lands in addons\xikeys.
set -e
root="$(cd "$(dirname "$0")/.." && pwd)"
lua="$root/addon/xikeys/xikeys.lua"
ver="$(sed -n "s/^addon.version *= *'\([^']*\)'.*/\1/p" "$lua")"
[ -n "$ver" ] || { echo "no addon.version in $lua"; exit 1; }
wver="$(sed -n "s/^_addon.version *= *'\([^']*\)'.*/\1/p" "$root/windower/xikeys/xikeys.lua")"
[ "$ver" = "$wver" ] || { echo "the versions differ: Ashita's $ver, Windower's $wver"; exit 1; }
# LuaJIT and MinGW from the PATH, else in WSL (as install.ps1 does), run from the folder so the paths need no translating.
if command -v luajit >/dev/null; then lj=(luajit); elif command -v wsl >/dev/null; then lj=(wsl -e luajit);
else echo "no LuaJIT to check the Lua: install luajit, or WSL with luajit in it"; exit 1; fi
for f in "$root"/addon/xikeys/*.lua "$root"/windower/xikeys/*.lua; do
    (cd "$(dirname "$f")" && "${lj[@]}" -e "assert(loadfile([[$(basename "$f")]]))") || { echo "syntax error in $f"; exit 1; }
done
for t in test_core test_addon test_windower lua51_check test_xireport; do
    (cd "$root/tests" && "${lj[@]}" $t.lua >/dev/null) || { echo "tests failed (tests/$t.lua)"; exit 1; }
done
if command -v i686-w64-mingw32-gcc >/dev/null; then (cd "$root" && bash dll/build.sh "$ver");
elif command -v wsl >/dev/null; then (cd "$root" && wsl -e bash dll/build.sh "$ver");
else echo "no MinGW to build Windower's DLL"; exit 1; fi
mkdir -p "$root/build/release"
# python3, else python (on Windows python3 can be the Store's stub, which runs nothing).
py=; for p in python3 python; do "$p" -c '' 2>/dev/null && { py=$p; break; }; done
[ -n "$py" ] || { echo "no Python to pack the zip"; exit 1; }
"$py" - "$root" "$ver" <<'EOF'
import sys, zipfile
root, ver = sys.argv[1:]
docs = [('LICENSE', 'LICENSE'), ('README.md', 'README.md'), ('TECHNICAL.md', 'TECHNICAL.md'), ('CHANGELOG.md', 'CHANGELOG.md')]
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
echo "packed build/release/xikeys-$ver.zip and xikeys-$ver-windower.zip"
