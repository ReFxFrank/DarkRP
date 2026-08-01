# Phase 0 — Server Setup Runbook

Purpose: exact steps to stand up the MERIDIAN srcds environment. Phase 0.
Everything here is idempotent — safe to re-run a step that half-completed.
Assumes a Linux host; substitute `_win64` binaries if the host is Windows.

---

## 0. Prerequisites (from Frank)

- SSH access to the game host, and the server root path
- A MySQL server reachable from the game host (host, port, admin credentials)
- Purchased addon zips from GmodStore (Phase 0 needs only **Anti-Crash**)
- A **Steam Web API key** (<https://steamcommunity.com/dev/apikey>) — the server
  cannot download Workshop content without it (passed as `-authkey`, §8). It is a
  secret: keep it in the host's launch script only, never in this repo.
- This repo cloned on the host (deploy method TBD in CLAUDE.md → Environment)

## 1. SteamCMD + srcds

```bash
steamcmd +force_install_dir /path/to/server +login anonymous +app_update 4020 validate +quit
```

App `4020` is the Garry's Mod dedicated server. To run the **x86-64 branch**
(recommended — several owned addons ship x86-64 fixes, and ULX/ULib are sourced
from GitHub specifically for theirs):

```bash
steamcmd +force_install_dir /path/to/server +login anonymous +app_update "4020 -beta x86-64" validate +quit
```

The quotes around `4020 -beta x86-64` are load-bearing: unquoted, SteamCMD's own
argument parser can eat `-beta` and silently install the public 32-bit branch
(Valve wiki-documented quirk). **Verify the branch took before continuing:**
`srcds_run_x64` must exist in the server root (or `grep betakey
steamapps/appmanifest_4020.acf` shows `x86-64`).

## 2. DarkRP + darkrpmodification

```bash
git clone https://github.com/FPtje/DarkRP /path/to/server/garrysmod/gamemodes/darkrp
```

Never edit anything inside `gamemodes/darkrp/`. Deploy this repo's
`addons/darkrpmodification/` and `addons/meridian/` into `garrysmod/addons/`.

## 3. ULib, then ULX — order is mandatory

ULX will not load without ULib already present. Source both from the TeamUlysses
GitHub repos (default branch), not the Workshop (Workshop copies lag on x86-64
fixes). Note: neither repo publishes GitHub *releases* — clone them (the brief's
"releases" phrasing is a known inaccuracy, flagged in the Phase 0 report):

```bash
git clone https://github.com/TeamUlysses/ulib /path/to/server/garrysmod/addons/ulib
git clone https://github.com/TeamUlysses/ulx  /path/to/server/garrysmod/addons/ulx
```

(If cloning isn't possible: Code → Download ZIP, and rename the extracted
`ulib-master/` → `ulib/`, `ulx-master/` → `ulx/`.)

Boot once and confirm the console shows ULib loading before ULX, with no errors.

## 4. Group ladder

Target ladder (lowest → highest), matching `MERIDIAN.Config.Core.GroupLadder`:

```
user → donator → vip → trialmod → moderator → admin → superadmin → owner
```

ULib ships with `user`, `operator`, `admin`, `superadmin` built in. From the
server console (or rcon):

```
ulx addgroup donator user
ulx addgroup vip donator
ulx addgroup trialmod vip
ulx addgroup moderator trialmod
ulx addgroup owner superadmin
```

Two adjustments stock commands can't make — do these in XGUI (`!menu` → Groups)
or by editing `garrysmod/data/ulib/groups.txt` **with the server stopped**:

- Re-parent `admin` to inherit from `moderator` (stock inheritance points elsewhere)
- `operator` is unused in our ladder — leave it or delete it; nothing may reference it

Then give Frank the top seat and verify (`adduserid` works with the player
offline; Frank's SteamID is `STEAM_0:0:201160430`):

```
ulx adduserid STEAM_0:0:201160430 owner
ulx who
```

⚠️ Verified on the local test server: offline edits to `groups.txt` load fine,
but prefer `ulx adduserid` over hand-editing `users.txt` — the current ULib
master has a KeyValues-serialization quirk (falls back to JSON for backups) and
hand-authored user entries proved unreliable to verify. Command-written entries
persist across restarts; that's the tested path.

Note for remote administration: the RCON listener binds the machine's LAN/public
IP, **not** 127.0.0.1 — `scripts/local-testserver/rcon.ps1` takes `-Address`.

Confirm ULX logging is on as the raw backstop (bLogs becomes the real logging
system in Phase 8): in `garrysmod/data/ulx/config.txt`, `logFile` must be `1`.

## 5. MySQL + mysqloo

On the MySQL server:

```sql
CREATE DATABASE meridian CHARACTER SET utf8mb4;
CREATE USER 'meridian'@'%' IDENTIFIED BY '<strong password>';
GRANT ALL PRIVILEGES ON meridian.* TO 'meridian'@'%';
```

On the game host:

1. Install the mysqloo module: <https://github.com/FredyH/MySQLOO/releases> →
   `gmsv_mysqloo_linux64.dll` (x86-64 branch) into `garrysmod/lua/bin/`
2. Copy `addons/meridian/lua/meridian/config/sv_database.lua.example` to
   `sv_database.lua` beside it and fill in real values. **Never commit that file.**
3. Optional now, decide by Phase 2: DarkRP's own persistence can also use MySQL —
   `addons/darkrpmodification/lua/darkrp_config/mysql.lua`

Boot and confirm the console shows `[MERIDIAN:db] Connected to MySQL`.

## 6. Anti-Crash

Extract Frank's GmodStore download into `garrysmod/addons/anti-crash/`
(exact folder name per the zip). Purchased addon — never edit its internals.

## 7. Map + content delivery + the 430 MB question

Map: `rp_downtown_tits_v2_modern` (Workshop). Delivery options:

- **Workshop collection (recommended for the map):** create a collection
  containing the map and launch with `+host_workshop_collection <id>` **plus
  `-authkey` (§8)** — without the API key the server downloads nothing from the
  Workshop. The currently-running workshop map is added to the client download
  list automatically, so the map needs no `resource.AddWorkshop` entry. Never
  pass a collection ID to `resource.AddWorkshop` — it accepts only individual
  addon file IDs (relevant from Phase 1+ for playermodels/ArcCW packs, one entry
  each). Steam's CDN handles the 430 MB far better than most FastDL hosts.
- **FastDL (for loose files):** bzip2 every served file, host on HTTP, set in
  server.cfg: `sv_downloadurl "http://<cdn>/garrysmod"`, `sv_allowupload 0`,
  `sv_allowdownload 0`.

**Measure first-join time — do not assume.** Protocol:

1. On a client that has never joined (or after deleting the map from
   `garrysmod/maps/` and clearing `garrysmod/downloads/`), time from clicking
   Connect to spawning in.
2. Record: connection type, minutes, and whether the download came from Workshop
   CDN or FastDL.
3. Acceptable: **under ~5 minutes on a 100 Mbps line.** If it misses, fix
   delivery before Phase 1 — a bad first join loses players at the loading screen.

## 8. Launch line + server.cfg

```bash
./srcds_run_x64 -game garrysmod -console -usercon \
  -authkey <steam_web_api_key> \
  +gamemode darkrp +map rp_downtown_tits_v2_modern +maxplayers 40 \
  +host_workshop_collection <collection_id>
```

Two parameters here are easy to get wrong and fail quietly:

- **`srcds_run_x64`, not `srcds_run`** — on the x86-64 branch, plain `srcds_run`
  boots the 32-bit binary, which cannot load `gmsv_mysqloo_linux64.dll` (the DB
  silently stays down). Windows host: `srcds_win64.exe`.
- **`-authkey`** — without it, `+host_workshop_collection` downloads nothing and
  the map never mounts.

Starter `server.cfg` in this directory: [server.cfg.example](server.cfg.example).

## 9. CAMI verification — check every one, assume nothing

ULib registers CAMI privileges, which is what lets the purchased admin-adjacent
addons find our groups. After each is installed (Frank supplies the files),
verify it actually resolves ULX groups — per addon:

| Addon | Verified how | Result |
|---|---|---|
| bWhitelist | Its group/rank settings list the full 8-group ladder | ☐ |
| bLogs | Log-view permission gated to `moderator`+ works; `user` denied | ☐ |
| AWarn3 | Warn permission gated to `trialmod`+ works; `user` denied | ☐ |
| Admin Popups | Popup send restricted to staff groups | ☐ |
| Billy's Admin Sits | Sit commands available to `trialmod`+, not `user` | ☐ |
| Billy's Physgun Enhancer | Enhanced physgun active for staff groups only | ☐ |

For each: exercise one gated action as a `moderator` test account and once as
`user`, confirm allow/deny matches the ladder. Tick the box only after both.

**Local test server results (2026-07-31):** all seven Phase 0 addons installed
and licensed (XEON DRM linked by Frank in-game, `Loaded [GAS] ...` for all
four). CAMI verified live via RCON: all 8 ladder groups registered
(`CAMI.GetUsergroups`), AWarn3's six `awarn_*` privileges registered and
auto-granted into ULX groups. GAS addons use their own rank system reading the
same usergroups. The moderator-vs-user allow/deny spot checks still need a
second test account — repeat them on the production box per the table above.
Known deferral: bLogs Discord webhooks need `gmsv_reqwest_win64.dll`
(gmodstore help article) — Phase 8 concern, warning is benign until then.

## 10. Phase 0 acceptance (brief §10)

- ☐ Server boots, zero Lua errors
- ☐ `[MERIDIAN:core] MERIDIAN v0.0.1 loaded (server)` in console
- ☐ Client connects, sees the same line client-side, zero Lua errors
- ☐ `[MERIDIAN:db] Connected to MySQL` in console
- ☐ Map loads with no missing content
- ☐ `ulx who` shows the 8-group ladder resolving correctly
- ☐ Every installed purchased addon passes §9 CAMI checks
- ☐ First-join time measured and recorded (§7)

## Known caveats to carry forward

- **ULib stores groups and bans in flat files** (`data/ulib/`), not MySQL. No
  cross-server rank sync exists; if refx.gg ever runs a second instance, ranks
  won't follow players without custom sync work. Noted, deliberately not solved.
- The map is labelled beta, last updated Oct 2022 — treat as final, plan no
  fixes from upstream.
