-- categories.lua — F4 menu categories. Job categories land in Phase 3; shipment categories are Phase 2.
-- Phase 2.

--[[
Hand-editing notes:
- `categorises` must be one of: jobs, entities, shipments, weapons, vehicles, ammo.
- A shipment's `category` string must match a category with categorises = "shipments"
  EXACTLY, or the shipment falls into "Other".
- Keep entries sorted by sortOrder, then name. Identical key ordering in every block.
]]

DarkRP.createCategory{
    name          = "Pistols",
    categorises   = "shipments",
    startExpanded = true,
    color         = Color(60, 120, 180, 255),
    canSee        = function(ply) return true end,
    sortOrder     = 10,
}

DarkRP.createCategory{
    name          = "Long Guns",
    categorises   = "shipments",
    startExpanded = true,
    color         = Color(150, 90, 40, 255),
    canSee        = function(ply) return true end,
    sortOrder     = 20,
}

-- Single-gun purchases (the `separate = true` half of a shipment) are filed
-- under the "weapons" tree, which needs its own matching category.
DarkRP.createCategory{
    name          = "Pistols",
    categorises   = "weapons",
    startExpanded = true,
    color         = Color(60, 120, 180, 255),
    canSee        = function(ply) return true end,
    sortOrder     = 10,
}
