-- shipments.lua — Gun dealer stock: ArcCW GSO weapons in three tiers. One entry per block, sorted by tier then price.
-- Phase 2. Tier 3 stays commented until The Drop exists (Phase 4) — Contraband Parts gate, brief §4.3.

--[[
Format notes for hand-editing:
- `separate = true` + `pricesep` = can also be bought as a single gun (pistols).
- `allowed` teams reference the stock TEAM_GUN until the Phase 3 roster lands.
- Prices assume $500 start / $6k-per-hour passive budget (sh_config_economy.lua).
- TARGET, not yet measured: ~90 min of active play to a first sidearm (brief §11).
  Salary alone over 90 min is only 500 + 18*45 = $1,310, so pistols must not be
  buyable on salary alone — `restrictbuypistol` is TRUE, making these dealer
  wholesale prices and the Gun Dealer the sole retail route.
- VERIFY in the Phase 2 playtest with `meridian_economy` before trusting these.
]]

local SHIPMENT_MODEL = "models/Items/item_item_crate.mdl"

-- ============================== TIER 1 — PISTOLS ==============================

DarkRP.createShipment("Glock", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_glock",
    price       = 4500,
    amount      = 10,
    separate    = true,
    pricesep    = 550,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Pistols",
})

DarkRP.createShipment("Five-SeveN", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_fiveseven",
    price       = 5800,
    amount      = 10,
    separate    = true,
    pricesep    = 700,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Pistols",
})

DarkRP.createShipment("Desert Eagle", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_deagle",
    price       = 9000,
    amount      = 10,
    separate    = true,
    pricesep    = 1100,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Pistols",
})

-- ============================ TIER 2 — LONG GUNS ==============================

DarkRP.createShipment("PP-Bizon", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_bizon",
    price       = 7500,
    amount      = 10,
    separate    = false,
    pricesep    = nil,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Long Guns",
})

DarkRP.createShipment("Remington 870", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_870",
    price       = 8000,
    amount      = 10,
    separate    = false,
    pricesep    = nil,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Long Guns",
})

DarkRP.createShipment("FAMAS", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_famas",
    price       = 10000,
    amount      = 10,
    separate    = false,
    pricesep    = nil,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Long Guns",
})

DarkRP.createShipment("AR-15", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_ar15",
    price       = 12000,
    amount      = 10,
    separate    = false,
    pricesep    = nil,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Long Guns",
})

DarkRP.createShipment("AK-47", {
    model       = SHIPMENT_MODEL,
    entity      = "arccw_go_ak47",
    price       = 12500,
    amount      = 10,
    separate    = false,
    pricesep    = nil,
    noship      = false,
    allowed     = { TEAM_GUN },
    category    = "Long Guns",
})

-- ==================== TIER 3 — CONTRABAND (PHASE 4 GATE) =====================
-- Do NOT uncomment before The Drop exists: these are the guns money alone must
-- never buy (brief §4.3). The Black Market Dealer job (Phase 3) sells them for
-- Contraband Parts once Phase 4 wires the currency.
--
-- AWP           entity "arccw_go_awp"
-- M249 Para     entity "arccw_go_m249para"
-- G3            entity "arccw_go_g3"
