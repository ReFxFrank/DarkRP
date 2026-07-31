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

**Phase: 0 — Environment.** Local half complete (2026-07-31); server half blocked on environment access.

Done:
- [x] Git repo initialised covering `darkrpmodification/` and `meridian/`
- [x] Stock FPtje darkrpmodification vendored as customisation baseline
- [x] `meridian/` skeleton: loader, net registry, config, lang, `MERIDIAN.Log`, group/whitelist helpers, mysqloo scaffold, sql/ migration convention
- [x] ULX group ladder defined (`user → donator → vip → trialmod → moderator → admin → superadmin → owner`) in config + runbook
- [x] Server setup runbook: `docs/server-setup/PHASE0_SERVER_SETUP.md`

Blocking before Phase 1:
- [ ] Environment section below filled in by Frank (host, deploy, paths, MySQL)
- [ ] Purchased addon files extracted to `addons/` (Phase 0 itself needs only Anti-Crash)
- [ ] ULib + ULX installed on the server, ladder created, CAMI resolution verified per addon
- [ ] MySQL connects on the server (`[MERIDIAN:db] Connected` in console)
- [ ] First-join time measured — the map is a 430 MB client download
- [ ] Factions + levelling — buy VoidFactions (~$16, covers both) or build custom. **Blocks §5.7 and §7.**

Update this section at the end of every phase.

---

## Environment

`TODO(frank)`: fill in before first session.

- GMod server host:
- SSH / deploy method:
- Server root path:
- Local repo path:
- MySQL connection:
- Test server (separate from live?):

Frank works from Windows/PowerShell locally; the GMod server runs on a remote box. Do not assume paths — ask if they aren't specified above.

---

## Session workflow

1. Read the brief's §0 and the current phase section.
2. State which phase you're working on and what you intend to do.
3. Work. Commit in logical chunks.
4. End with: what was built, what wasn't, what's blocked, and updated status above.
5. **Stop at the phase boundary.** Do not start the next phase without being asked.
