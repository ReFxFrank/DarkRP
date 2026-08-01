# 20-sync-motd.ps1 - Renders docs/rules/BASE_BUILDING_RULES.md into the ULX MOTD (data/ulx/motd.txt).
# Phase 1. Re-run after every rules edit. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$ErrorActionPreference = "Stop"

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$src  = Join-Path $root "docs\rules\BASE_BUILDING_RULES.md"
$dest = Join-Path $root "testserver\srv\garrysmod\data\ulx\motd.txt"

$lines = Get-Content $src -Encoding UTF8
$out = New-Object System.Collections.Generic.List[string]

foreach ($line in $lines) {
    # Skip the doc-keeping preamble lines (publish note)
    if ($line -match "^Player-facing|^enforced|^in code where") { continue }

    $t = $line
    $t = $t -replace [char]0x2014, "-"             # em dash
    $t = $t -replace [char]0x2013, "-"             # en dash
    $t = $t -replace [char]0x26A0, "!"             # warning sign
    $t = $t -replace [char]0xFE0F, ""              # emoji variation selector
    $t = $t -replace "^#+\s*", ""                 # headers -> plain
    $t = $t -replace "\*\*", ""                    # bold markers
    $t = $t -replace "\*", ""                      # italics
    $t = $t -replace "\[([^\]]+)\]\([^\)]+\)", '$1'  # links -> text
    if ($line -match "^#") { $t = $t.ToUpper() }
    $out.Add($t)
}

$out | Out-File $dest -Encoding ASCII
Write-Output "MOTD_SYNCED: $dest ($($out.Count) lines)"
