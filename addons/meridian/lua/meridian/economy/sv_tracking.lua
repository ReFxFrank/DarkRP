-- sv_tracking.lua — Faucet/sink counters for the economy diagnostic. In-memory since boot (daily restarts reset them).
-- Phase 2.

MERIDIAN.Economy = MERIDIAN.Economy or {}
MERIDIAN.Economy.Faucets = MERIDIAN.Economy.Faucets or {}
MERIDIAN.Economy.Sinks   = MERIDIAN.Economy.Sinks or {}
MERIDIAN.Economy.Since   = MERIDIAN.Economy.Since or os.time()

-- Category is a short slug ("salary", "shipments"). Addon adapters call these
-- too as they come online — nothing else may touch the tables directly.
function MERIDIAN.Economy.RecordFaucet(category, amount)
    if not isnumber(amount) or amount <= 0 then return end
    MERIDIAN.Economy.Faucets[category] = (MERIDIAN.Economy.Faucets[category] or 0) + amount
end

function MERIDIAN.Economy.RecordSink(category, amount)
    if not isnumber(amount) or amount <= 0 then return end
    MERIDIAN.Economy.Sinks[category] = (MERIDIAN.Economy.Sinks[category] or 0) + amount
end

-- ======================= DarkRP core wiring =========================
-- Hook names and argument order verified against the DarkRP source in
-- gamemodes/darkrp: modules/base/sv_purchasing.lua, modules/money/sv_money.lua,
-- modules/doorsystem/sv_doors.lua, modules/base/sh_createitems.lua.

-- Salary must run at monitor-high priority: ch_mayor's playerGetSalary hook
-- returns a non-nil first value on every path, which aborts the remaining
-- normal-priority chain before this counter would run. Monitor-high runs ahead
-- of that chain and its return value is discarded — exactly passive-counter
-- semantics. This therefore records GROSS salary, before ch_mayor's tax
-- diversion; reconcile when the Mayor adapter lands (Phase 5).
hook.Add("playerGetSalary", "MERIDIAN_EcoFaucet_Salary", function(ply, amount)
    MERIDIAN.Economy.RecordFaucet("salary", amount)
end, HOOK_MONITOR_HIGH or -2)

hook.Add("playerBoughtShipment", "MERIDIAN_EcoSink_Shipments", function(ply, shipment, ent, cost)
    MERIDIAN.Economy.RecordSink("shipments", cost)
end)

hook.Add("playerBoughtPistol", "MERIDIAN_EcoSink_Pistols", function(ply, shipment, weapon, cost)
    MERIDIAN.Economy.RecordSink("guns", cost)
end)

-- Four arguments, not three: (ply, ammoTable, ammoEntity, cost)
hook.Add("playerBoughtAmmo", "MERIDIAN_EcoSink_Ammo", function(ply, ammoTbl, ent, cost)
    MERIDIAN.Economy.RecordSink("ammo", cost)
end)

hook.Add("playerBoughtCustomEntity", "MERIDIAN_EcoSink_Entities", function(ply, tbl, ent, price)
    MERIDIAN.Economy.RecordSink("entities", price)
end)

hook.Add("playerBoughtCustomVehicle", "MERIDIAN_EcoSink_ShopVehicles", function(ply, tbl, ent, price)
    MERIDIAN.Economy.RecordSink("vehicles", price)
end)

-- DarkRP builds these names by concatenation ("playerBought" .. "Door"/"Vehicle") —
-- a bare "playerBought" hook is never called by anything.
hook.Add("playerBoughtDoor", "MERIDIAN_EcoSink_Doors", function(ply, ent, cost)
    MERIDIAN.Economy.RecordSink("doors", cost)
end)

hook.Add("playerBoughtVehicle", "MERIDIAN_EcoSink_DoorVehicles", function(ply, ent, cost)
    MERIDIAN.Economy.RecordSink("vehicles", cost)
end)

-- ==================== Catch-all for addon money ======================
-- Purchased economy addons (printers, Bitminers, drugs, mining) pay out with a
-- bare ply:addMoney and fire no DarkRP purchase hook, so they are invisible to
-- the wiring above — the entire passive faucet the brief asks us to balance.
-- playerWalletChanged sees every wallet movement; whatever the specific hooks
-- already attributed is subtracted so nothing is double-counted, and the
-- remainder lands in a residual bucket. Per-source attribution needs adapters
-- against each addon's API (Phase 9 balance work).
local RESIDUAL_FAUCET = "other_income"
local RESIDUAL_SINK   = "other_spending"

local function attributedTotals()
    local f, s = 0, 0
    for _, v in pairs(MERIDIAN.Economy.Faucets) do f = f + v end
    for _, v in pairs(MERIDIAN.Economy.Sinks) do s = s + v end
    return f, s
end

hook.Add("playerWalletChanged", "MERIDIAN_EcoResidual", function(ply, amount, wallet)
    if not isnumber(amount) or amount == 0 then return end

    local faucetTotal, sinkTotal = attributedTotals()

    if amount > 0 then
        -- Specific-hook faucets are recorded before the wallet moves, so any
        -- growth beyond what they explain is unattributed income.
        local explained = faucetTotal - (MERIDIAN.Economy.Faucets[RESIDUAL_FAUCET] or 0)
        MERIDIAN.Economy._seenFaucet = (MERIDIAN.Economy._seenFaucet or 0) + amount
        local residual = MERIDIAN.Economy._seenFaucet - explained
        if residual > 0 then
            MERIDIAN.Economy.Faucets[RESIDUAL_FAUCET] = residual
        end
    else
        local spent = -amount
        local explained = sinkTotal - (MERIDIAN.Economy.Sinks[RESIDUAL_SINK] or 0)
        MERIDIAN.Economy._seenSink = (MERIDIAN.Economy._seenSink or 0) + spent
        local residual = MERIDIAN.Economy._seenSink - explained
        if residual > 0 then
            MERIDIAN.Economy.Sinks[RESIDUAL_SINK] = residual
        end
    end
end, HOOK_MONITOR_HIGH or -2)
