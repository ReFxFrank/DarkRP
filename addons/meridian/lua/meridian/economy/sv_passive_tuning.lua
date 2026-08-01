-- sv_passive_tuning.lua — Adapter: derives printer and Bitminer payouts from PassiveBudgetTotal and applies them.
-- Phase 2. Overrides the addons' own global config tables at runtime — nothing inside a purchased addon is edited.

-- Both addons expose a global config table and read it at payout time, so
-- assigning after every addon has loaded is the sanctioned integration point.
-- Applied on InitPostEntity, NOT Initialize: the Tomas printer addon builds
-- TPRINTERS_CONFIG in its own Initialize hook, and addon load order puts
-- meridian first — tuning there would run before the table exists.
-- Server-authoritative: clients may still render the addon's stock numbers on
-- some UI until reconciled; income is what this controls, and income is server-side.

local function tunePrinters(budgetPerHour)
    if not TPRINTERS_CONFIG then
        MERIDIAN.Log("economy", "Tomas printers not loaded - printer tuning skipped")
        return
    end

    local ref = MERIDIAN.Config.Economy.Reference
    local printsPerHour = 3600 / ref.PrinterAvgRate
    local payoutUnits = ref.PrintersPerPlayer * ref.PrinterAvgStars * printsPerHour

    -- Base payout per print at one star, such that the reference setup earns
    -- exactly the printer share of the budget.
    local base = budgetPerHour / payoutUnits

    -- Preserve the addon's own tier ratios (stock 50/60/70/80/100) so the
    -- upgrade ladder still means something; only the absolute level is re-based.
    TPRINTERS_CONFIG.Money        = math.max(1, math.Round(base))
    TPRINTERS_CONFIG.Money_Red    = math.max(1, math.Round(base * 1.2))
    TPRINTERS_CONFIG.Money_Green  = math.max(1, math.Round(base * 1.4))
    TPRINTERS_CONFIG.Money_Yellow = math.max(1, math.Round(base * 1.6))
    TPRINTERS_CONFIG.Money_Purple = math.max(1, math.Round(base * 2.0))

    MERIDIAN.Log("economy", string.format(
        "Printers tuned: $%d/print base (target $%d/hr for %dx printers at %d stars)",
        TPRINTERS_CONFIG.Money, budgetPerHour, ref.PrintersPerPlayer, ref.PrinterAvgStars))
end

local function tuneMiners(budgetPerHour)
    if not CH_Bitminers or not CH_Bitminers.Config then
        MERIDIAN.Log("economy", "Bitminers 2 not loaded - miner tuning skipped")
        return
    end

    local cfg = CH_Bitminers.Config
    local ref = MERIDIAN.Config.Economy.Reference
    local ticksPerHour = 3600 / ref.MinerIntervalSec
    local rate = cfg.BitcoinRate or 6808

    -- Bitcoins per tick such that the reference shelf earns the miner share.
    local perTick = budgetPerHour / (ref.MinersPerPlayer * ticksPerHour * rate)
    cfg.DefaultBitcoinsMinedPer = perTick

    -- Donator groups must not out-earn regular players: brief §5.8 is
    -- lateral-only, and stock ships vip/gold_member/staff at up to 2.7x.
    -- Flatten every group to the same rate.
    if istable(cfg.BitcoinsMinedPer) then
        for group in pairs(cfg.BitcoinsMinedPer) do
            cfg.BitcoinsMinedPer[group] = perTick
        end
    end

    MERIDIAN.Log("economy", string.format(
        "Miners tuned: %.5f BTC/tick (target $%d/hr for %dx miners at %ds, rate $%d)",
        perTick, budgetPerHour, ref.MinersPerPlayer, ref.MinerIntervalSec, rate))
end

hook.Add("InitPostEntity", "MERIDIAN_TunePassiveIncome", function()
    local eco = MERIDIAN.Config.Economy

    tunePrinters(eco.PassiveBudgetTotal * eco.PrinterShare)
    tuneMiners(eco.PassiveBudgetTotal * eco.MinerShare)
end)
