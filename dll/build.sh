#!/bin/bash
# Builds Windower 4's DLL, build/xikeys-<version>-windower.dll (32-bit, for FFXI): dll/xikeys.c as a Lua C module
# (windower/lua_module.c) calling Lua through Windower's LuaCore.dll, by an import library made from windower/luacore.def;
# and build/test_wmodule.exe, which runs it in Windower's own Lua outside the game. Ashita's build has no DLL.
# Run in WSL (MinGW): ./build.sh [<version>] (by default the committed one, addon/xikeys/xikeys.lua's; tools\install.ps1
# gives it the build's, tools/xiver.py build). Warnings are errors (-Werror), here and in CI (tools/ci.sh).
set -e
here="$(cd "$(dirname "$0")" && pwd)"
v="${1:-$(sed -n "s/^addon.version *= *'\([^']*\)'.*/\1/p" "$here/../addon/xikeys/xikeys.lua")}"
[ -n "$v" ] || { echo "no version"; exit 1; }
mkdir -p "$here/../build"
i686-w64-mingw32-dlltool -d "$here/windower/luacore.def" -l "$here/../build/libluacore.a" -D LuaCore.dll
# (no build time in the file and a fixed image base: the same source gives the same bytes, so tools\install.ps1 sees a
# rebuild of the same version as the DLL already there, which a running Windower keeps open; and a local release.sh
# and GitHub's give the same SHA-256. As xihdui's and ximap's; Windows still moves it where that address is taken)
i686-w64-mingw32-gcc -O2 -Wall -Werror -shared -static-libgcc -s -Wl,--no-insert-timestamp,--image-base=0x6d000000 -o "$here/../build/xikeys-$v-windower.dll" "$here/windower/lua_module.c" "$here/../build/libluacore.a" -Wl,--kill-at
i686-w64-mingw32-gcc -O1 -Wall -Werror -Wl,--no-insert-timestamp -o "$here/../build/test_wmodule.exe" "$here/../tests/test_wmodule.c"
echo "built build/xikeys-$v-windower.dll and build/test_wmodule.exe"
