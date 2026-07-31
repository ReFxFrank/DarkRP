-- sh_log.lua — MERIDIAN.Log(category, ...), the single logging entry point. Console only until bLogs wiring in Phase 8.
-- Phase 0.

local COLOR_TAG  = Color(0, 160, 255)
local COLOR_TEXT = Color(220, 220, 220)

function MERIDIAN.Log(category, ...)
    if not MERIDIAN.Config.Core.LogEnabled then return end

    local parts = {}
    for i = 1, select("#", ...) do
        parts[i] = tostring(select(i, ...))
    end

    MsgC(COLOR_TAG, "[MERIDIAN:" .. tostring(category) .. "] ", COLOR_TEXT, table.concat(parts, " "), "\n")
end
