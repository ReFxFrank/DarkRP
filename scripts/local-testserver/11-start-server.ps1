# 11-start-server.ps1 - Launches the local test srcds (x86-64) with console logging to garrysmod/console.log.
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$srv  = Join-Path $root "testserver\srv"

& (Join-Path $srv "srcds_win64.exe") -console -condebug -game garrysmod `
    +gamemode darkrp +map rp_downtown_tits_v2_modern +maxplayers 40
