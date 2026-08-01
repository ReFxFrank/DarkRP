-- sh_zones.lua — Zone lookups: which named area a position is in, and zone display names.
-- Phase 1.

MERIDIAN.Zones = MERIDIAN.Zones or {}

local zoneById = {}
for _, zone in ipairs(MERIDIAN.Config.Zones) do
    zoneById[zone.Id] = zone
end

-- The full config entry for a zone id, or nil.
function MERIDIAN.GetZone(id)
    return zoneById[id]
end

-- Zone id at a world position, or nil if no zone's boxes contain it.
-- Linear scan: 14 zones with a handful of boxes each. Not hot yet — revisit
-- before anything calls this per-tick (brief performance budget).
function MERIDIAN.GetZoneAt(pos)
    for _, zone in ipairs(MERIDIAN.Config.Zones) do
        for _, box in ipairs(zone.Boxes) do
            if pos:WithinAABox(box.mins, box.maxs) then
                return zone.Id
            end
        end
    end

    return nil
end

-- Player-facing zone name via lang; falls back to the id for unmapped input.
function MERIDIAN.GetZoneName(id)
    local zone = zoneById[id]
    if not zone then return id end

    return MERIDIAN.L(zone.LangKey)
end
