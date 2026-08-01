-- sv_spawns.lua — Applies configured spawn points, plus the staff capture command. Stock map spawns when unconfigured.
-- Phase 1.

-- Repositions players at spawn once points are captured. Arrested players are
-- left alone — DarkRP places them in jail and this must not override that.
hook.Add("PlayerSpawn", "MERIDIAN_SpawnPoints", function(ply)
    local points = MERIDIAN.Config.Spawns.Points
    if #points == 0 then return end
    if ply.isArrested and ply:isArrested() then return end

    local point = points[math.random(#points)]

    -- Next tick, after DarkRP's own spawn positioning has run
    timer.Simple(0, function()
        if not IsValid(ply) or not ply:Alive() then return end

        ply:SetPos(point.pos)
        if point.yaw then
            ply:SetEyeAngles(Angle(0, point.yaw, 0))
        end
    end)
end)

-- Prints the config line for the spot the staff member is standing on.
concommand.Add("meridian_spawn_point", function(ply)
    if not MERIDIAN.IsStaffToolUser(ply) then return end

    local pos = ply:GetPos()
    local line = string.format(
        "{ pos = Vector(%d, %d, %d), yaw = %d },",
        math.Round(pos.x), math.Round(pos.y), math.Round(pos.z), math.Round(ply:EyeAngles().yaw)
    )

    MERIDIAN.Log("spawntool", "Spawn point: paste into sh_config_spawns.lua:")
    MERIDIAN.Log("spawntool", "    " .. line)
    ply:ChatPrint(MERIDIAN.L("spawntool_point_printed"))
    ply:PrintMessage(HUD_PRINTCONSOLE, line)
end)
