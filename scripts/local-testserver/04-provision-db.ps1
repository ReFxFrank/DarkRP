# 04-provision-db.ps1 - Starts local MariaDB (if down) and creates the meridian database + user.
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

$ErrorActionPreference = "Stop"

$root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$mdb  = Join-Path $root "testserver\mariadb"
$data = Join-Path $root "testserver\dbdata"
$port = 3316

function Test-DbUp {
    Test-NetConnection 127.0.0.1 -Port $port -InformationLevel Quiet -WarningAction SilentlyContinue
}

if (-not (Test-DbUp)) {
    # bind-address keeps the throwaway-credential test DB off the LAN
    Start-Process -FilePath (Join-Path $mdb "bin\mariadbd.exe") `
        -ArgumentList "--defaults-file=`"$data\my.ini`"", "--bind-address=127.0.0.1", "--console" `
        -WindowStyle Hidden
    foreach ($i in 1..30) {
        Start-Sleep -Seconds 1
        if (Test-DbUp) { break }
    }
}

if (-not (Test-DbUp)) {
    Write-Output "DB_START_FAILED: nothing listening on $port after 30s"
    exit 1
}

$sql = @"
CREATE DATABASE IF NOT EXISTS meridian CHARACTER SET utf8mb4;
CREATE USER IF NOT EXISTS 'meridian'@'localhost' IDENTIFIED BY 'meridian-local-test';
CREATE USER IF NOT EXISTS 'meridian'@'127.0.0.1' IDENTIFIED BY 'meridian-local-test';
GRANT ALL PRIVILEGES ON meridian.* TO 'meridian'@'localhost';
GRANT ALL PRIVILEGES ON meridian.* TO 'meridian'@'127.0.0.1';
FLUSH PRIVILEGES;
"@

& (Join-Path $mdb "bin\mariadb.exe") -h 127.0.0.1 -P $port -u root -pmeridian-root-local -e $sql
if ($LASTEXITCODE -ne 0) {
    Write-Output "PROVISION_FAILED (exit $LASTEXITCODE)"
    exit 1
}

Write-Output "DB_OK: meridian database and user ready on 127.0.0.1:$port"
