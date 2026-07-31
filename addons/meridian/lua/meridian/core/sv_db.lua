-- sv_db.lua — mysqloo connection scaffold. Warns and stays disabled when the module or config is missing.
-- Phase 0.

MERIDIAN.DB = MERIDIAN.DB or {}
-- Preserved across Lua autorefresh — a live connection must not be flagged down by a file edit.
MERIDIAN.DB.Connected = MERIDIAN.DB.Connected or false

local function Connect()
    if not MERIDIAN.Config.Database then
        MERIDIAN.Log("db", "No database config found. Copy config/sv_database.lua.example to sv_database.lua and fill it in. DB features disabled.")
        return
    end

    local ok = pcall(require, "mysqloo")
    if not ok or not mysqloo then
        MERIDIAN.Log("db", "mysqloo module not installed (garrysmod/lua/bin/gmsv_mysqloo_*.dll). DB features disabled.")
        return
    end

    local cfg = MERIDIAN.Config.Database
    local db = mysqloo.connect(cfg.Host, cfg.Username, cfg.Password, cfg.Database, cfg.Port)

    function db:onConnected()
        MERIDIAN.DB.Connected = true
        MERIDIAN.Log("db", "Connected to MySQL at " .. cfg.Host .. ":" .. cfg.Port .. "/" .. cfg.Database)
    end

    function db:onConnectionFailed(err)
        MERIDIAN.DB.Connected = false
        MERIDIAN.Log("db", "MySQL connection FAILED: " .. tostring(err))
    end

    MERIDIAN.DB.Handle = db
    db:connect()
end

hook.Add("Initialize", "MERIDIAN_DBConnect", Connect)
