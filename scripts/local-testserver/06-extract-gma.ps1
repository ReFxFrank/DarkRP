# 06-extract-gma.ps1 - Extracts any GMA archive into a folder, preserving paths. Usage: .\06-extract-gma.ps1 -GmaPath x.gma -OutDir addons\name
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

param(
    [Parameter(Mandatory = $true)] [string]$GmaPath,
    [Parameter(Mandatory = $true)] [string]$OutDir
)

$ErrorActionPreference = "Stop"

function Read-CString([IO.BinaryReader]$br) {
    $sb = New-Object Text.StringBuilder
    while (($b = $br.ReadByte()) -ne 0) { [void]$sb.Append([char]$b) }
    $sb.ToString()
}

$fs = [IO.File]::OpenRead($GmaPath)
$br = New-Object IO.BinaryReader($fs)

$ident = [Text.Encoding]::ASCII.GetString($br.ReadBytes(4))
if ($ident -ne "GMAD") { Write-Output "NOT_A_GMA: $ident"; exit 1 }

$ver = $br.ReadByte()
[void]$br.ReadUInt64()
[void]$br.ReadUInt64()
if ($ver -gt 1) {
    do { $s = Read-CString $br } while ($s -ne "")
}
[void](Read-CString $br)
[void](Read-CString $br)
[void](Read-CString $br)
[void]$br.ReadInt32()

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
$count = 0
foreach ($e in $entries) {
    $dest = Join-Path $OutDir ($e.Name -replace "/", "\")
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
    $offset += $e.Size
    $count++
}

$br.Close()
$fs.Close()
Write-Output "EXTRACT_DONE: $count files -> $OutDir"
