# Phase 2 Report — Classic Economy

Written 2026-07-31. **Code and install layer complete and verified; the phase
stays open** until the three-player earn/build/arm/raid playtest passes, which
is Phase 2's actual acceptance bar.

## What was installed

Thirteen purchased products downloaded from Frank's GmodStore account and
extracted into the test server (zips archived in gitignored `vendor/gmodstore/`):

| Role | Product |
|---|---|
| Passive — entry tier | NEW Money Printers by Tomas 1.0.3 |
| Passive — progression | Bitminers 2 v2.0.4 |
| Speculation / sink | Cryptos 1.1.6 |
| Active, non-combat | Zero's RetroMiner 2.3.8 · Zero's Gold Digger 1.1.6 |
| Drugs | GrowOP 2 1.6.5 → MethLab 2 1.4.8 → Cocaine Factory 1.5.8 |
| Heist | pVault 2.1.10 |
| Government | Mayor 1.2.2 |
| Crime support | Executioner 2.3 · CCTV System 1.3.5c |
| Inventory | Xenin Inventory 1.6.3 |

Plus the free weapon base: **ArcCW** (official GitHub) and the **Gunsmith
Offensive** weapon pack (Workshop 2257255110, extracted with script 06).
All licensed products authenticated under Frank's existing XEON link.

## What was built

- **`sh_config_economy.lua`** — the single dial. `PassiveBudgetTotal` ($/hour
  for a player running both tiers), the locked 40/60 printer/miner split, and
  explicit **reference setups** (how many printers/miners at what upgrade level)
  so the budget means something concrete.
- **`sv_passive_tuning.lua`** — the adapter that makes the dial real. Derives
  per-payout numbers from the budget and applies them by overriding each addon's
  own global config table at `InitPostEntity`. **No purchased file is edited.**
  Also flattens Bitminers' donator mining rates — stock shipped VIP groups at up
  to 2.7× regular players, which is vertical progression the brief bans (§5.8).
- **`sv_tracking.lua`** — faucet/sink counters on DarkRP's verified purchase
  hooks, plus a `playerWalletChanged` residual catch-all so the purchased
  addons' bare `addMoney` payouts are visible even without per-addon adapters.
- **`sv_diagnostic.lua`** — `meridian_economy`: per-category faucet/sink totals
  and rates, net flow with an inflating/deflating verdict, money in circulation,
  top 10 balances, and the derived budget targets to tune against.
- **Gun dealer stock** — 8 ArcCW shipments in two live tiers (pistols $4.5k–9k,
  long guns $7.5k–12.5k). Tier 3 (AWP, M249, G3) is written but commented out:
  those are the guns money must never buy, pending Phase 4 Contraband Parts.
- **darkrpmodification hygiene** — stock CS:S shipments, stock money printer and
  drug lab all disabled (one arsenal, one faucet); Gun lab disabled so the Gun
  Dealer *is* the arms trade; `restrictbuypistol` on; salary tick to 300s.

## Verification

21-agent adversarial review across three lenses, every finding verified against
the real DarkRP source. **9 confirmed findings, all fixed** (commit `06ff1f9`).
The important ones were invisible to a clean boot:

- **Salary was never counted.** `ch_mayor` registers a `playerGetSalary` hook
  that returns a non-nil value on every path, which aborts the remaining hook
  chain — our counter never ran. Fixed with monitor-high priority.
- **`playerBought` is not a real hook name** (DarkRP builds `playerBoughtDoor`
  / `playerBoughtVehicle` by concatenation), so the door sink recorded nothing.
- **`playerBoughtAmmo` passes four arguments, not three** — `cost` was binding
  to an Entity, silently rejected by the number guard.
- **Circulation was double-counted**: DarkRP writes a second legacy row per
  player, so both the total and the top-10 were doubled.
- **Every passive faucet was uncounted** — the whole thing the brief asks us to
  balance. Hence the residual catch-all.
- **The budget dial was inert documentation** while printers and miners ran at
  stock defaults far above it. Hence the tuning adapter.

Two verifier agents were flagged for over-broad inspection of the local test
database while confirming the double-count. Only Frank's own test character
exists in it; no data was carried into the fix or this report.

## Open — the Phase 2 acceptance bar

1. **Three-player playtest**: earn, build, arm, raid. The brief's bar is that
   this works *without any custom system existing*.
2. **Run `meridian_economy` after the playtest** and check the numbers are
   believable — this is the first real data the dial has ever seen.
3. **Tune from that data.** Current payouts are derived from stated assumptions,
   not measurements: $3/print base, 0.00044 BTC/tick. If the reference setups in
   config are wrong about how players actually play, the payouts are wrong too —
   change the reference numbers, not the payouts.
4. Drug, mining, pVault and Cryptos payouts are **installed at stock defaults**
   and not yet budget-integrated — they are active income, not passive, so they
   sit outside `PassiveBudgetTotal` by design, but they still need a balance
   pass once the playtest shows what they actually yield.

## Deliberately not done

- No jobs (Phase 3), no Drop or Contraband Parts (Phase 4), no Heat (Phase 5).
- Mayor, pVault, CCTV, Cryptos and the drug chain are installed and loading but
  not configured or rethemed — configuration belongs to the phases that use them.
- Money sinks from brief §4.4 that depend on later systems (Drop auctions, Heat
  laundering, taxes) are untracked because they do not exist yet.
