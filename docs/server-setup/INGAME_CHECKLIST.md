# In-Game Setup Checklist — Frank's half

Everything that needs a human walking the map, kept current across phases.
Phase 1. Server: `connect 192.168.1.204` (owner rank). Tick items here and
commit as they're done.

## Phase 1 — zone capture walk

For **each** zone: stand at one corner of the area, aim at the floor, run
`meridian_zone_corner`. Walk to the diagonally opposite corner, aim at the
ceiling (gives the box height), run it again. Then `meridian_zone_box <id>`.
The console prints a line like `{ mins = Vector(...), maxs = Vector(...) },` —
paste it into that zone's `Boxes` in
[sh_config_zones.lua](../../addons/meridian/lua/meridian/config/sh_config_zones.lua)
(or hand the lines to Claude). A zone can have several boxes — L-shaped areas
are fine, capture them as two overlapping rectangles. `meridian_zone_at` tells
you what zone you're standing in, for checking your work after a restart.

- [ ] `docks` — include the pier and cargo area (Drop arrival, Phase 4)
- [ ] `mine` — under the forest
- [ ] `slums` — include the hobo building
- [ ] `main_street` — the shop strip; this sets premium door prices
- [ ] `pd` — whole police station; makes its doors unbuyable
- [ ] `underground` — sewers + tunnels (Drop escape routes, Phase 4)
- [ ] `forest`
- [ ] `hospital` — makes its doors unbuyable (outbreak hub later)
- [ ] `industrial` — include rooftop access
- [ ] `casino` · [ ] `nightclub` · [ ] `racing` — the new venues, 1.5–2× doors
- [ ] `residential` — apartments / hotel
- [ ] `arena` — event arena (staff events)

After pasting: restart, walk a few spots, `meridian_zone_at` to confirm, and
check the boot log line `[MERIDIAN:doors] N doors marked unownable` is nonzero.

## Phase 1 — spawns, safe zones, feel test

- [ ] Stand at each citizen spawn spot → `meridian_spawn_point` → paste lines
      into `sh_config_spawns.lua` (3–6 points around spawn is classic)
- [ ] SH Safe Zones (its own in-game tool): spawn, PD lobby, hospital, main
      shop strip
- [ ] **The acceptance test:** buy a door, build a keypad base (bKeypads),
      have someone raid it with the keypad cracker. Report anything that feels
      off — crack times, door prices, prop limits — for the tuning pass.

## Carried forward (any time)

- [ ] Permission spot checks with a second account: one gated action per admin
      addon as `moderator` (allowed) and as `user` (denied) — runbook §9 table
- [ ] Production spin-up on refx.gg when ready — runbook has the full path

## Done

- [x] XEON DRM licenses linked to the server (owner join, 2026-07-31)
- [x] Client connect + owner rank verified (2026-07-31)
