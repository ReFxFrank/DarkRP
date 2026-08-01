-- sh_util.lua — Shared helpers: group ladder comparisons and the job whitelist check.
-- Phase 0.

-- Ladder index of a group name (1 = user). Unknown groups rank below the ladder.
function MERIDIAN.GroupRank(group)
    for i, name in ipairs(MERIDIAN.Config.Core.GroupLadder) do
        if name == group then return i end
    end

    return 0
end

-- True if ply's usergroup sits at or above the named group on the ladder.
function MERIDIAN.IsGroupAtLeast(ply, group)
    if not IsValid(ply) then return false end

    return MERIDIAN.GroupRank(ply:GetUserGroup()) >= MERIDIAN.GroupRank(group)
end

-- True for players allowed to use the staff capture tools (zone/spawn printing).
function MERIDIAN.IsStaffToolUser(ply)
    return IsValid(ply) and MERIDIAN.IsGroupAtLeast(ply, MERIDIAN.Config.Core.StaffToolsMinGroup)
end

-- Job whitelist check (brief §3): asks bWhitelist first, falls back to a ULX group
-- check so job gating still functions if bWhitelist fails to load. The bWhitelist
-- adapter lands in Phase 3 once the addon is installed and its API confirmed — it
-- assigns MERIDIAN.BWhitelistCheck. Nothing outside that adapter talks to bWhitelist.
function MERIDIAN.HasWhitelist(ply, tag)
    if not IsValid(ply) then return false end

    if MERIDIAN.BWhitelistCheck then
        return MERIDIAN.BWhitelistCheck(ply, tag) == true
    end

    local fallbackGroup = MERIDIAN.Config.Core.WhitelistFallbackGroups[tag]
    if not fallbackGroup then return false end

    return MERIDIAN.IsGroupAtLeast(ply, fallbackGroup)
end
