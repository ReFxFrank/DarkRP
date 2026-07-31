# rcon.ps1 - Minimal Source RCON client for the local test server. Usage: .\rcon.ps1 -Command "status"
# Phase 0. ASCII only: PowerShell 5.1 misreads BOM-less UTF-8 as ANSI.

param(
    [Parameter(Mandatory = $true)] [string]$Command,
    # srcds does not answer RCON on loopback - use the LAN IP (boot log: "Network: IP ...")
    [string]$Address  = "192.168.1.204",
    [int]$Port        = 27015,
    [string]$Password = "meridian-local-rcon"
)

$ErrorActionPreference = "Stop"

function Send-Packet($stream, [int]$id, [int]$type, [string]$body) {
    $bodyBytes = [Text.Encoding]::ASCII.GetBytes($body)
    $size = 4 + 4 + $bodyBytes.Length + 2
    $buf = New-Object IO.MemoryStream
    $w = New-Object IO.BinaryWriter($buf)
    $w.Write([int]$size); $w.Write([int]$id); $w.Write([int]$type)
    $w.Write($bodyBytes); $w.Write([byte]0); $w.Write([byte]0)
    $bytes = $buf.ToArray()
    $stream.Write($bytes, 0, $bytes.Length)
}

function Read-Packet($stream) {
    $r = New-Object IO.BinaryReader($stream)
    $size = $r.ReadInt32()
    $id = $r.ReadInt32()
    $type = $r.ReadInt32()
    $bodyLen = $size - 10
    $body = ""
    if ($bodyLen -gt 0) {
        $body = [Text.Encoding]::ASCII.GetString($r.ReadBytes($bodyLen))
    }
    $r.ReadBytes(2) | Out-Null
    @{ Id = $id; Type = $type; Body = $body }
}

$client = New-Object Net.Sockets.TcpClient
$client.Connect($Address, $Port)
$client.ReceiveTimeout = 5000
$stream = $client.GetStream()

Send-Packet $stream 1 3 $Password
$auth = Read-Packet $stream
if ($auth.Type -eq 0) { $auth = Read-Packet $stream }   # some servers send an empty RESPONSE_VALUE first
if ($auth.Id -eq -1) { Write-Output "RCON_AUTH_FAILED"; exit 1 }

Send-Packet $stream 2 2 $Command
Start-Sleep -Milliseconds 500
while ($stream.DataAvailable -or $client.Available -gt 0) {
    $resp = Read-Packet $stream
    if ($resp.Body.Length -gt 0) { Write-Output $resp.Body }
    Start-Sleep -Milliseconds 200
}

$client.Close()
