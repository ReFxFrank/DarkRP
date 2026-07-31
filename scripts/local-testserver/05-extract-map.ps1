# 05-extract-map.ps1 - Extracts map files from the workshop .gma into garrysmod/ (loose .gma did not mount on srcds).
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$ErrorActionPreference = "Stop"

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$gma  = Join-Path $root "testserver\srv\garrysmod\addons\rp_downtown_tits_v2_modern.gma"
$out  = Join-Path $root "testserver\srv\garrysmod"

function Read-CString([IO.BinaryReader]$br) {
    $sb = New-Object Text.StringBuilder
    while (($b = $br.ReadByte()) -ne 0) { [void]$sb.Append([char]$b) }
    $sb.ToString()
}

$fs = [IO.File]::OpenRead($gma)
$br = New-Object IO.BinaryReader($fs)

$ident = [Text.Encoding]::ASCII.GetString($br.ReadBytes(4))
if ($ident -ne "GMAD") { Write-Output "NOT_A_GMA: $ident"; exit 1 }

$ver = $br.ReadByte()
[void]$br.ReadUInt64()   # steamid
[void]$br.ReadUInt64()   # timestamp
if ($ver -gt 1) {
    do { $s = Read-CString $br } while ($s -ne "")   # required-content list
}
[void](Read-CString $br)  # name
[void](Read-CString $br)  # description
[void](Read-CString $br)  # author
[void]$br.ReadInt32()     # addon version

$entries = @()
while ($true) {
    $marker = $br.ReadUInt32()
    if ($marker -eq 0) { break }
    $entries += [pscustomobject]@{
        Name = (Read-CString $br)
        Size = $br.ReadInt64()
        Crc  = $br.ReadUInt32()
    }
}

$dataStart = $fs.Position
$offset = 0
foreach ($e in $entries) {
    if ($e.Name -notlike "maps/thumb/*") {
        $dest = Join-Path $out ($e.Name -replace "/", "\")
        New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
        $fs.Position = $dataStart + $offset
        $outFs = [IO.File]::Create($dest)
        $remaining = $e.Size
        $buf = New-Object byte[] (4MB)
        while ($remaining -gt 0) {
            $n = $fs.Read($buf, 0, [Math]::Min($buf.Length, $remaining))
            if ($n -le 0) { break }
            $outFs.Write($buf, 0, $n)
            $remaining -= $n
        }
        $outFs.Close()
        Write-Output ("EXTRACTED: {0} ({1} bytes)" -f $e.Name, $e.Size)
    }
    $offset += $e.Size
}

$br.Close()
$fs.Close()
Write-Output "EXTRACT_DONE"
