# Checks xikeys's Lua (in WSL, LuaJIT), runs the tests and copies the addon into Ashita's addons\xikeys, or Windower's
# (Windower\addons\xikeys: the files windower\MANIFEST lists, with its DLL, built first in WSL with MinGW). Loading it
# is your step:
#   /addon load xikeys       on Ashita
#   //lua load xikeys        on Windower
#   .\tools\install.ps1 [-Ashita <ashita folder>]        (with XIKEYS_WINDOWER set: Windower's too)
#   .\tools\install.ps1 -AshitaOnly                      (Ashita only, XIKEYS_WINDOWER or not)
#   .\tools\install.ps1 -Windower <Windower folder>      (Windower only; add -Ashita for both)
# The folders default to XIKEYS_ASHITA and XIKEYS_WINDOWER, from the environment or local.env (not committed). Install
# both loaders from one run, never two: the build's version comes from git, and a commit landing between two runs names
# the second's files with another version (ximap's install did, 2026-12-01). One run computes it once, builds and checks
# everything first, then installs both.
param([string]$Ashita = $env:XIKEYS_ASHITA, [string]$Windower = '', [switch]$AshitaOnly)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$local = Join-Path $root 'local.env'
if ($AshitaOnly -and $Windower -ne '') { throw '-AshitaOnly and -Windower: one or the other' }
$conf = @{}                                       # (local.env: KEY=value lines; the environment's own come first)
if (Test-Path $local) {
    foreach ($m in Select-String -Path $local -Pattern '^(XIKEYS_[A-Z]+)=(.+)$') { $conf[$m.Matches[0].Groups[1].Value] = $m.Matches[0].Groups[2].Value.Trim() }
}
if (-not $Ashita) { $Ashita = $conf['XIKEYS_ASHITA'] }
$both = $PSBoundParameters.ContainsKey('Ashita')  # (-Windower with -Ashita: both)
$toAshita = $Windower -eq '' -or $both
if ($Windower -eq '' -and -not $AshitaOnly) {     # (a plain run, or -Ashita alone: Windower's too where its folder is set)
    if ($env:XIKEYS_WINDOWER) { $Windower = $env:XIKEYS_WINDOWER } elseif ($conf['XIKEYS_WINDOWER']) { $Windower = $conf['XIKEYS_WINDOWER'] }
}
if ($toAshita -and -not $Ashita) { throw 'no Ashita folder: pass -Ashita <folder>, or set XIKEYS_ASHITA (in local.env or the environment)' }
# (this checkout's build: the release, or between releases the release and a fourth number from git, never committed:
# tools\xiver.py build, which also checks both entries agree. It names the DLL and goes into the copies installed, both
# loaders' from this one value)
$xiver = Join-Path $root 'tools\xiver.py'
$version = "$(python -I $xiver build)".Trim()
if ($LASTEXITCODE -or -not $version) { throw 'tools\xiver.py build failed (it needs Python 3, and git for a build number)' }
Push-Location "$root\tests"
try {
    foreach ($d in 'addon', 'windower') {
        foreach ($f in Get-ChildItem "..\$d\xikeys\*.lua") {
            wsl -e luajit -e "assert(loadfile([[../$d/xikeys/$($f.Name)]]))"
            if ($LASTEXITCODE) { throw "syntax error in $d\xikeys\$($f.Name)" }
        }
    }
    foreach ($t in 'test_core.lua', 'test_addon.lua', 'test_windower.lua', 'lua51_check.lua', 'test_xireport.lua') {
        wsl -e luajit $t | Out-Null
        if ($LASTEXITCODE) { throw "test failed (tests\$t)" }
    }
} finally { Pop-Location }
# (Windower's DLL built and checked before anything is copied: a run that fails installs neither loader)
if ($Windower -ne '') {
    Push-Location $root
    try { wsl -e bash dll/build.sh $version; if ($LASTEXITCODE) { throw 'the DLL did not build (dll\build.sh, WSL with MinGW)' } } finally { Pop-Location }
    $dll = "$root\build\xikeys-$version-windower.dll"
    if (Test-Path "$Windower\plugins\LuaCore.dll") {   # (the DLL through Windower's own Lua, outside the game)
        Push-Location "$root\tests"
        try {
            & "$root\build\test_wmodule.exe" $Windower $dll | Out-Null
            if ($LASTEXITCODE) { throw 'Windower module test failed (build\test_wmodule.exe; run it from tests\ to see why)' }
        } finally { Pop-Location }
    }
}
# (Windower's DLL first, before any file of either loader: it is the one copy that can fail, when a running Windower
# has a DLL of that name loaded and it differs. Failing here leaves both installs as they were, whole. One of the same
# version and bytes is left as it is: dll\build.sh makes the same bytes from the same source)
if ($Windower -ne '') {
    $dest = Join-Path $Windower 'addons\xikeys'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    $to = Join-Path $dest "xikeys-$version-windower.dll"
    if (-not ((Test-Path $to) -and (Get-FileHash $to).Hash -eq (Get-FileHash $dll).Hash)) {
        try { Copy-Item $dll $to -Force }
        catch { throw "$to could not be replaced (Windower has it loaded: //lua unload xikeys, then run this again). Nothing was installed." }
    }
}
if ($toAshita) {
    $dest = Join-Path $Ashita 'addons\xikeys'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($f in 'xikeys.lua', 'xikeys_core.lua', 'xk_app.lua', 'xk_host_ashita.lua', 'xiupdate.lua', 'xireport.lua') {
        Copy-Item "$root\addon\xikeys\$f" $dest -Force
    }
    python -I $xiver stamp $version (Join-Path $dest 'xikeys.lua')   # (the copy's version: this build's)
    if ($LASTEXITCODE) { throw 'tools\xiver.py stamp failed' }
    "xikeys $version installed in $dest"
}
if ($Windower -ne '') {
    $dest = Join-Path $Windower 'addons\xikeys'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    foreach ($p in Get-Content "$root\windower\MANIFEST") {
        $p = $p.Trim().Replace('{ver}', $version)
        if ($p -eq '') { continue }
        if ($p -like '*.dll') { continue }           # (copied first, above)
        $to = Join-Path $dest (Split-Path $p -Leaf)
        Copy-Item (Join-Path $root $p) $to -Force
    }
    python -I $xiver stamp $version (Join-Path $dest 'xikeys.lua')
    if ($LASTEXITCODE) { throw 'tools\xiver.py stamp failed' }
    # (other versions' DLLs: one Windower still has loaded cannot be deleted, and is the next install's to delete)
    foreach ($old in Get-ChildItem $dest -Filter 'xikeys-*-windower.dll') {
        if ($old.Name -ne "xikeys-$version-windower.dll") { try { Remove-Item $old.FullName -Force -ErrorAction Stop } catch {} }
    }
    "xikeys $version (Windower) installed in $dest"
}
