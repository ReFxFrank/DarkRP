# 02-install-mariadb.ps1 - Downloads portable MariaDB 11.8 LTS into testserver/mariadb and initializes the data dir.
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$ErrorActionPreference = "Stop"

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$ts   = Join-Path $root "testserver"
$mdb  = Join-Path $ts "mariadb"
$data = Join-Path $ts "dbdata"
$ver  = "11.8.8"
$port = 3316   # non-default on purpose: never collides with an existing MySQL

New-Item -ItemType Directory -Force $ts | Out-Null

if (-not (Test-Path (Join-Path $mdb "bin\mariadbd.exe"))) {
    $zip = Join-Path $ts "mariadb.zip"
    curl.exe -L -o $zip "https://downloads.mariadb.org/rest-api/mariadb/$ver/mariadb-$ver-winx64.zip"
    Expand-Archive $zip -DestinationPath $ts -Force
    if (Test-Path $mdb) { Remove-Item -Recurse -Force $mdb }
    Rename-Item (Join-Path $ts "mariadb-$ver-winx64") "mariadb"
    Remove-Item $zip
}

if (-not (Test-Path (Join-Path $data "mysql"))) {
    & (Join-Path $mdb "bin\mariadb-install-db.exe") --datadir=$data --port=$port --password=meridian-root-local
    if ($LASTEXITCODE -ne 0) {
        Write-Output "INITDB_FAILED (exit $LASTEXITCODE)"
        exit 1
    }
}

Write-Output "MARIADB_OK: binaries in $mdb, data in $data, port $port"
