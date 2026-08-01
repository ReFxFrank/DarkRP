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
-- Hook names verified against gamemodes/darkrp source (sv_purchasing.lua,
-- sv_money.lua, sv_doors.lua, sh_createitems.lua).

hook.Add("playerGetSalary", "MERIDIAN_EcoFaucet_Salary", function(ply, amount)
    MERIDIAN.Economy.RecordFaucet("salary", amount)
end)

hook.Add("playerBoughtShipment", "MERIDIAN_EcoSink_Shipments", function(ply, shipment, ent, cost)
    MERIDIAN.Economy.RecordSink("shipments", cost)
end)

hook.Add("playerBoughtPistol", "MERIDIAN_EcoSink_Pistols", function(ply, shipment, weapon, cost)
    MERIDIAN.Economy.RecordSink("guns", cost)
end)

hook.Add("playerBoughtAmmo", "MERIDIAN_EcoSink_Ammo", function(ply, ammo, cost)
    MERIDIAN.Economy.RecordSink("ammo", cost)
end)

hook.Add("playerBoughtCustomEntity", "MERIDIAN_EcoSink_Entities", function(ply, tbl, ent, price)
    MERIDIAN.Economy.RecordSink("entities", price)
end)

hook.Add("playerBoughtCustomVehicle", "MERIDIAN_EcoSink_Vehicles", function(ply, tbl, ent, price)
    MERIDIAN.Economy.RecordSink("vehicles", price)
end)

hook.Add("playerBought", "MERIDIAN_EcoSink_Doors", function(ply, ent, cost)
    MERIDIAN.Economy.RecordSink("doors", cost)
end)
