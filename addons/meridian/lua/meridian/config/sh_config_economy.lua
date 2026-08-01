-- sh_config_economy.lua — The economy dials: one passive-income budget split across two tiers, and core money settings.
-- Phase 2.

MERIDIAN.Config = MERIDIAN.Config or {}

MERIDIAN.Config.Economy = {
    -- ============================ THE ONE DIAL ============================
    -- Total passive income target in $/hour for a player running BOTH tiers
    -- reasonably well (a few printers AND a working miner shelf). Everything
    -- else derives from this. Brief §4.2: tune the whole economy from here.
    -- Target: ~90 minutes of active play to a first legal sidearm.
    PassiveBudgetTotal = 6000,

    -- The split (brief-locked ~40/60): printers are the loud entry tier,
    -- miners the progression tier. Derived targets are printed by
    -- `meridian_economy` so the addon configs can be tuned against them.
    PrinterShare = 0.40,
    MinerShare   = 0.60,

    -- ====================== CORE MONEY SETTINGS ==========================
    -- Recommended by brief §11 (pending Frank's confirmation): $500 start,
    -- salary every 5 minutes. Applied via darkrpmodification settings.lua.
    StartingMoney = 500,
    SalaryDelay   = 300,

    -- ======================== DIAGNOSTIC ================================
    -- Minimum group allowed to run `meridian_economy` in-game (console always may).
    DiagnosticMinGroup = "moderator",
}
