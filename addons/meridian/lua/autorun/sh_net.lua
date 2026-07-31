-- sh_net.lua — The single registry for MERIDIAN net strings; nothing else calls util.AddNetworkString.
-- Phase 0.

MERIDIAN = MERIDIAN or {}

-- Keep sorted. Naming: "meridian_<system>_<action>", e.g. "meridian_drop_bid".
-- Every receiver for these must be rate-limited and server-validated (brief §9).
MERIDIAN.NetStrings = {
    -- No networked features exist yet. First entries land with the Drop (Phase 4).
}

if SERVER then
    for _, name in ipairs(MERIDIAN.NetStrings) do
        util.AddNetworkString(name)
    end
end
