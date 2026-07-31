-- en.lua — Every player-facing string, keyed and sorted. Logic files call MERIDIAN.L, never a literal.
-- Phase 0.

MERIDIAN.Lang = {
    -- Keep keys sorted alphabetically. First entries land in Phase 1.
}

-- Looks up a lang key, formatting extra arguments into it. Falls back to the key
-- itself so a missing entry is visible in-game instead of erroring on a nil.
function MERIDIAN.L(key, ...)
    local str = MERIDIAN.Lang[key]
    if not str then return key end

    if select("#", ...) > 0 then
        return string.format(str, ...)
    end

    return str
end
