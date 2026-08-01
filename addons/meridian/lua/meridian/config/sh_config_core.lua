-- sh_config_core.lua — Core tunables: logging and the ULX group ladder.
-- Phase 0.

MERIDIAN.Config = MERIDIAN.Config or {}

MERIDIAN.Config.Core = {
    -- Console logging toggle. bLogs becomes the real sink when wired in Phase 8.
    LogEnabled = true,

    -- The ULX group ladder, lowest to highest. Must match data/ulib/groups.txt on
    -- the server exactly — see docs/server-setup/PHASE0_SERVER_SETUP.md.
    GroupLadder = {
        "user",
        "donator",
        "vip",
        "trialmod",
        "moderator",
        "admin",
        "superadmin",
        "owner",
    },

    -- Minimum group for the staff capture tools (zone boxes, spawn points).
    StaffToolsMinGroup = "admin",

    -- Fallback for MERIDIAN.HasWhitelist when bWhitelist is not loaded:
    -- whitelist tag -> minimum ULX group. Populated in Phase 3 with the job roster.
    WhitelistFallbackGroups = {},
}
