-- sv_config_fpp.lua — FPP overrides applied after DB init. Only deviations from FPP defaults are listed.
-- Phase 1.

MERIDIAN.Config = MERIDIAN.Config or {}

MERIDIAN.Config.FPP = {
    -- Seconds after DarkRP's DB init before applying — covers FPP's own
    -- post-init settings-restore query chain (~23 round trips on remote MySQL).
    ApplyDelay = 5,

    -- ⚠ Values persist in FPP's own database. REMOVING a line here does NOT
    -- revert the setting — set the previous value explicitly and boot once.
    -- Category and key names must match FPP's sh_settings.lua.
    Overrides = {
        -- Blocks spawning props inside other props — the classic prop-kill grief
        { "FPP_ANTISPAM1", "antispawninprop", 1 },

        -- Freeze a disconnected player's props instead of leaving them live,
        -- and give reconnecting basers 5 minutes before cleanup (default 120s)
        { "FPP_GLOBALSETTINGS1", "freezedisconnected", 1 },
        { "FPP_GLOBALSETTINGS1", "cleanupdisconnectedtime", 300 },
    },
}
