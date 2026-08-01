# Local Test Server — Windows

Purpose: how the in-repo test environment works. Phase 0.
Everything lives in `testserver/` (gitignored). Production is refx.gg — see
[PHASE0_SERVER_SETUP.md](PHASE0_SERVER_SETUP.md).

## What's installed

| Piece | Where | Detail |
|---|---|---|
| GMod DS (x86-64) | `testserver/srv/` | SteamCMD app 4020, beta `x86-64`, `srcds_win64.exe` |
| DarkRP | `srv/garrysmod/gamemodes/darkrp/` | FPtje git clone — never edit |
| ULib + ULX | `srv/garrysmod/addons/` | TeamUlysses git clones |
| darkrpmodification | junction → repo `addons/darkrpmodification` | live edits, no copying |
| meridian | junction → repo `addons/meridian` | live edits, no copying |
| Map | `srv/garrysmod/maps/` | BSP extracted from workshop GMA (`05-extract-map.ps1`) — loose `.gma` in `addons/` does **not** mount on srcds |
| MariaDB 11.8 LTS | `testserver/mariadb/` + `dbdata/` | portable, `127.0.0.1:3316`, DB `meridian` |
| mysqloo 9.7.6 | `srv/garrysmod/lua/bin/gmsv_mysqloo_win64.dll` | matches the 64-bit server |

## Daily loop

```bash
powershell -ExecutionPolicy Bypass -File scripts/local-testserver/10-start-db.ps1
```

```bash
powershell -ExecutionPolicy Bypass -File scripts/local-testserver/11-start-server.ps1
```

### Joining from the game client

`connect` must be typed in the **Garry's Mod client console**, in the game —
the black srcds window is the *server's* console and silently ignores it.

1. One-time: subscribe to the map so the client has it (this server doesn't
   serve downloads): <https://steamcommunity.com/sharedfiles/filedetails/?id=2879899118>
2. One-time: Options → Keyboard → Advanced → **Enable Developer Console**
3. Press `` ` `` at the main menu and type `connect 192.168.1.204` — you should
   see "Connecting to…" immediately.

⚠️ Use the **LAN IP, never 127.0.0.1**: srcds orients itself around the LAN
address and does not answer game queries or RCON on loopback (verified with an
A2S probe — loopback times out, the LAN IP answers). If the PC's DHCP address
changes, the boot log's `Network: IP ...` line has the current one.

## RCON from PowerShell

```bash
powershell -ExecutionPolicy Bypass -File scripts/local-testserver/rcon.ps1 -Address 192.168.1.204 -Command "status"
```

- The listener binds the **LAN IP**, not 127.0.0.1 — pass `-Address` accordingly.
- Source's console splits on `;` — keep `lua_run` one-liners semicolon-free.
- Password is `rcon_password` in `srv/garrysmod/cfg/server.cfg`.

## Facts learned the hard way (all verified this session)

- SteamCMD one-shot installs need the quoted form `+app_update "4020 -beta x86-64"`;
  cold caches also throw `Missing configuration` — retry after `+app_info_update 1`.
- A workshop map `.gma` dropped into `addons/` is silently ignored by srcds;
  extract the BSP (script 05) instead. Anonymous `workshop_download_item 4000 <id>`
  worked for the 430 MB map — no Steam Web API key needed locally.
- `srcds_win64.exe` detaches from its launching shell — check `Get-Process
  srcds_win64` for truth, and beware two instances: the second binds 27016+
  silently. Stop with `Stop-Process -Name srcds_win64` (hard kill skips ULib
  saves — fine for stale instances, use rcon `quit` for a graceful stop).
- ULX group ladder + owner entry verified persistent across restart:
  `user → donator → vip → trialmod → moderator → admin → superadmin → owner`,
  Frank (`STEAM_0:0:201160430`) = `owner`. Prefer `ulx adduserid` over editing
  `data/ulib/users.txt` by hand.

## Purchased addons (Phase 0 set — installed 2026-07-31)

Zips staged in gitignored `vendor/gmodstore/`, extracted into `srv/garrysmod/addons/`:
`z_anticrash_v1.5.1` · `awarn3` · `admin-popups` · `gmodadminsuite-jobwhitelist-1.3.5`
· `gmodadminsuite-logging-2.4.8` · `gmodadminsuite-adminsits-2.0.2` ·
`gmodadminsuite-adminphysgun-2.0.1` · `xeon-drm-dll` (shipped DRM loader).

Supporting pieces per the authors' INSTALLATION.txt:
- `gmodadminsuite/` — base suite, Workshop item 1595332211 (anonymous SteamCMD + script 06)
- `gmodadminsuite-config/` — free GitHub clone
- **XEON DRM binary** `gmsv_xeon_drm_win64.dll` → `srv/garrysmod/lua/bin/` — download
  requires Steam sign-in at <https://xeon.network/download> (Frank's account)
- **License activation is in-game** (Frank joins, follows on-screen DRM prompts), then restart

## Rebuild from nothing

Run scripts 01 → 02 → 03 → 04 → 05 in order, then the daily loop. Deleting
`testserver/` entirely and re-running is always safe — nothing in it is
hand-maintained except `srv/garrysmod/cfg/server.cfg` and `data/ulib/`.
