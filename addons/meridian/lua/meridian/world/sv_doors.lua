-- sv_doors.lua — Applies zone-based door pricing and ownability from config. Degrades to stock DarkRP with unmapped zones.
-- Phase 1.

-- Zone multiplier pricing. DarkRP calls this per purchase attempt — cheap.
hook.Add("getDoorCost", "MERIDIAN_DoorCost", function(ply, ent)
    local cfg = MERIDIAN.Config.Doors
    local zone = MERIDIAN.GetZoneAt(ent:GetPos())
    local mult = zone and cfg.ZonePriceMult[zone] or 1

    return math.Round(cfg.BasePrice * mult)
end)

-- Public buildings: mark every door in an unownable zone as not purchasable.
-- Runs after entities exist; re-runs on map cleanup which respawns doors.
local function ApplyDoorOwnability()
    local cfg = MERIDIAN.Config.Doors
    local marked = 0

    for _, ent in ipairs(ents.GetAll()) do
        -- isKeysOwnable filters out decorative isDoor() classes (prop_dynamic,
        -- func_movelinear) where setKeysNonOwnable is a silent no-op
        if ent.isDoor and ent:isDoor() and ent:isKeysOwnable() then
            local zone = MERIDIAN.GetZoneAt(ent:GetPos())

            if zone and cfg.UnownableZones[zone] then
                ent:setKeysNonOwnable(true)
                marked = marked + 1
            end
        end
    end

    MERIDIAN.Log("doors", marked .. " doors marked unownable by zone")
end

hook.Add("InitPostEntity", "MERIDIAN_DoorOwnability", ApplyDoorOwnability)
hook.Add("PostCleanupMap", "MERIDIAN_DoorOwnability", ApplyDoorOwnability)
