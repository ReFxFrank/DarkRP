# Phase 1 Report — Classic Foundation

Written 2026-07-31. **Code layer complete and verified; the phase stays open**
until the in-game half is done (zone capture walk + the raid feel test that is
Phase 1's actual acceptance bar).

## What was built

- **Addons installed and licensed** (test server): `bKeypads 4.1.2` (with its
  keypad-cracker raid tool) and `SH Safe Zones 1.1.2`. bKeypads was already
  covered by Frank's XEON license link — `Loaded Billy's Keypads` at boot.
- **Zone system** — 14-zone registry in [sh_config_zones.lua](../../addons/meridian/lua/meridian/config/sh_config_zones.lua)
  (the brief's 9 navigation zones + casino, nightclub, racing, residential,
  arena), `MERIDIAN.GetZoneAt/GetZone/GetZoneName`, display names in lang.
- **Capture tools (print-only)** — `meridian_zone_corner` / `meridian_zone_box
  <id>` / `meridian_zone_at` and `meridian_spawn_point`: staff commands that
  print paste-ready config lines to console. Runtime never writes config — the
  Lua files stay the single source of truth.
- **Door layer** — zone-multiplier pricing on DarkRP's `getDoorCost` hook
  (slums 0.5 → casino/nightclub 2.0), unownable public buildings (PD, hospital,
  arena) applied at `InitPostEntity`/`PostCleanupMap`, filtered to genuinely
  keys-ownable door classes.
- **Spawn layer** — spawn-point config + arrest-safe `PlayerSpawn` application;
  stock map spawns until points are captured.
- **FPP tuning** — three deliberate overrides (anti prop-inside-prop spawn,
  freeze disconnected props, 5-min reconnect grace) applied after
  `DarkRPDBInitialized` through FPP's own persisted path.
- **Published rules** — [BASE_BUILDING_RULES.md](../rules/BASE_BUILDING_RULES.md)
  carrying every §6.1 bullet, breakable windows called out hard.

## Verification

20-agent adversarial review (3 lenses → per-finding verification, checked
against the actual DarkRP source in the test server). **6 confirmed findings,
all fixed** (commit `78d7964`) — headline: the FPP override applied at
`InitPostEntity+5s` would silently lose a race against FPP's async MySQL
settings restore on the production topology while logging success; the local
SQLite test server structurally could not reproduce it. Also caught: missing
`spawns` scope item, decorative-door classes corrupting the ownability
diagnostic, a rules-doc wording drift that changed the raid cooldown's meaning.
Two dramatic-sounding findings (brush doors at origin `0,0,0`) were **refuted**
by a verifier that parsed the shipped BSP's entity lump — every door on this
map carries a real origin.

## Open — needs Frank in-game (the server is up)

1. **Zone capture walk** — for each zone: `meridian_zone_corner` at one floor
   corner, again at the diagonally opposite corner (aim at the ceiling for
   height), then `meridian_zone_box <id>`. Paste the printed lines into
   `sh_config_zones.lua`. Zone ids: `arena casino docks forest hospital
   industrial main_street mine nightclub pd racing residential slums
   underground`. Until boxes exist, door pricing/ownability is inert by design.
2. **Spawn points** — stand at each desired citizen spawn, `meridian_spawn_point`,
   paste the lines into `sh_config_spawns.lua`.
3. **SH Safe Zones** — create zones in-game (its own tool/data) at: spawn, PD
   lobby, hospital, main shop strip.
4. **The acceptance test** — buy a door, build a keypad base with bKeypads,
   have someone raid it (keypad cracker). *"This is the game — it must feel
   good before anything else is built."*

## Deliberately not done

- No economy, printers, jobs, Heat — Phases 2/3/5.
- bKeypads pricing/crack-time tuning waits for the feel test.
- Raid-cooldown code enforcement: staff-enforced for now, coded later per brief.
