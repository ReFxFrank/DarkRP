-- sv_fpp.lua — Applies the FPP overrides from config at boot via FPP's own persisted console path.
-- Phase 1.

-- Runs a few seconds after InitPostEntity so FPP has finished restoring its
-- database-persisted settings first — ours must be the last word. Idempotent:
-- FPP_setting re-applies harmlessly every boot.
hook.Add("InitPostEntity", "MERIDIAN_ApplyFPP", function()
    timer.Simple(5, function()
        if not FPP or not FPP.Settings then
            MERIDIAN.Log("fpp", "FPP not present - overrides skipped")
            return
        end

        for _, s in ipairs(MERIDIAN.Config.FPP) do
            game.ConsoleCommand(string.format("FPP_setting %s %s %s\n", s[1], s[2], tostring(s[3])))
        end

        MERIDIAN.Log("fpp", #MERIDIAN.Config.FPP .. " FPP overrides applied")
    end)
end)
