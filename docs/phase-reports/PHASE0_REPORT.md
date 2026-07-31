# Phase 0 Report — Environment

Written 2026-07-31. Phase 0 is split: the **local half is complete**, the
**server half is blocked** on environment access and is fully specified in
[PHASE0_SERVER_SETUP.md](../server-setup/PHASE0_SERVER_SETUP.md).

## What was built

- **Git repo** at the project root (`main`), covering `darkrpmodification/` and
  `meridian/` as the brief requires. Version control is the admin tool from here on.
- **Docs relocated** — brief + asset matrix moved into `docs/` so CLAUDE.md's
  `@docs/...` imports actually resolve (they were silently failing at the root).
- **Stock FPtje darkrpmodification vendored** (official free repo, `.git`
  stripped) — every future job/entity/shipment change is diffable against stock.
- **`meridian/` skeleton** per the brief's appendix layout:
  - `autorun/sh_meridian_init.lua` — explicit-order loader (config → lang → core
    → modules), realm by filename prefix, no directory magic
  - `autorun/sh_net.lua` — the single net-string registry (empty until Phase 4)
  - `config/sh_config_core.lua` — log toggle, **the ULX group ladder**, whitelist
    fallback map
  - `config/sv_database.lua.example` — credentials template; real file gitignored
  - `lang/en.lua` — `MERIDIAN.L` with visible-fallback on missing keys
  - `core/sh_log.lua` — `MERIDIAN.Log(category, ...)`, console until bLogs (Phase 8)
  - `core/sh_util.lua` — `GroupRank` / `IsGroupAtLeast` / `HasWhitelist` with the
    bWhitelist-first, ULX-fallback seam (adapter lands Phase 3)
  - `core/sv_db.lua` — mysqloo scaffold, degrades gracefully without module/config
  - `sql/README.md` — migration convention (`NNN_description.sql`, never edit applied)
  - Empty module dirs: economy, drop, heat, outbreak, progression, family, ui
- **Group ladder defined:** `user → donator → vip → trialmod → moderator → admin
  → superadmin → owner` — in config and in the runbook's ULX commands.
- **Server setup runbook + server.cfg.example** — srcds x86-64, DarkRP,
  ULib-then-ULX, ladder creation, MySQL/mysqloo, workshop delivery for the
  430 MB map, first-join measurement protocol, per-addon CAMI checklist.

## Verification

An 11-agent adversarial review (3 lenses → per-finding verification) ran against
everything above. **6 findings confirmed, all fixed** (commit `355ebf7`): missing
`-authkey` for workshop downloads, dead ULib/ULX "releases" links (repos publish
none — clone instead), `srcds_run` vs `srcds_run_x64` mismatch with the 64-bit
mysqloo binary, unquoted SteamCMD `-beta` silently installing the wrong branch,
collection-ID misuse of `resource.AddWorkshop`, and a `MERIDIAN.DB.Connected`
clobber on Lua autorefresh. One finding rejected (`.gitattributes` `.example`
line endings — no broken outcome on the documented deploy path).

## What was NOT built (deliberately)

- No jobs, zones, economy, keypads, or anything Phase 1+. No Drop code.
- No bWhitelist adapter — Phase 3, once the addon is present and its API confirmed.
- No SQL schema or migration runner — lands with the first persistent feature.
- No ULib/ULX files vendored into this repo — they install on the server per runbook.

## Blocked — needs Frank

1. **CLAUDE.md → Environment section** — host, SSH/deploy method, server root,
   MySQL connection, test-vs-live. Everything server-side waits on this.
2. **Purchased addon files** — Phase 0 needs only Anti-Crash; the rest per the
   matrix install list as phases need them.
3. **Steam Web API key** for workshop downloads (runbook §0 — keep it out of the repo).
4. **VoidFactions decision** (~$16, closes both the faction and levelling gaps) or
   budget a custom build. Blocks §5.7 and §7 — decision needed before Phase 3 ends.
5. Server-side acceptance run: boot clean, client join, DB connect, ladder via
   `ulx who`, CAMI checks per addon, **first-join time measured** (430 MB map).

## Caveats carried forward

- **ULib stores groups/bans in flat files** (`data/ulib/`), not MySQL — no
  cross-server rank sync if refx.gg ever runs a second instance. Noted per brief
  §3; deliberately not solved.
- **Brief §3 inaccuracy flagged:** it says to source ULib/ULX from "GitHub
  releases" — neither repo has ever published one. The runbook clones the
  default branch instead; the brief text itself was left untouched.
- Two install-list addons are delisted (`ZRewards 2`, `GlorifiedMap`) —
  replacements to plan per matrix §4; not a Phase 0 concern.
