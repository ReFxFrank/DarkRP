-- sh_config_spawns.lua — Citizen spawn points. Empty means stock map spawns.
-- Phase 1.

MERIDIAN.Config = MERIDIAN.Config or {}

MERIDIAN.Config.Spawns = {
    -- Captured in-game with `meridian_spawn_point` (staff) — it PRINTS a
    -- paste-ready line for this list; runtime never writes here. Job-specific
    -- spawn logic is Phase 3 and layers on top.
    Points = {
        -- { pos = Vector(0, 0, 0), yaw = 90 },
    },
}
