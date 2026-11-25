# Checks xikeys's Lua (in WSL, LuaJIT) and copies the addon into Ashita's addons\xikeys. Loading it is your
# step: /addon load xikeys
#   .\tools\install.ps1 [-Ashita <ashita folder>]
# The Ashita folder defaults to XIKEYS_ASHITA, from the environment or local.env (not committed).
param([string]$Ashita = $env:XIKEYS_ASHITA)
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$local = Join-Path $root 'local.env'
if (-not $Ashita -and (Test-Path $local)) {
    $m = Select-String -Path $local -Pattern '^XIKEYS_ASHITA=(.+)$'
    if ($m) { $Ashita = $m.Matches[0].Groups[1].Value.Trim() }
}
if (-not $Ashita) { throw 'no Ashita folder: pass -Ashita <folder>, or set XIKEYS_ASHITA (in local.env or the environment)' }
$lua = "$root\addon\xikeys\xikeys.lua"
$version = (Select-String -Path $lua -Pattern "addon.version\s*=\s*'([^']+)'").Matches[0].Groups[1].Value
Push-Location "$root\addon\xikeys"
try {
    foreach ($f in 'xikeys.lua', 'xikeys_core.lua', 'xiupdate.lua', 'xireport.lua') {
        wsl -e luajit -e "assert(loadfile([[$f]]))"
        if ($LASTEXITCODE) { throw "syntax error in $f" }
    }
} finally { Pop-Location }
Push-Location "$root\tests"
try {
    wsl -e luajit test_core.lua | Out-Null
    if ($LASTEXITCODE) { throw 'tests failed (tests\test_core.lua)' }
    wsl -e luajit test_xireport.lua | Out-Null
    if ($LASTEXITCODE) { throw 'report test failed (tests\test_xireport.lua)' }
} finally { Pop-Location }
$dest = Join-Path $Ashita 'addons\xikeys'
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Copy-Item $lua, "$root\addon\xikeys\xikeys_core.lua", "$root\addon\xikeys\xiupdate.lua", "$root\addon\xikeys\xireport.lua" $dest -Force
"xikeys $version installed in $dest"
