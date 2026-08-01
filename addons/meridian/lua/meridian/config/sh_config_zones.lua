-- sh_config_zones.lua — The zone registry: every named area of the map, with its bounding boxes.
-- Phase 1.

MERIDIAN.Config = MERIDIAN.Config or {}

-- Sorted by Id. LangKey resolves the display name in lang/en.lua.
-- Boxes: axis-aligned, { mins = Vector(...), maxs = Vector(...) } — a zone may
-- have several. Capture them in-game with `meridian_zone_corner` (twice) then
-- `meridian_zone_box <id>` (staff, world/sv_zone_tool.lua): the tool PRINTS a
-- paste-ready line for this file and writes nothing itself. This file is the
-- single source of truth; empty Boxes simply means the zone is unmapped so far.
MERIDIAN.Config.Zones = {
    { Id = "arena",       LangKey = "zone_arena",       Boxes = {} },
    { Id = "casino",      LangKey = "zone_casino",      Boxes = {} },
    { Id = "docks",       LangKey = "zone_docks",       Boxes = {} },
    { Id = "forest",      LangKey = "zone_forest",      Boxes = {} },
    { Id = "hospital",    LangKey = "zone_hospital",    Boxes = {} },
    { Id = "industrial",  LangKey = "zone_industrial",  Boxes = {} },
    { Id = "main_street", LangKey = "zone_main_street", Boxes = {} },
    { Id = "mine",        LangKey = "zone_mine",        Boxes = {} },
    { Id = "nightclub",   LangKey = "zone_nightclub",   Boxes = {} },
    { Id = "pd",          LangKey = "zone_pd",          Boxes = {} },
    { Id = "racing",      LangKey = "zone_racing",      Boxes = {} },
    { Id = "residential", LangKey = "zone_residential", Boxes = {} },
    { Id = "slums",       LangKey = "zone_slums",       Boxes = {} },
    { Id = "underground", LangKey = "zone_underground", Boxes = {} },
}
