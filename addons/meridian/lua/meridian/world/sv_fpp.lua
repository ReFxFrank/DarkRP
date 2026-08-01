-- sv_fpp.lua — Applies the FPP overrides from config through FPP's own persisted console path.
-- Phase 1.

-- Anchored to DarkRPDBInitialized, not InitPostEntity: FPP restores its
-- persisted settings from the database after this hook fires, and on remote
-- MySQL that restore can finish well after boot. Running here (plus a settle
-- delay for FPP's bounded query chain) means our overrides land after the
-- restore AND the persistence write reaches the real database. Idempotent —
-- re-applies harmlessly every boot.
hook.Add("DarkRPDBInitialized", "MERIDIAN_ApplyFPP", function()
    timer.Simple(MERIDIAN.Config.FPP.ApplyDelay, function()
        if not FPP or not FPP.Settings then
            MERIDIAN.Log("fpp", "FPP not present - overrides skipped")
            return
        end

        for _, s in ipairs(MERIDIAN.Config.FPP.Overrides) do
            game.ConsoleCommand(string.format("FPP_setting %s %s %s\n", s[1], s[2], tostring(s[3])))
        end

        MERIDIAN.Log("fpp", #MERIDIAN.Config.FPP.Overrides .. " FPP overrides applied")
    end)
end)
