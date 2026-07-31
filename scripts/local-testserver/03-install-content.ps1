# 03-install-content.ps1 - DarkRP + ULib/ULX clones, repo addon junctions, mysqloo module. Run after 01 succeeds.
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$ErrorActionPreference = "Stop"

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$srv  = Join-Path $root "testserver\srv"
$gm   = Join-Path $srv "garrysmod"

if (-not (Test-Path (Join-Path $srv "srcds_win64.exe"))) {
    Write-Output "SRV_MISSING: run 01-install-server.ps1 first"
    exit 1
}

# Gamemode + admin mod: free, official repos. ULib before ULX is an install-order
# rule at boot, not clone time, but keep the order anyway for readability.
if (-not (Test-Path (Join-Path $gm "gamemodes\darkrp"))) {
    git clone --depth 1 https://github.com/FPtje/DarkRP (Join-Path $gm "gamemodes\darkrp")
}
if (-not (Test-Path (Join-Path $gm "addons\ulib"))) {
    git clone --depth 1 https://github.com/TeamUlysses/ulib (Join-Path $gm "addons\ulib")
}
if (-not (Test-Path (Join-Path $gm "addons\ulx"))) {
    git clone --depth 1 https://github.com/TeamUlysses/ulx (Join-Path $gm "addons\ulx")
}

# Junction the repo's two customisation addons in: live edits, no copy drift.
$repoAddons = @{
    "darkrpmodification" = (Join-Path $root "addons\darkrpmodification")
    "meridian"           = (Join-Path $root "addons\meridian")
}
foreach ($name in $repoAddons.Keys) {
    $link = Join-Path $gm "addons\$name"
    if (-not (Test-Path $link)) {
        cmd /c mklink /J "$link" "$($repoAddons[$name])" | Out-Null
    }
}

# mysqloo binary module (matches the x86-64 server)
$luabin = Join-Path $gm "lua\bin"
New-Item -ItemType Directory -Force $luabin | Out-Null
$dll = Join-Path $luabin "gmsv_mysqloo_win64.dll"
if (-not (Test-Path $dll)) {
    curl.exe -L -o $dll "https://github.com/FredyH/MySQLOO/releases/download/9.7.6/gmsv_mysqloo_win64.dll"
}

Write-Output "CONTENT_OK: darkrp, ulib, ulx cloned; junctions live; mysqloo installed"
