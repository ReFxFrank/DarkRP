-- en.lua — Every player-facing string, keyed and sorted. Logic files call MERIDIAN.L, never a literal.
-- Phase 0.

MERIDIAN.Lang = {
    -- Keep keys sorted alphabetically.
    zone_arena       = "Event Arena",
    zone_casino      = "The Casino",
    zone_docks       = "The Docks",
    zone_forest      = "The Forest",
    zone_hospital    = "The Hospital",
    zone_industrial  = "Industrial",
    zone_main_street = "Main Street",
    zone_mine        = "The Mine",
    zone_nightclub   = "The Nightclub",
    zone_pd          = "The PD",
    zone_racing      = "The Race Track",
    zone_residential = "Residential",
    zone_slums       = "The Slums",
    zone_underground = "The Underground",

    spawntool_point_printed = "Spawn point printed to console - paste it into sh_config_spawns.lua",

    zonetool_at            = "You are in: %s",
    zonetool_bad_zone      = "Unknown zone id '%s' - see sh_config_zones.lua",
    zonetool_box_printed   = "Box for '%s' printed to console - paste it into sh_config_zones.lua",
    zonetool_corner_set    = "Corner %d set at %d, %d, %d",
    zonetool_need_two      = "Capture two corners first with meridian_zone_corner",
    zonetool_no_zone       = "no zone (unmapped)",
}

-- Looks up a lang key, formatting extra arguments into it. Falls back to the key
-- itself so a missing entry is visible in-game instead of erroring on a nil.
function MERIDIAN.L(key, ...)
    local str = MERIDIAN.Lang[key]
    if not str then return key end

    if select("#", ...) > 0 then
        return string.format(str, ...)
    end

    return str
end
