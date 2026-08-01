-- sh_meridian_init.lua — Bootstraps MERIDIAN: global table, version, ordered module loader.
-- Phase 0.

MERIDIAN = MERIDIAN or {}
MERIDIAN.Version = "0.0.1"

-- Load order is deliberate: config first, then lang, then core, then feature modules.
-- Files load alphabetically within each directory. Realm comes from the filename
-- prefix: sv_ server only, cl_ client only, anything else shared.
local LOAD_ORDER = {
    "meridian/config",
    "meridian/lang",
    "meridian/core",
    "meridian/world",
    "meridian/economy",
    "meridian/drop",
    "meridian/heat",
    "meridian/outbreak",
    "meridian/progression",
    "meridian/family",
    "meridian/ui",
}

local function LoadFile(path)
    local name = string.GetFileFromFilename(path)

    if string.StartWith(name, "sv_") then
        if SERVER then include(path) end
    elseif string.StartWith(name, "cl_") then
        if SERVER then
            AddCSLuaFile(path)
        else
            include(path)
        end
    else
        if SERVER then AddCSLuaFile(path) end
        include(path)
    end
end

for _, dir in ipairs(LOAD_ORDER) do
    local files = file.Find(dir .. "/*.lua", "LUA")
    table.sort(files)

    for _, f in ipairs(files) do
        LoadFile(dir .. "/" .. f)
    end
end

MERIDIAN.Log("core", "MERIDIAN v" .. MERIDIAN.Version .. " loaded (" .. (SERVER and "server" or "client") .. ")")
