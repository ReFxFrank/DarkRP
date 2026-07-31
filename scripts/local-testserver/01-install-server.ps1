# 01-install-server.ps1 - Downloads SteamCMD and installs the GMod dedicated server (x86-64) into testserver/srv.
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$ErrorActionPreference = "Stop"

$root        = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$steamcmdDir = Join-Path $root "testserver\steamcmd"
$srv         = Join-Path $root "testserver\srv"

New-Item -ItemType Directory -Force $steamcmdDir | Out-Null

$exe = Join-Path $steamcmdDir "steamcmd.exe"
if (-not (Test-Path $exe)) {
    $zip = Join-Path $steamcmdDir "steamcmd.zip"
    curl.exe -L -o $zip "https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip"
    Expand-Archive $zip -DestinationPath $steamcmdDir -Force
}

# First run self-updates SteamCMD
& $exe +quit

# "Missing configuration" on a cold steamcmd is common; refresh app info and retry,
# alternating quoted/unquoted branch syntax (different steamcmd builds prefer different
# forms). The artifact check below catches a silent public-branch install either way.
$x64exe = Join-Path $srv "srcds_win64.exe"
for ($attempt = 1; $attempt -le 4; $attempt++) {
    Write-Output "=== app_update attempt $attempt ==="
    if ($attempt % 2 -eq 1) {
        & $exe +force_install_dir $srv +login anonymous +app_info_update 1 +app_update "4020 -beta x86-64" validate +quit
    } else {
        & $exe +force_install_dir $srv +login anonymous +app_info_update 1 +app_update 4020 -beta x86-64 validate +quit
    }
    if (Test-Path $x64exe) { break }
    Start-Sleep -Seconds 10
}

# Exit codes from steamcmd are unreliable - verify by artifact
if (Test-Path $x64exe) {
    Write-Output "INSTALL_OK: srcds_win64.exe present (x86-64 branch confirmed)"
} else {
    Write-Output "INSTALL_FAILED: srcds_win64.exe missing (wrong branch or incomplete download)"
    exit 1
}
