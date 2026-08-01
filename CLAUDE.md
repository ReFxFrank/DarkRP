# MERIDIAN — Garry's Mod DarkRP Server

Classic-feel DarkRP on `rp_downtown_tits_v2_modern`, with one original mechanic layered on top (The Drop). Owner: Frank (refx.gg).

## Reference documents

@docs/MERIDIAN_DarkRP_Build_Brief.md
@docs/MERIDIAN_Asset_Matrix.md

**The brief is authoritative.** It defines phases, acceptance criteria and all design decisions. The matrix resolves which of the 69 owned GmodStore products to install and which to skip. Read the brief's §0 before doing anything.

---

## Locked decisions — do not reopen

These are settled. Do not re-evaluate them, propose alternatives, or ask about them again.

| Decision | Choice |
|---|---|
| Map | `rp_downtown_tits_v2_modern` |
| Admin mod | **ULX + ULib** — install ULib first |
| Config | **Hardcoded Lua only.** `DConfig` and all in-game editors are banned |
| Passive income | Printers **and** Bitminers 2, one budget split ~40/60 |
| Gamemode | DarkRP 2.7 (FPtje) |
| Weapon base | ArcCW |
| Architecture | Classic server first (Phases 1–3), original layer after (Phase 4+) |

---

## Non-negotiable rules

1. **Never edit anything inside `addons/<purchased_addon>/`.** Updates will wipe it. Use hooks, the addon's own config, or its public API. If no hook exists, write an adapter in `addons/meridian/` — never a patch in place.
2. **Never edit `gamemodes/darkrp/`.**
3. **All customisation lives in exactly two places:** `addons/darkrpmodification/` (jobs, entities, shipments) and `addons/meridian/` (custom logic).
4. **Never touch, disable or work around a licensing check** in any purchased addon. If one blocks you, stop and report it.
5. **Do not download, source or mirror any paid addon.** Frank supplies the files.
6. **No in-game editors.** Do not install or suggest `DConfig` or any equivalent.
7. **One phase at a time.** Do not run ahead. Each phase ends with a written report.

---

## Code conventions

- **Lua only.** No transpilers, no build step. This must be debuggable by a human at 3am.
- **Job files must stay hand-editable.** One file per category, jobs sorted, identical key ordering in every table. No metatables, no loops generating job definitions, no clever abstraction. Frank must be able to open `jobs/criminals.lua`, find one job, change one number and close it. Predictability beats terseness.
- Every file opens with a two-line header: purpose, and the phase that created it.
- All tunables in `meridian/lua/meridian/config/`. Zero magic numbers in logic files.
- All player-facing strings in `meridian/lua/meridian/lang/en.lua`.
- Net strings registered once in `sh_net.lua`, never inline.
- Use `MERIDIAN.Log(category, ...)` for all logging.

## Performance budget

Server tick under 6ms at 40 players. Prefer timers over `Think`. Prefer networked deltas over full state pushes. Never `net.Broadcast` on a hot path. HUD paint under 0.4ms — cache `Material()` and `surface.CreateFont` at load, never inside a paint function.

## Security

Assume every client is hostile. Server-side validation on every economy net message. Rate-limit all net receivers. Never trust a client-sent price, quantity or target.

---

## Current status

**Phase: 2 — Classic economy.** Phases 0–1 code layers complete and verified (see `docs/phase-reports/`). Phase 2 install + code layer complete and verified (2026-07-31); phases 1 and 2 both open pending in-game work.

Done (Phase 1): bKeypads + SH Safe Zones installed; 14-zone registry with print-only capture tools; zone-multiplier door pricing; spawn layer; FPP tuning; published base-building rules. 20-agent review, 6 findings fixed (`78d7964`).

Done (Phase 2):
- [x] 13 purchased economy addons installed and licensed (printers, Bitminers 2, Cryptos, RetroMiner, Gold Digger, GrowOP 2, MethLab 2, Cocaine Factory, pVault, Mayor, Executioner, CCTV, Xenin Inventory)
- [x] ArcCW + Gunsmith Offensive weapon base installed (free)
- [x] `PassiveBudgetTotal` single dial **live** — `sv_passive_tuning.lua` derives printer/miner payouts from it via stated reference setups, overriding addon config tables (no purchased file edited)
- [x] Donator mining advantage removed (brief §5.8 lateral-only)
- [x] Faucet/sink tracking + `meridian_economy` diagnostic
- [x] 8 ArcCW shipments in two tiers; tier 3 held for Phase 4 Parts; stock arsenal/printer/drug-lab/gun-lab disabled
- [x] 21-agent adversarial review — 9 confirmed findings fixed (`06ff1f9`)

Blocking Phase 1 completion (in-game, Frank — see `docs/server-setup/INGAME_CHECKLIST.md`):
- [ ] Zone capture walk (boxes into `sh_config_zones.lua`) — door pricing is inert until then
- [ ] Spawn points captured; SH Safe Zones created (spawn, PD lobby, hospital, shop strip)
- [ ] **Acceptance: spawn → buy door → build keypad base → be raided, and it feels good**

Blocking Phase 2 completion:
- [ ] **Acceptance: three test players earn, build, arm and raid**; then run `meridian_economy` and tune from real numbers (current payouts are derived from assumptions, never measured)

Blocking later phases:
- [ ] Factions + levelling — buy VoidFactions (~$16, covers both) or build custom. **Blocks §5.7 and §7.**

Non-blocking, carried forward: moderator-vs-user permission spot checks (needs a second account); bLogs Discord webhook dll (Phase 8); production items (refx.gg paths/MySQL/FastDL/first-join measurement) at spin-up.

Update this section at the end of every phase.

---

## Environment

- GMod server host: https://refx.gg (production)
- SSH / deploy method: refx.gg control panel — `TODO(frank)`: panel details when production spins up
- Server root path: production `TODO(frank)`; local test `testserver/srv/` inside this repo (gitignored)
- Local repo path: `C:\Users\frank\OneDrive\Desktop\ReFx-Products\DarkRP` (OneDrive is uninstalled — no sync)
- MySQL connection: local test `127.0.0.1:3316`, DB `meridian` (creds in gitignored `sv_database.lua`); production `TODO(frank)`
- Test server: **local Windows PC** — in-repo `testserver/`, managed via `scripts/local-testserver/` (see `docs/server-setup/LOCAL_TESTSERVER.md`). Live server is separate (refx.gg).

Frank works from Windows/PowerShell locally. Production paths come from the refx.gg panel — ask if they aren't specified above.

---

## Session workflow

1. Read the brief's §0 and the current phase section.
2. State which phase you're working on and what you intend to do.
3. Work. Commit in logical chunks.
4. End with: what was built, what wasn't, what's blocked, and updated status above.
5. **Stop at the phase boundary.** Do not start the next phase without being asked.
