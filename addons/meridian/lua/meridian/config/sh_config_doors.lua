-- sh_config_doors.lua — Door pricing and ownability by zone.
-- Phase 1.

MERIDIAN.Config = MERIDIAN.Config or {}

MERIDIAN.Config.Doors = {
    -- Baseline door price; zone multipliers scale it. Economy-wide tuning is a
    -- Phase 2 concern — only relative zone pricing is decided here.
    BasePrice = 30,

    -- Multiplier applied by the zone a door stands in. Unlisted zones use 1.
    -- Cheap zones pull new players toward classic basing spots; venue zones
    -- price their doors as businesses.
    ZonePriceMult = {
        casino      = 2.0,
        docks       = 1.0,
        forest      = 0.75,
        industrial  = 1.0,
        main_street = 1.5,
        mine        = 0.75,
        nightclub   = 2.0,
        racing      = 1.5,
        residential = 1.0,
        slums       = 0.5,
    },

    -- Doors in these zones can never be player-purchased (public buildings).
    -- Job/group door assignment (PD doors for police etc.) is a Phase 3 pass.
    UnownableZones = {
        arena    = true,
        hospital = true,
        pd       = true,
    },
}
