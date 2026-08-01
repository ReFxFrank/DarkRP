-- sv_diagnostic.lua — The meridian_economy command: circulation, faucet/sink totals, top balances, budget targets.
-- Phase 2.

-- DarkRP writes TWO rows per player into darkrp_player: one keyed by SteamID64
-- and a legacy one keyed by UniqueID, both carrying the same wallet. Every
-- aggregate must be restricted to the SteamID64 rows or it reports double.
-- UniqueID is a CRC32 (max 4294967295); the lowest individual SteamID64 is
-- 76561197960265728. Portable across SQLite and MySQL.
local SID64_ROWS = "uid > 76561197960265727"

local function round(n) return math.Round(n or 0) end

local function sumTable(t)
    local total = 0
    for _, v in pairs(t) do total = total + v end
    return total
end

local function printReport(out)
    local eco = MERIDIAN.Config.Economy
    local hours = math.max((os.time() - MERIDIAN.Economy.Since) / 3600, 1 / 60)

    out("=== MERIDIAN ECONOMY ===")
    out(string.format("Window: %.1f hours since boot (counters reset on restart)", hours))

    out("-- Faucets (money created) --")
    for cat, amt in SortedPairsByValue(MERIDIAN.Economy.Faucets, true) do
        out(string.format("  %-12s $%d  ($%d/hr)", cat, round(amt), round(amt / hours)))
    end
    local faucetTotal = sumTable(MERIDIAN.Economy.Faucets)
    out(string.format("  TOTAL        $%d  ($%d/hr)", round(faucetTotal), round(faucetTotal / hours)))

    out("-- Sinks (money destroyed) --")
    for cat, amt in SortedPairsByValue(MERIDIAN.Economy.Sinks, true) do
        out(string.format("  %-12s $%d  ($%d/hr)", cat, round(amt), round(amt / hours)))
    end
    local sinkTotal = sumTable(MERIDIAN.Economy.Sinks)
    out(string.format("  TOTAL        $%d  ($%d/hr)", round(sinkTotal), round(sinkTotal / hours)))
    out(string.format("NET FLOW: $%d/hr %s", round((faucetTotal - sinkTotal) / hours),
        faucetTotal >= sinkTotal and "(inflating)" or "(deflating)"))

    out("-- Passive budget targets (config, not measurements) --")
    out(string.format("  Budget $%d/hr total: printers $%d/hr (%.0f%%), miners $%d/hr (%.0f%%)",
        eco.PassiveBudgetTotal,
        round(eco.PassiveBudgetTotal * eco.PrinterShare), eco.PrinterShare * 100,
        round(eco.PassiveBudgetTotal * eco.MinerShare), eco.MinerShare * 100))

    -- Async DB half: circulation + top 10 from DarkRP's own player table
    MySQLite.query("SELECT SUM(wallet) AS total, COUNT(*) AS players FROM darkrp_player WHERE " .. SID64_ROWS .. ";", function(data)
        local row = data and data[1]
        if row then
            out(string.format("CIRCULATION: $%d across %s known players (DB)", round(tonumber(row.total) or 0), row.players))
        end
    end)

    MySQLite.query("SELECT rpname, wallet FROM darkrp_player WHERE " .. SID64_ROWS .. " ORDER BY wallet DESC LIMIT 10;", function(data)
        if not data then return end
        out("-- Top 10 balances --")
        for i, row in ipairs(data) do
            out(string.format("  %2d. %-24s $%d", i, row.rpname or "?", round(tonumber(row.wallet) or 0)))
        end
    end)
end

concommand.Add("meridian_economy", function(ply)
    local isConsole = not IsValid(ply)
    if not isConsole and not MERIDIAN.IsGroupAtLeast(ply, MERIDIAN.Config.Economy.DiagnosticMinGroup) then return end

    printReport(function(line)
        if isConsole then
            MERIDIAN.Log("economy", line)
        else
            ply:PrintMessage(HUD_PRINTCONSOLE, line)
        end
    end)
end)
