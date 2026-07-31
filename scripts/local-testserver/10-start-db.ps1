# 10-start-db.ps1 - Starts the portable MariaDB for a test session (idempotent; safe if already up).
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$mdb  = Join-Path $root "testserver\mariadb"
$data = Join-Path $root "testserver\dbdata"
$port = 3316

if (Test-NetConnection 127.0.0.1 -Port $port -InformationLevel Quiet -WarningAction SilentlyContinue) {
    Write-Output "DB already up on $port"
    exit 0
}

Start-Process -FilePath (Join-Path $mdb "bin\mariadbd.exe") `
    -ArgumentList "--defaults-file=`"$data\my.ini`"", "--bind-address=127.0.0.1", "--console" `
    -WindowStyle Hidden
Write-Output "MariaDB starting on 127.0.0.1:$port"
