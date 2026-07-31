# MERIDIAN — Resolved Asset Matrix

**Source:** gmodstore.com purchases, account `76561198362586588`
**Read:** 31 Jul 2026 · **69 products owned · $632.07 lifetime**
**Supersedes:** §2 of `MERIDIAN_DarkRP_Build_Brief.md` — Phase 0 is now complete.

---

## 1. GAPS

| # | Gap | Status |
|---|---|---|
| **1** | **Admin mod** | ✅ **RESOLVED — ULX + ULib.** You own AWarn3, Billy's Admin Sits, Billy's Physgun Enhancer and Admin Popups; every one is a *supplement to* an admin mod, not an admin mod. ULX is the base they hook into. Free, CAMI-compatible, mature. Install ULib **first**, then ULX, from TeamUlysses GitHub releases (Workshop copies lag on x86-64 fixes). Setup detail in brief §3. |

These two still block the build. Nothing in the library fills them.

| # | Gap | Why it blocks | Options |
|---|---|---|---|
| **2** | **No gang / faction system** | §5.7 needs three families × five ranks with persistent membership and territory. Elite Party System is a party system and is delisted. | **VoidFactions** (~$16 — also brings a skill tree, which fills gap 3) · **Brick's Gangs** · build custom in Phase 5 |
| **3** | **No levelling / XP system** | §7 gates jobs and licences behind levels. Xenin Battle Pass is a season track, not a level system — it can't gate job access. | **VoidFactions** (covers both) · **Brick's Essentials** · build custom in Phase 6 |

**Cheapest resolution: VoidFactions ≈ $16 closes both remaining gaps.** Otherwise budget roughly a full extra agent session for custom faction + levelling work.

Also absent, but free options are genuinely best-in-class: **weapon base** (ArcCW), **prop protection** (FPP, bundled with DarkRP), **anti-cheat** (nothing owned — ULX plus server-side validation in Phase 8 covers most of it).

---

## 2. THE THREE FINDS THAT IMPROVE THE DESIGN

I wrote the original brief blind. These three change it for the better.

### 2.1 `Mayor (Taxes, Vault, Laws, Leaderboards, Licenses & More)` → collapses most of §5

I hand-designed a Policy system: mechanical laws, a duty rate, a treasury the Administrator spends from, and licences. You already own an addon that does taxes, laws, a vault, and licensing. **Retheme rather than rebuild** — "Mayor" becomes *Administrator*, the vault becomes the *MPA treasury*, licences map straight onto the §6 permit list. Phase 5 drops from a full build to a configuration-plus-adapter job. Only the Heat system stays custom.

### 2.2 `Bitminers 2` + `Cryptos` → depth underneath the classic printer loop

> **⚠️ REVISED in brief v2.** This section originally said to drop money printers entirely. Frank has since specified a **classic DarkRP feel**, and printers are core to that. **Run both** — see brief §4.2.

`Bitminers 2` (miner shelves, power sources, upgrades, animations) is not a printer replacement so much as the **tier above** one. Printers are the cheap, loud, easily-raided entry income. Miners have management depth — power draw, shelf capacity, upgrade paths — and are what a player graduates into.

Run them as **one income budget split across two tiers (~40% printers / ~60% miners)**, not two full incomes. A player with both should earn meaningfully more than one with either, but nowhere near double.

Then `Cryptos` (real market data, MySQL) turns surplus into a **volatile asset instead of flat cash** — the money sink DarkRP economies never have. Nobody hoards $4M when holding is a decision with downside.

### 2.3 `Zero's GenLab (Disease, Virus Script)` → an original hook I couldn't have planned

A deepwater port is a disease vector. That is historically the *entire reason* ports have customs authorities. GenLab lets you make that mechanical:

- Contaminated manifest containers can carry an outbreak — a real risk to weigh against hijacking one
- **Quarantine** becomes an Administrator policy alongside curfew and duty rate
- **Trauma Surgeon, Pharmacist and Paramedic stop being filler jobs** and become the response to a server-wide event
- Compliance gets a non-violent mandate that isn't just "arrest criminals"
- Criminals get a weapon that isn't a gun

This ties the medical branch to the manifest loop, which was the weakest part of my original job roster. Fold it into Phase 4.

---

## 3. INSTALL LIST

Install these. Nothing else.

### Core infrastructure
| Slot | Product | Note |
|---|---|---|
| Admin mod | **ULX + ULib** (free) | Install ULib first. TeamUlysses GitHub, not Workshop. |
| Logging | `Billy's Logs (bLogs)` | Wire `MERIDIAN.Log` to this |
| Job whitelist | `Billy's Whitelist (bWhitelist)` | Backs `MERIDIAN.HasWhitelist` |
| Inventory | `Xenin Inventory` | Only inventory owned — no alternative |
| Performance | `Anti-Crash` | Install early; supports the tick budget |
| Donations | `Prometheus` | Lateral-only premium — see brief §4.7 |

### Interface — **one of each, this is not optional**
| Slot | Chosen | Rejected |
|---|---|---|
| F4 menu | `Onyx F4` (2024, newest) | Xenin F4 · Arivia F4 · aMenu *(delisted)* |
| Scoreboard | `VG Scoreboard` (2026, admin actions, profiles) | SH Scoreboard Lounge · Metro Style TAB *(delisted)* |
| HUD | `aHUD` — or build custom in Phase 7 | RayHUD *(delisted)* · Dying Light HUD · StarWars TOR HUD |
| Chatbox | `Atlas Chat` | SCB Chatbox *(delisted)* |
| Loading screen | `Crystal Load` | SleekLoad · Galaxy Tools *(delisted)* |
| Escape menu | `3D Escape Menu` | — |

You own **four F4 menus, four HUDs, three scoreboards and three loading screens.** Installing two of any of these is the single fastest way to break a GMod server — they fight over the same hooks and `ScreenClick` handlers. Pick one per row and delete the rest from the collection.

### Economy
| Role | Product |
|---|---|
| Passive income — entry tier | `NEW Money Printers by Tomas` ⚠️ 2017 vintage; replace if creaky on x86-64 |
| Passive income — progression tier | `Bitminers 2` |
| Speculation / sink | `Cryptos` |
| T0 salvage | `Zero's RetroMiner` |
| Secondary material | `Zero's Gold Digger` |
| Bank / ATM | ⚠️ Blue's ATM is delisted — use Xenin Inventory's banking or build custom |

### Crime
| Role | Product | Rejected |
|---|---|---|
| Heist | `pVault` (masks, safes) | DarkRP Bank Robbery System 2 |
| Hitman | `Executioner` | — |
| Drugs — entry | `Zero's GrowOP 2` | Ultimate Weed Harvesting |
| Drugs — mid (T3 precursor) | `Zero's MethLab 2` | Zero's MethLab v1 · Enhanced Meth Lab *(delisted)* |
| Drugs — high | `The Cocaine Factory` | — |
| Disease | `Zero's GenLab` | — |
| Keypads / breaching | `Billy's Keypads & Keycards` | — |
| Surveillance | `CCTV System` | — |

`Magic Mushroom Factory` and `Lean Production` are optional flavour — add only after the core three drugs are balanced.

### Government
| Role | Product |
|---|---|
| Policy, tax, treasury, licensing | **`Mayor`** — retheme to Port Authority |
| Vehicles | `VCMod Main` |
| Emergency lighting | `VCMod ELS` — Compliance and Paramedic only |
| Safe zones | `SH Safe Zones` (rejected: `Safe Zone`, older) |

### Progression & retention
| Role | Product | Note |
|---|---|---|
| Levels / XP | ⚠️ **GAP** | Blocks §6 job gating |
| Factions | ⚠️ **GAP** | Blocks §4.6 |
| Season track | `Xenin Battle Pass` | Cosmetic rewards only |
| Case opening | `VoidCases` | Feeds the season track |
| Casino | `pCasino` — **one only** | Rejected: mCasino · CoinPusher · Scratchcards · Xenin Coinflip · Blue's Slots *(delisted)* |
| Daily / Discord rewards | `ZRewards 2` | ⚠️ Delisted — see §4 |

### Admin quality-of-life
`AWarn3` (rejected: AWarn2) · `Billy's Admin Sits` · `Billy's Admin Physgun Enhancer` · `Admin Popups`

---

## 4. DELISTED PRODUCTS — RISK REGISTER

Fifteen products are flagged **Inactive**, meaning the author has delisted them. Your licence is still valid and the files still work, but there will be no compatibility fixes. On a game that ships breaking updates, treat every one as a liability with a shelf life.

**Delisted but recommended anyway** (accept the risk, plan a replacement):
- `ZRewards 2` — no owned alternative for Discord/daily-login rewards
- `GlorifiedMap` — useful for manifest hijack route tracking, but write the route logic so it degrades gracefully without a map addon

**Delisted and already rejected** — no action needed: RayHUD · SCB Chatbox · Galaxy Tools · Blue's ATM · Server Crash Screen · Metro Style TAB · Blue's Slots · aNPCs · Wall Widgets · aMenu · Enhanced Meth Lab · Elite Party System · SFPortal *(MyBB forum theme — irrelevant to this build)*

---

## 5. `DConfig` — RESOLVED: DO NOT INSTALL

You own `DConfig` (in-game editing of jobs, shipments, categories). **Decision: skip it. Everything stays hardcoded in version-controlled Lua files.**

This was the right call. In-game editors create a second source of truth, and at runtime DConfig usually wins — meaning an edited job file silently changes nothing in-game and you spend an evening working out why. File-based jobs are diffable, reviewable, revertible, and survive a database wipe.

**Agent: do not install DConfig. Do not suggest it, or any other in-game job editor, at any point in this build.**

### Consequences to plan for

Hardcoded config is the right trade, but it has costs. Mitigate them deliberately:

| Cost | Mitigation |
|---|---|
| Job changes need a restart to take effect | Daily scheduled restart is already in brief §9. Batch job edits between restarts rather than pushing one at a time. |
| Staff can't hotfix a typo live | Accept it. A wrong salary for four hours is cheaper than a split-brain config. |
| ~115 jobs is a lot of hand-authored Lua | The agent must write them in a **strictly consistent, hand-editable format** — one file per category, jobs sorted, identical key ordering, no clever metaprogramming. Frank has to be able to open `jobs/criminals.lua` and change a number without reading the whole file. |
| No UI for balance passes | The `meridian_economy` diagnostic (brief §4.2) becomes more important, not less. It's how you find what needs editing. |

**Put `darkrpmodification/` and `meridian/` in a git repo from Phase 0.** With no in-game editor, version control *is* the admin tool — it's how changes get reviewed, tracked and rolled back.

---

## 6. FULL INVENTORY — 69 PRODUCTS

`✅` install · `➖` redundant, skip · `⚠️` delisted · `❌` superseded

| Product | Purchased | Verdict |
|---|---|---|
| Billy's Keypads & Keycards (bKeypads) | Apr 2026 | ✅ |
| Zero's GrowOP 2 (Weed) | Apr 2026 | ✅ |
| Zero's MethLab 2 (Drug) | Apr 2026 | ✅ |
| Bitminers 2 | Apr 2026 | ✅ economy backbone |
| Cryptos | Apr 2026 | ✅ economy backbone |
| VG Scoreboard | Apr 2026 | ✅ |
| Executioner (Hitman) | Mar 2024 | ✅ |
| Mayor (Taxes, Vault, Laws, Licenses) | Mar 2024 | ✅ **key** |
| Zero's GenLab (Disease, Virus) | Mar 2024 | ✅ **key** |
| Bitminers (v1) | Mar 2024 | ❌ superseded by v2 |
| Onyx F4 | Mar 2024 | ✅ chosen F4 |
| ZRewards 2 | Nov 2021 | ✅ ⚠️ delisted |
| Zero's CoinPusher | Nov 2021 | ➖ |
| Zero's Scratchcards | Nov 2021 | ➖ |
| pVault (bank heist, masks, safes) | Nov 2021 | ✅ chosen heist |
| Zero's Gold Digger | Nov 2021 | ✅ |
| Zero's RetroMiner | Nov 2021 | ✅ T0 salvage |
| SH Safe Zones | Nov 2021 | ✅ |
| RayHUD | Nov 2021 | ⚠️ ➖ |
| 3D Escape Menu | Nov 2021 | ✅ |
| Magic Mushroom Factory | Nov 2021 | ➖ optional |
| Billy's Admin Sits | Nov 2021 | ✅ |
| Billy's Admin Physgun Enhancer | Nov 2021 | ✅ |
| The Cocaine Factory | Nov 2021 | ✅ high-tier drug |
| SH Scoreboard Lounge | Nov 2021 | ➖ |
| SCB Chatbox | Nov 2021 | ⚠️ ➖ |
| mCasino | Nov 2021 | ➖ |
| AWarn3 | Nov 2021 | ✅ |
| Crystal Load | Nov 2021 | ✅ chosen loading screen |
| VoidCases | Nov 2021 | ✅ |
| pCasino | Nov 2021 | ✅ chosen casino |
| Xenin Coinflip | Nov 2021 | ➖ |
| Xenin F4 | Nov 2021 | ➖ |
| Anti-Crash | Nov 2021 | ✅ |
| Billy's Whitelist (bWhitelist) | Jan 2020 | ✅ |
| StarWars: TOR F4/SB/HUD | Jan 2020 | ➖ wrong gamemode |
| Xenin Battle Pass | Dec 2019 | ✅ season track |
| Xenin Inventory | Dec 2019 | ✅ only inventory |
| Lean Production | Dec 2019 | ➖ optional |
| Zero's MethLab (v1) | Dec 2019 | ❌ superseded |
| DConfig | Jul 2019 | ➖ **skip — decided.** File-based jobs only (§5) |
| Galaxy Tools (loading) | Jul 2019 | ⚠️ ➖ |
| Billy's Logs (bLogs) | Jul 2019 | ✅ |
| Admin Popups | Jul 2019 | ✅ |
| aHUD | Jul 2019 | ✅ chosen HUD |
| SleekLoad | Apr 2018 | ➖ |
| Blue's ATM | Apr 2018 | ⚠️ ➖ |
| SFPortal (MyBB theme) | Apr 2018 | ⚠️ ➖ irrelevant |
| DarkRP Bank Robbery System 2 | Apr 2018 | ❌ pVault supersedes |
| Server Crash Screen | Apr 2018 | ⚠️ ➖ |
| Atlas Chat | Apr 2018 | ✅ chosen chatbox |
| Metro Style TAB Menu | Oct 2017 | ⚠️ ➖ |
| Blue's Slots | Oct 2017 | ⚠️ ➖ |
| aNPCs | Oct 2017 | ⚠️ ➖ |
| Dying Light HUD | Oct 2017 | ➖ |
| VCMod Main | Oct 2017 | ✅ |
| VCMod ELS | Oct 2017 | ✅ |
| GlorifiedMap | Oct 2017 | ✅ ⚠️ delisted |
| CCTV System | Oct 2017 | ✅ |
| Wall Widgets (Voice) | May 2017 | ⚠️ ➖ |
| AWarn2 | May 2017 | ❌ AWarn3 supersedes |
| aMenu (F4) | May 2017 | ⚠️ ➖ |
| Enhanced Meth Lab | Mar 2017 | ⚠️ ❌ |
| Safe Zone | Mar 2017 | ❌ SH Safe Zones supersedes |
| Arivia DarkRP F4 | Mar 2017 | ➖ |
| NEW Money Printers by Tomas | Mar 2017 | ✅ entry-tier income (v2 reversal) |
| Elite Party System | Mar 2017 | ⚠️ ➖ |
| Ultimate Weed Harvesting | Mar 2017 | ❌ GrowOP 2 supersedes |
| Prometheus (donation store) | Mar 2017 | ✅ |

**Net: 32 install · 37 skip.** Roughly half your library is 2017–2018 vintage that's been superseded by your own later purchases — which is normal and fine. The 2024–2026 block is where the real value is, and it's unusually well-suited to this build.

---

## 7. UPDATED PHASE 0 STATUS

- [x] Purchase list read — 69 products
- [x] Capability matrix resolved
- [x] Redundancy conflicts identified and adjudicated
- [x] **Admin mod decided — ULX + ULib**
- [x] **DConfig decided — skip. All config hardcoded in Lua (§5)**
- [ ] ULib + ULX installed (in that order) and group ladder defined
- [ ] `darkrpmodification/` and `meridian/` initialised as a git repo
- [ ] Faction + levelling decision (buy VoidFactions ~$16, or budget custom build)
- [ ] Files downloaded from GmodStore account and extracted to `addons/`

**Agent: ULX is the admin mod. Do not evaluate alternatives or reopen this decision.** Every permission check in this build resolves against ULX groups via CAMI — confirm each purchased addon picks them up during Phase 0 rather than assuming it.
