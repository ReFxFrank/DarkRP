-- sv_config_fpp.lua — FPP overrides applied at boot. Only deviations from FPP defaults are listed.
-- Phase 1.

MERIDIAN.Config = MERIDIAN.Config or {}

-- Applied via the FPP_setting console command (FPP's own persisted path) by
-- world/sv_fpp.lua. Category and key names must match FPP's sh_settings.lua.
MERIDIAN.Config.FPP = {
    -- Blocks spawning props inside other props — the classic prop-kill griefs
    { "FPP_ANTISPAM1", "antispawninprop", 1 },

    -- Freeze a disconnected player's props instead of leaving them live,
    -- and give reconnecting basers 5 minutes before cleanup (default is 120s)
    { "FPP_GLOBALSETTINGS1", "freezedisconnected", 1 },
    { "FPP_GLOBALSETTINGS1", "cleanupdisconnectedtime", 300 },
}
