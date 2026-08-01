-- sv_zone_tool.lua — Staff capture tool: records two corners, prints a paste-ready Boxes line for sh_config_zones.lua.
-- Phase 1. Prints only — runtime never writes config; the lua file stays the single source of truth.

local corners = {}

local function isStaff(ply)
    -- Console has no eyes to aim with; require an in-game admin
    return IsValid(ply) and MERIDIAN.IsGroupAtLeast(ply, "admin")
end

-- Records the aimed-at point (floor of one corner, then the diagonally opposite
-- corner — aim at the ceiling there to give the box height).
concommand.Add("meridian_zone_corner", function(ply)
    if not isStaff(ply) then return end

    local pos = ply:GetEyeTrace().HitPos
    corners[ply] = corners[ply] or {}
    table.insert(corners[ply], pos)

    -- Keep only the last two corners
    if #corners[ply] > 2 then
        table.remove(corners[ply], 1)
    end

    ply:ChatPrint(MERIDIAN.L("zonetool_corner_set", #corners[ply], math.Round(pos.x), math.Round(pos.y), math.Round(pos.z)))
end)

-- Prints the config line for the two captured corners.
concommand.Add("meridian_zone_box", function(ply, _, args)
    if not isStaff(ply) then return end

    local zoneId = args[1]
    if not zoneId or not MERIDIAN.GetZone(zoneId) then
        ply:ChatPrint(MERIDIAN.L("zonetool_bad_zone", tostring(zoneId)))
        return
    end

    local c = corners[ply]
    if not c or #c < 2 then
        ply:ChatPrint(MERIDIAN.L("zonetool_need_two"))
        return
    end

    local mins = Vector(math.min(c[1].x, c[2].x), math.min(c[1].y, c[2].y), math.min(c[1].z, c[2].z))
    local maxs = Vector(math.max(c[1].x, c[2].x), math.max(c[1].y, c[2].y), math.max(c[1].z, c[2].z))

    local line = string.format(
        "{ mins = Vector(%d, %d, %d), maxs = Vector(%d, %d, %d) },",
        math.Round(mins.x), math.Round(mins.y), math.Round(mins.z),
        math.Round(maxs.x), math.Round(maxs.y), math.Round(maxs.z)
    )

    -- Goes to the server console (and console.log) for pasting into sh_config_zones.lua
    MERIDIAN.Log("zonetool", "Box for zone '" .. zoneId .. "': paste into sh_config_zones.lua:")
    MERIDIAN.Log("zonetool", "    " .. line)
    ply:ChatPrint(MERIDIAN.L("zonetool_box_printed", zoneId))
    ply:PrintMessage(HUD_PRINTCONSOLE, line)

    corners[ply] = nil
end)

-- Sanity check: which zone am I standing in?
concommand.Add("meridian_zone_at", function(ply)
    if not isStaff(ply) then return end

    local id = MERIDIAN.GetZoneAt(ply:GetPos())
    ply:ChatPrint(MERIDIAN.L("zonetool_at", id and MERIDIAN.GetZoneName(id) or MERIDIAN.L("zonetool_no_zone")))
end)

hook.Add("PlayerDisconnected", "MERIDIAN_ZoneToolCleanup", function(ply)
    corners[ply] = nil
end)
