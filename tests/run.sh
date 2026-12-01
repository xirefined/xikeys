#!/bin/bash
# The Lua tests and a syntax check of every addon file (Linux and WSL: needs luajit): Ashita's build and Windower's.
# (The version tool's tests are python3 tools/test_xiver.py's; tools/ci.sh runs these and builds the DLL.)
# (The Windower DLL's own test, build/test_wmodule.exe, needs Windows and Windower: tools\install.ps1 runs it.)
cd "$(dirname "$0")/.."
fail=0
files=$(git ls-files 'addon/*.lua' 'windower/*.lua' 2>/dev/null)
[ -n "$files" ] || files=$(find addon windower -name '*.lua')
for f in $files; do luajit -e "assert(loadfile([[$f]]))" || fail=1; done
cd tests && for t in test_core test_addon test_windower lua51_check test_xireport; do luajit $t.lua || fail=1; done
exit $fail
