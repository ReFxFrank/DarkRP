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

**Phase: 0 — Environment.** Local test server fully operational (2026-07-31). Production (refx.gg) pending.

Done:
- [x] Git repo initialised covering `darkrpmodification/` and `meridian/`
- [x] Stock FPtje darkrpmodification vendored as customisation baseline
- [x] `meridian/` skeleton: loader, net registry, config, lang, `MERIDIAN.Log`, group/whitelist helpers, mysqloo scaffold, sql/ migration convention
- [x] **Local test server live**: GMod DS x86-64 + DarkRP + ULib/ULX + map + MariaDB + mysqloo, in-repo `testserver/`, scripted in `scripts/local-testserver/`
- [x] Boots clean: zero Lua errors, `MERIDIAN v0.0.1 loaded`, `[MERIDIAN:db] Connected to MySQL`, VAC secure
- [x] ULX group ladder **live and restart-persistent** (`user → donator → vip → trialmod → moderator → admin → superadmin → owner`); Frank (`STEAM_0:0:201160430`) = `owner`
- [x] Server setup runbook + local doc: `docs/server-setup/`

- [x] Client connect verified — Frank joined the local server with `owner` rank (2026-07-31, via `connect 192.168.1.204`)

- [x] Phase 0 purchased addons downloaded from Frank's GmodStore account and installed: Anti-Crash, AWarn3, Admin Popups, bWhitelist, bLogs, Billy's Admin Sits, Billy's Physgun Enhancer (+ GmodAdminSuite base/config, XEON DRM module). Zips staged in gitignored `vendor/gmodstore/`.
- [x] CAMI verified live: all 8 ladder groups registered with CAMI; AWarn3's six `awarn_*` privileges registered and granted via ULX groups

- [x] XEON licenses linked (Frank, in-game) — activation boot shows `Loaded [GAS]` for all four Billy's addons, zero Lua errors

**Phase 0 is complete on the test environment.** Remaining before Phase 1:
- [ ] Factions + levelling — buy VoidFactions (~$16, covers both) or build custom. **Blocks §5.7 and §7.**

Non-blocking, carried forward: moderator-vs-user permission spot checks (needs a second account); bLogs Discord webhook dll (Phase 8); production items (refx.gg paths/MySQL/FastDL/first-join measurement) at spin-up.

Deferred to production spin-up (refx.gg): panel/root path details, production MySQL, FastDL/workshop delivery, **first-join time measurement** (430 MB map — meaningless on localhost).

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
