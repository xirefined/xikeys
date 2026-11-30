#!/bin/bash
# The Lua tests and a syntax check of every addon file (Linux and WSL: needs luajit): Ashita's build and Windower's;
# and the version tool's (tools/test_version.py, Python 3).
# (The Windower DLL's own test, build/test_wmodule.exe, needs Windows and Windower: tools\install.ps1 runs it.)
cd "$(dirname "$0")/.."
fail=0
files=$(git ls-files 'addon/*.lua' 'windower/*.lua' 2>/dev/null)
[ -n "$files" ] || files=$(find addon windower -name '*.lua')
for f in $files; do luajit -e "assert(loadfile([[$f]]))" || fail=1; done
cd tests && for t in test_core test_addon test_windower lua51_check test_xireport; do luajit $t.lua || fail=1; done
cd .. && { py=python3; command -v python3 >/dev/null || py=python; $py tools/test_version.py || fail=1; }
exit $fail
