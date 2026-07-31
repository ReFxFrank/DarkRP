# MERIDIAN — DarkRP Server Build Brief **v2**

**Target agent:** Claude Opus 5 / Fable 5 via Claude Code
**Owner:** Frank (refx.gg)
**Gamemode:** DarkRP 2.7 (FPtje) · **Map:** `rp_downtown_tits_v2_modern`
**Companion doc:** `MERIDIAN_Asset_Matrix.md` — 69 owned products, resolved
**Revision:** v2 supersedes v1. Pivoted to a classic DarkRP core after owner feedback.

---

## 0. AGENT OPERATING INSTRUCTIONS — READ FIRST

You are building a **classic-feel DarkRP server** with one original mechanic layered on top. This brief is your source of truth. Work phases **in order**.

### Hard guardrails

1. **Never edit files inside `garrysmod/addons/<purchased_addon>/`.** Every purchased addon has an update path; modifying internals means the next update wipes your work. All customisation goes in:
   - `garrysmod/addons/darkrpmodification/` — jobs, entities, shipments, config
   - `garrysmod/addons/meridian/` — our custom logic (you create this)
   Use hooks, the addon's own config, or its public API. If an addon exposes no hook you need, write an adapter in `meridian/` — never a patch in place.

2. **Never edit `gamemodes/darkrp/`.**

3. **All licensed content is supplied by Frank.** Purchased addons will be extracted into `addons/`. You do not download, source, mirror or reconstruct any paid addon. If a capability has no addon present, use the free fallback or write it yourself, and flag the gap in your phase report. Never touch, disable or work around a licensing check; if one blocks you, stop and report it.

4. **One phase per commit series.** Each phase ends with: server boots clean, zero Lua errors, acceptance criteria met, written report.

5. **Performance budget is a requirement.** Server tick under 6ms at 40 players. Prefer timers over `Think`. Prefer networked deltas over full state pushes. Never `net.Broadcast` on a hot path. `Anti-Crash` is installed in Phase 0 — it is not a substitute for writing efficient code.

6. **All configuration is hardcoded in version-controlled Lua. No in-game editors.** `DConfig` is owned but deliberately not installed. **Do not install it, do not suggest it, and do not propose any other in-game job or shipment editor at any point in this build.** Two sources of truth means the file you edit silently loses to the database, and that failure is miserable to diagnose.

   This puts a real obligation on you: **~115 jobs of hand-authored Lua must stay hand-editable by a human.** One file per category. Jobs sorted. Identical key ordering in every job table. No metatables, no loops generating job definitions, no clever abstraction. Frank must be able to open `jobs/criminals.lua`, find the Hitman, change one number and close it — without reading the rest of the file. Terseness is not a virtue here; predictability is.

   **Initialise `darkrpmodification/` and `meridian/` as a git repo in Phase 0.** With no in-game editor, version control *is* the admin tool — it's how changes get reviewed, tracked and rolled back.

### Working conventions

- Lua only. No transpilers, no build step. This must be debuggable by a human at 3am.
- Every file opens with a two-line header: purpose, phase that created it.
- All tunables in `meridian/lua/meridian/config/`. Zero magic numbers in logic files.
- All player-facing strings in `meridian/lua/meridian/lang/en.lua`.
- Net strings registered once in `sh_net.lua`, never inline.
- Use `MERIDIAN.Log(category, ...)` for all logging, wired to `bLogs` in Phase 8.

---

## 1. DESIGN PHILOSOPHY — the thing that makes this brief work

> **Build a great classic DarkRP server first. Layer the original mechanic on top of it afterward.**

This is the central architectural decision and it drives every phase boundary below.

**Phases 1–3 produce a complete, shippable, classic DarkRP server**: printers, bitcoin miners, base building, keypads and fading doors, raiding, gun dealers, mayor and police, the full chaotic energy people actually log in for. If the project stopped there, Frank would have a good server.

**Phase 4 adds The Drop** — the one mechanic no other server has. It is *additive*. Nothing in Phases 1–3 depends on it. If Phase 4 slips, the server still works.

This matters because the single most common way an ambitious GMod server dies is that the clever bespoke system isn't finished, and the clever bespoke system was load-bearing. Don't build it that way.

### What "classic feel" means, concretely

Classic DarkRP is a **base-building and raiding game with a money faucet attached.** The loop is:

> earn passive money → buy props, keypads and guns → build a base → defend it → raid someone else's → repeat

Everything in this brief serves that loop or gets cut. Specifically:

- **No crafting chains.** v1 had a four-tier smelter → fabricator → machinist material economy. **It's cut.** It was the least classic thing in the brief and pure friction against the loop above. One contraband material replaces all of it (§4.3).
- **Printers stay.** I argued against them in v1. Frank's call overrides that, and he's right for this brief — printers *are* the classic feel. See §4.2 for how to run them without wrecking the economy.
- **The fiction stays light.** v1 had a dense corporate-receivership backstory. Classic DarkRP is chaotic and doesn't take itself seriously; heavy lore fights that. Meridian is now just *a coastal city*. The name and the visual identity stay; the explanation goes. **Originality lives in the mechanics, not the lore.**
- **Job names read classic.** Police Department, City Government, Gun Dealer, Hobo, Mob Boss. Not "Compliance Officers."

### The three things that stay original

| Mechanic | Phase | Why it survives the pivot |
|---|---|---|
| **The Drop** | 4 | Scheduled contested content — the strongest retention mechanic there is. Additive, not load-bearing. |
| **Heat** | 5 | Strictly better than binary wanted/not-wanted, and invisible to a player who just wants to raid. |
| **Outbreaks** | 5 | Uses `Zero's GenLab`, which nobody else runs. Gives the medic branch a reason to exist. |

---

## 2. THE MAP — `rp_downtown_tits_v2_modern`

**Decided. Use `rp_downtown_tits_v2_modern`. Do not substitute another variant.**

Base map by Sugartits for TitsRP (2018), one of the most widely used DarkRP maps ever made. `_modern` is ThatCatGuy's 2022 rework: **same core layout, same building entrances, dupes from the original transfer over unchanged.** The new venues were placed in areas that were originally blank, so nothing familiar moved. Interiors are larger in places; entrances are not.

No CSS required. No separate content packs. VMF, BSP and content are public if you ever need to edit it.

### Geography

| Feature | Use in this build |
|---|---|
| **Ocean + beach** | The Drop arrives by sea |
| **Mining area** (under the forest) | `Bitminers 2` · `RetroMiner` · `Gold Digger` |
| **Bank near the fountain** | `pVault` heist target |
| **Lockable bank deposit boxes** *(new)* | Player stash mechanic, or a secondary `pVault` objective |
| **Massive police station** + escape route | PD, armoury, detention, Drop auctions |
| **Sewers + underground system** | Drop hijack escape, smuggling, contraband stashes |
| **Slums** + hobo building *(new)* | Cheap basing, drug labs, hobo territory |
| **Hospital** *(new)* | `GenLab` outbreak response. Medic / Surgeon / Pharmacist home base |
| **Casino** *(new)* | `pCasino`. Casino Owner job (§5.4) |
| **Nightclub** *(new)* | Nightclub Owner job (§5.4). No script owned — RP venue and event space |
| **Horse racing shop** *(new)* | **Bookmaker job (§5.6)** — give it a real venue instead of a title |
| **Industrial + rooftop access** *(new)* | Vertical basing, ambush positions on the Drop route |
| **Event arena** + playerclip toggle *(new)* | Staff events (§5.9) |
| **Forest area** | Outskirts, isolated basing |
| **Apartments / residential hotel** | Standard base building. Sliding doors, not rotating |
| **Church, basketball court, strip club** | Flavour, RP hubs |
| **Underwater cave + secrets** | Stash locations, event content |
| **Flatgrass above the map** | Admin sits, staff training |

### Zone naming

Keep it plain — classic DarkRP players navigate by landmark, not by lore name.

`The Docks` · `The Mine` · `The Slums` · `Main Street` · `The PD` · `The Underground` · `The Forest` · `The Hospital` · `Industrial`

### Breakable windows — a real design consequence

`_modern` makes most windows breakable. **This changes the basing meta and is not cosmetic.**

- Bases become meaningfully more raidable, which suits a raid-driven server
- Players are pushed toward interior fortification rather than window-camping
- Window-only defences stop working, and some long-time downtown players will complain about it

Write it into the published base rules (§6.1) rather than letting players discover it during their first raid.

### Variants — resolved, do not revisit

| Version | Verdict |
|---|---|
| `rp_downtown_tits_v2_modern` | ✅ **Chosen** |
| `rp_downtown_tits_v2` | Original. Fine, but forgoes three venues that serve owned addons |
| `rp_downtown_tits_v2.5` | Sidegrade |
| `rp_downtown_tits_v2.5_no_sewer` | ❌ Sewers are load-bearing for Drop escape routes |

### Two operational cautions

⚠️ **430 MB client download.** Configure FastDL properly and verify first-join time before launch, or you will lose players at the loading screen. Test this in Phase 0, not Phase 9.

⚠️ **Labelled beta, last updated October 2022.** Treat it as final rather than maintained — do not plan around future fixes. One reported gap: the nightclub isn't fully AI-noded. Irrelevant unless you run NPCs.

⚠️ **The author states the map is designed for high player counts.** Under ~20 concurrent it will feel empty. Factor this into launch marketing — a big map with a thin population reads as dead.

---

## 3. ASSETS

Fully resolved in **`MERIDIAN_Asset_Matrix.md`** — 69 products owned, 32 install, 37 skip. Read it before Phase 0.

### Admin mod: **ULX + ULib** — decided

**Use ULX. Do not evaluate alternatives, do not suggest SAM or ServerGuard, do not defer the choice.** This is settled and it unblocks Phase 0.

**Install order matters: ULib first, then ULX.** ULX will not load without ULib present. Source both from the TeamUlysses GitHub releases rather than the Workshop copies — the Workshop uploads lag behind on x86-64 fixes.

Setup requirements for the agent:

- **CAMI is the reason this works.** ULib registers CAMI privileges, so `bWhitelist`, `bLogs`, `AWarn3`, `Admin Popups`, `Billy's Admin Sits` and `Billy's Physgun Enhancer` will all find a permission provider and hook into ULX groups automatically. Verify each one resolves groups correctly during Phase 0 — do not assume.
- **Define the group ladder in Phase 0, not later.** Every job whitelist tier in §5 and every staff job in §5.9 resolves against a ULX group. Getting this wrong means redoing job gating in Phase 3.
  Suggested ladder: `user` → `donator` → `vip` → `trialmod` → `moderator` → `admin` → `superadmin` → `owner`
- **`MERIDIAN.HasWhitelist(ply, tag)`** should query `bWhitelist` first and fall back to a ULX group check, so job gating still functions if the whitelist addon fails to load.
- **XGUI (`!menu`)** is the admin interface. It is dated. That's the trade for free — do not spend time reskinning it; effort belongs in the player-facing UI in Phase 7.
- ⚠️ **ULib stores group and ban data in flat files under `data/ulib/`, not MySQL.** There is no native cross-server rank sync. If refx.gg ever runs a second Meridian instance, ranks will not follow players between them without custom sync work. Note this in the Phase 0 report; don't solve it now.
- Set `ulx logFile` on for a raw backstop, but **`bLogs` is the real logging system** — wire `MERIDIAN.Log` to bLogs, not to ULX.

### Two gaps still block the build

1. **No faction system.** VoidFactions (~$16) or custom. Blocks §5.7.
2. **No levelling system.** VoidFactions covers both, or custom. Blocks §7.

### One change from the matrix

The matrix rejected `NEW Money Printers by Tomas` in favour of `Bitminers 2`. **v2 reverses this — run both.** See §4.2. Note that the Tomas printer addon is from March 2017; if it shows its age on x86-64, a modern printer script is a ~$10 purchase and the most justified spend in this build.

---

## 4. THE ECONOMY

### 4.1 Structure

| Layer | Provides | Source |
|---|---|---|
| **Printers** | Entry passive income | `NEW Money Printers by Tomas` |
| **Bitcoin miners** | Progression passive income | `Bitminers 2` |
| **Mining** | Active income, non-combat | `RetroMiner`, `Gold Digger` |
| **Drugs** | Criminal active income | `GrowOP 2` → `MethLab 2` → `Cocaine Factory` |
| **Heists** | Burst income, high risk | `pVault` |
| **Contracts** | Steady income for legit jobs | Custom (Phase 6) |
| **The Drop** | **Access, not money** | Custom (Phase 4) |
| **Cryptos** | Optional sink for high balances | `Cryptos` |

### 4.2 Printers and miners — one budget, two tiers

Frank wants both. That's the classic feel and it's the right call — but **two stacked passive incomes is how DarkRP economies inflate to the point where money stops meaning anything.**

The fix is not to cut one. It's to treat them as **one income budget split across two tiers**, not two full incomes:

| | Printers | Bitcoin miners |
|---|---|---|
| **Role** | Entry tier | Progression tier |
| **Income share** | ~40% of the passive budget | ~60% |
| **Cost** | Cheap | Expensive |
| **Depth** | None — place it, defend it | Power draw, shelf capacity, upgrade paths |
| **Risk** | Loud, easy to find, easy to raid | Quieter, higher value, worth defending properly |
| **Feel** | *This is classic DarkRP* | *This is why you keep playing* |

A player who owns both should earn meaningfully more than one who owns either — but nowhere near double. Tune `PASSIVE_BUDGET_TOTAL` in config as a single number and derive both from it, so the whole economy is one dial.

**Build the `meridian_economy` diagnostic command in Phase 2, not Phase 9.** It prints total money in circulation, 24h faucet vs sink totals, and top 10 balances. You cannot balance what you can't see, and printer economies drift fast.

### 4.3 Contraband Parts — one material, no crafting

v1 had a four-tier crafting chain. Cut. Replaced by **a single material.**

**Contraband Parts** come from The Drop and nowhere else. They buy:

- **Tier 3 weapon shipments** — the good guns, gated behind Drop access rather than raw cash
- **Printer and miner upgrades** — the top upgrade tiers cost Parts, not money
- **Drug lab precursors** — high-tier `MethLab 2` / `Cocaine Factory` output
- **Vault-breaching equipment** — the `pVault` heist requires Parts to attempt

One material. No stations, no recipes, no chain. Money buys the ordinary; Parts buy the good stuff. A new player understands this in ten seconds, which is exactly the bar classic DarkRP sets.

### 4.4 Money sinks

Passive income means inflation unless money leaves. Implement all of these:

| Sink | Mechanic |
|---|---|
| **Drop auctions** | Payment destroyed, not transferred. Primary sink. |
| **Weapon shipments** | Standard DarkRP, priced to matter |
| **Base infrastructure** | Props, keypads, fading doors, `bKeypads` cards |
| **Printer/miner upkeep** | Miners draw power; power costs money |
| **Taxes** | Via the `Mayor` addon — feeds the city vault |
| **Fines and bail** | Police-issued, into the vault |
| **Heat laundering** | Paying a Lawyer to reduce Heat |
| **Cryptos** | Voluntary. Nobody hoards $4M when holding is a decision. |
| **Casino** | `pCasino` — a sink for people who want to lose money |

### 4.5 The Drop — the original mechanic (Phase 4)

Every `DROP_INTERVAL` minutes (default 25), a shipment comes in **by sea at The Docks** and is trucked along Main Street to the bank. It is the only source of Contraband Parts.

**Three routes:**

1. **Legal — Auction.** Publicly auctioned at the PD. Highest bidder pays; contents delivered. Money destroyed. *Primary sink.*
2. **Grey — Misfiling.** A **Port Inspector** can quietly reassign the shipment for a private fee. Cheaper than auction. Heat on both parties. Detectable on audit.
3. **Loud — Hijack.** Intercept the truck in transit. Highest yield, massive Heat, auto-alerts police — **and the sewers and underground are right there for the escape.** This is what the map was built for.

**Why this works on this map:** ocean → docks → one main street → bank, with an underground network running beneath the whole route. Every element of the chase already exists in the geometry.

**Why it works as design:** it creates scheduled contested content that pulls the whole server to one place every 25 minutes, and it makes **Port Inspector** — a two-slot, whitelisted, otherwise-boring job — the most politically valuable seat on the server. Players will fight over it. That's the point.

Use `GlorifiedMap` for route tracking if it still runs, but **write the route logic to degrade gracefully without it** — that addon is delisted.

---

## 5. JOB ROSTER — ~115 jobs

### Design rules

- **Every job needs an income mechanic beyond salary.** A job that's only a model and a title is what makes 200-job servers feel hollow. Cut it or merge it.
- **Salary is a floor, not a wage.** Covers rent, never funds a gun.
- Gate by level, licence or whitelist.
- Tight max slots on high-impact jobs. Scarcity creates politics.

| Order | Category | Count |
|---|---|---|
| 10 | Citizens | 8 |
| 20 | City Government | 6 |
| 30 | Police Department | 18 |
| 40 | Business | 20 |
| 50 | Services | 16 |
| 60 | Criminals | 22 |
| 70 | Organised Crime | 15 |
| 80 | Donator | 8 |
| 90 | Staff & Event | 6 |

### 5.1 Citizens (8)
Citizen · **Hobo** · Bum · Scavenger · Miner · Dock Worker · Street Performer · Tourist

Hobo is non-negotiable in classic DarkRP. Give it the classic kit — bugbait, prop-based shelter building, panhandling — and lean into it.

### 5.2 City Government (6)
**Mayor** · Deputy Mayor · City Secretary · Judge · **Port Inspector** · Senior Port Inspector

Powered by the `Mayor` addon: taxes, laws, vault, licensing, lockdown. Retheme lightly, don't rebuild.
Port Inspector: max 2, whitelisted, level-gated. The Drop misfiling power lives here.

### 5.3 Police Department (18)
Police Chief · Deputy Chief · Captain · Sergeant · **Police Officer** · Cadet · Detective · Internal Affairs · SWAT Leader · SWAT Officer · SWAT Sniper · SWAT Breacher · K9 Unit · Traffic Officer · Bank Guard · Warden · Prison Guard · Bailiff

Cadets can't arrest solo and must stay near a ranked officer. Stops fresh accounts ruining the police experience — the classic-server failure mode.
`VCMod ELS` on police and EMS vehicles only.

### 5.4 Business (20)
**Gun Dealer** · Black Market Dealer · Ammo Dealer · Armour Dealer · Shop Owner · Grocer · **Bartender** · Restaurant Owner · Mechanic · Car Dealer · Fuel Vendor · Banker · Stockbroker · Crypto Trader · Pawn Shop Owner · Realtor · Tailor · Electronics Dealer · Casino Owner · Nightclub Owner

Gun Dealer sitting at spawn with shipments *is* DarkRP. Give it prime real estate.
Crypto Trader / Casino Owner / Nightclub Owner map to `Cryptos`, `pCasino` and the map's venues.

### 5.5 Services (16)
**Medic** · Paramedic · Surgeon · Pharmacist · **Lawyer** · Public Defender · News Reporter · Cameraman · Radio Host · Bus Driver · Taxi Driver · Delivery Driver · Trucker · Fisherman · Janitor · Firefighter

Lawyer reduces client Heat for a fee — a sink with a social loop attached.
Medic/Surgeon/Pharmacist become genuinely important during outbreaks (§6.3).

### 5.6 Criminals (22)
**Thief** · Master Thief · Burglar · Safecracker · Pickpocket · Hacker · **Gangster** · Drug Dealer · Weed Farmer · Meth Cook · Coke Producer · Smuggler · Fence · Counterfeiter · Chop Shop Owner · Car Jacker · **Hitman** · Enforcer · Getaway Driver · Bookie · Loan Shark · Arms Trafficker

Hitman runs on `Executioner`. Fence buy rates scale *inversely* with seller Heat — hot goods sell cheap, so cooling down has a price tag.
Hacker disables `CCTV System` cameras for a window — a support role that makes heists coordinated instead of solo.

### 5.7 Organised Crime (15 — 3 families × 5 ranks)

Ranks: **Boss** (max 1) · Underboss (max 2) · Lieutenant (max 4) · Soldier (max 8) · Associate (open)

| Family | Territory | Speciality |
|---|---|---|
| **The Dockside Crew** | The Docks | Smuggling, Drop hijacking |
| **Slumside** | The Slums | Narcotics, protection |
| **The Meridian Group** | Main Street | Counterfeiting, laundering, fraud |

Territory generates passive income scaled by hold duration, contestable by the other two. Boss slot whitelisted; internal promotion is done in-game by the Boss, not by staff.
⚠️ **Requires the faction system gap to be resolved.**

### 5.8 Donator (8)
`TODO(frank)`: **Lateral, never vertical.** Alternate models, alternate playstyles, cosmetics, extra job slots, priority queue. Never higher salary, better guns or damage advantages. Pay-to-win kills DarkRP servers faster than anything else, and it reflects on refx.gg as a host. `Prometheus` is your storefront.

### 5.9 Staff & Event (6)
Event Coordinator · Observer · City Inspector · Anomaly · Contractor · Reporter. Admin-gated, `salary = 0`, hidden from F4 via `canSee`.

### Job definition pattern

One file per category under `darkrpmodification/lua/darkrp_customthings/jobs/`.

```lua
-- jobs/government.lua — Phase 3
TEAM_INSPECTOR = DarkRP.createJob("Port Inspector", {
    color       = Color(0, 114, 255, 255),
    model       = {"models/player/police.mdl"},
    description = [[You decide what legally enters Meridian.
Inspect shipments, file paperwork, collect duties.
What you choose not to see is your own business.]],
    weapons     = {"weapon_meridian_manifest"},
    command     = "inspector",
    max         = 2,
    salary      = 90,
    admin       = 0,
    vote        = false,
    hasLicense  = true,
    candemote   = true,
    category    = "City Government",

    customCheck = function(ply)
        return MERIDIAN.HasWhitelist(ply, "inspector")
           and MERIDIAN.GetLevel(ply) >= 25
    end,
    CustomCheckFailMsg = "Requires Port Inspector whitelist and level 25.",

    PlayerSpawn = function(ply)
        ply:SetArmor(25)
        MERIDIAN.ApplyLoadout(ply, "inspector")
    end,
})
```

`TODO(frank)`: Playermodel pack. Brief uses HL2/CS:S defaults as placeholders. One coherent pack — mixed-source models are the fastest way to look cheap.

---

## 6. LAW, HEAT AND CRIME

### 6.1 Base building and raiding — get this right first

This *is* the game. Everything else is decoration. Publish these as server rules and enforce them in code where possible:

- **Building sign required** while building; can't be raided while it's up, can't own printers while it's up
- **KOS lines** must be visible and reasonable
- **Windows are breakable on this map.** Publish this explicitly. A base defended only by glass is not a base, and players need to know that before their first raid rather than during it.
- **No crouch/head-glitch bases**, no invisible props, no prop-block on public routes
- **Raid cooldown** — 10 min between raids on the same base by the same player
- **`bKeypads`** for keypads and keycards; fading doors on the standard tool
- **`SH Safe Zones`** on spawn, PD lobby, the hospital, and the main shop strip

### 6.2 Heat (replaces binary wanted)

Persistent 0–100, decaying while not committing crimes.

**Sources:** committing a crime (scaled by severity) · being witnessed · carrying contraband · Drop hijacking (large spike) · being named by an informant · press coverage

| Heat | Effect |
|---|---|
| 0–29 | Clean |
| 30–59 | Person of interest. Fence rates drop. Visible to Detectives. |
| 60–84 | Flagged on all police HUDs. Stop-and-search is lawful. |
| 85–100 | Auto-warrant. SWAT deployable. Arrest on sight. |

**Cooling:** natural decay · Lawyer fees (sink) · bribing an officer (transfers risk to *them*) · serving a jail sentence clears it fully — so getting caught becomes a valid strategy rather than pure loss.

### 6.3 Outbreaks (`Zero's GenLab`)

A port city is a disease vector — historically the entire reason ports have customs inspectors. Make it mechanical. **The `_modern` map's hospital is the purpose-built venue for this** — treat it as the outbreak response hub and the Medic/Surgeon/Pharmacist home base.

- `CONTAMINATION_CHANCE` (default 8%) of Drops carry a pathogen. The auction route includes inspection; **the hijack route does not.** A real cost to weigh.
- **Quarantine** joins the Mayor's policy list — seals a zone, restricts movement, lets police detain on health grounds
- **Medic, Surgeon and Pharmacist stop being filler.** An outbreak is a server-wide event they are the answer to.
- **Weaponised release** is a criminal option — enormous Heat, and the most hated thing a player can do. **Gate behind family rank** so it can't be griefed by a fresh account.

### 6.4 Jail

Arrest → PD → cell. Sentence scales with Heat and charges. In-cell activities (work detail for small money, or an escape attempt with real risk) so jail isn't dead air. The map's PD escape route exists — use it. Escaping resets Heat to 100 and spawns a manhunt.

### Acceptance criteria (§6)

- [ ] Heat persists across disconnect and restart
- [ ] Every Heat source and sink logged: actor, target, delta, reason
- [ ] Clean → warrant → arrested → served → clean is fully playable in under 10 minutes
- [ ] Police HUD reflects Heat tier with no client-side desync
- [ ] Building sign state correctly blocks both raiding and printer ownership

---

## 7. PROGRESSION

**Levels 1–100.** XP from processing, contracts, Drop participation (any route), arrests, sentences served, and time played (small, capped).

**Licences:** Firearms · Business · Medical · Hauling · Vehicle

**Skill trees** — three: **Industry** (yields, upkeep), **Enforcement** (warrants, detection), **Underworld** (Heat gain, fence rates, lockpicking)

**Contracts** — 3 daily + 1 weekly per player, scoped to job family. **This is your day-2 retention mechanic. Build it.**

**Seasons** — `Xenin Battle Pass` + `VoidCases`, cosmetic only. `ZRewards 2` for Discord and daily-login rewards (⚠️ delisted — plan a replacement).

⚠️ **Blocked on the levelling gap.**

---

## 8. INTERFACE

Chosen addons: **`Onyx F4`** · **`VG Scoreboard`** · **`aHUD`** · **`Atlas Chat`** · **`Crystal Load`** · `3D Escape Menu`.

⚠️ **One of each.** Frank owns four F4 menus, four HUDs, three scoreboards and three loading screens. Installing two of any category is the fastest way to break a GMod server — they fight over the same hooks. The matrix lists exactly what to leave out of the collection.

Custom VGUI (Drop auction panel, Heat indicator, contract board) uses the **ReFx Glassy Design** language — **invoke Frank's `ui-makeover` skill** for the palette, panel treatments, glow rules and spacing. Translate CSS to VGUI: gradients → layered `draw.RoundedBox` alpha passes; blur → cached `Material("pp/blurscreen")` on open panels only, never the persistent HUD; borders → 1px `surface.DrawOutlinedRect`.

**HUD performance:** no `Material()` or `surface.CreateFont` inside paint functions — cache at load. Target under 0.4ms.

---

## 9. OPERATIONS

- **Database:** MySQL via mysqloo. Versioned schema in `meridian/sql/` with migrations. No flat-file persistence for anything that matters.
- **Logging:** `bLogs`. Every transaction, Heat change, policy change, arrest and Drop outcome.
- **Discord:** webhooks for Drop events, high-value transactions, staff actions, errors. Separate channels.
- **Backups:** DB dump every 6h, 7-day retention.
- **Anti-abuse:** server-side validation on every economy net message. Assume every client is hostile. Rate-limit all net receivers. Never trust a client-sent price, quantity or target. Nothing owned fills the anti-cheat slot — this is your coverage.
- **Restart:** daily, with 15/5/1-minute warnings and safe state flush.

---

## 10. PHASES

### Phase 0 — Environment
srcds, DarkRP, DarkRPModification, **ULib then ULX** (in that order), MySQL, `Anti-Crash`, workshop collection, FastDL, `rp_downtown_tits_v2_modern`. Define the ULX group ladder (§3). Initialise `darkrpmodification/` and `meridian/` as a git repo. Create the `meridian/` skeleton.
**Done when:** server boots, client connects, zero Lua errors, DB connects, map loads with no missing content, ULX group ladder is defined, every purchased addon resolves ULX groups via CAMI, and **a clean client joins in acceptable time over FastDL** (430 MB map — measure it, don't assume).

### Phase 1 — Classic foundation
Zones, spawns, door zoning, FPP tuning, `SH Safe Zones`, `bKeypads`, base-building rules, `MERIDIAN.Log` wired. Zone and door-price the new `_modern` venues — hospital, casino, nightclub, horse racing shop, industrial rooftops.
**Done when:** a player can spawn, buy a door, build a keypad base, and be raided. **This is the game — it must feel good before anything else is built.**

### Phase 2 — Classic economy
Printers, `Bitminers 2`, mining, drugs, gun dealer shipments, `pVault`, money sinks, `meridian_economy` diagnostic.
**Done when:** three test players can earn, build, arm and raid without any custom system existing. Diagnostic reports accurate faucet/sink numbers.

### Phase 3 — Job roster
All ~115 jobs, categories, whitelists, loadouts, spawn logic.
**Done when:** every job selectable with correct gating, no missing models, no console spam on job change, F4 renders under 8ms.

> **⛳ Ship gate.** At the end of Phase 3 you have a complete, playable classic DarkRP server. Everything after this is upside. Consider a closed playtest here before continuing.

### Phase 4 — The Drop
Sea arrival, truck route, auction, misfiling, hijack, Contraband Parts, loot tables.
**Done when:** all three routes fully playable end to end; hijack alerts police; auction money is destroyed not transferred; Parts obtainable by no other means.

### Phase 5 — Heat, outbreaks, families
**Done when:** §6 acceptance criteria pass.

### Phase 6 — Progression
Levels, XP, licences, skills, contracts.
**Done when:** a fresh account reaches level 10 in ~2 hours of normal play, and a deliberate 30-minute exploit hunt finds nothing.

### Phase 7 — Interface
Full pass in ReFx Glassy Design via `ui-makeover`.
**Done when:** every custom panel visually consistent, HUD under 0.4ms, readable at 1080p and 1440p.

### Phase 8 — Operations
Logging completeness, Discord, backups, anti-abuse audit, restart scheduling.
**Done when:** an adversarial pass against net receivers finds no unvalidated inputs.

### Phase 9 — Balance and launch
Economy tuning, playtest, rules, staff docs, listing.
**Done when:** 10-player 2-hour playtest with no crash, no runaway inflation, written balance report.

---

## 11. TODO(frank)

### Blocking — purchases and decisions

~~1. **Admin mod**~~ ✅ **Decided: ULX + ULib.** Free, CAMI-compatible, no purchase needed. See §3.
2. **Factions + levelling** — nothing owned. VoidFactions (~$16) covers both, or budget an extra session.
~~3. **Map version**~~ ✅ **Decided: `rp_downtown_tits_v2_modern`.** See §2. Verify FastDL and first-join time in Phase 0 — it's a 430 MB download.
~~4. **`DConfig`**~~ ✅ **Decided: skip.** All config hardcoded in version-controlled Lua. See §0 guardrail 6.
5. **Weapon base** — nothing owned. **ArcCW recommended** (free, maintained, attachment system gives Contraband Parts something to buy).

### Blocking — tuning

6. **`PASSIVE_BUDGET_TOTAL`** — the single number driving printer + miner income. Recommend targeting ~90 minutes of active play to a first legal sidearm.
7. **Starting balance and salary tick.** Recommend $500 / 5 minutes.
8. **Playermodel pack** — one coherent pack, or HL2/CS:S defaults?

### Non-blocking

9. **Monetisation** — confirm lateral-only donator jobs
10. **Server specs** — player count and hardware, so the tick budget is realistic
11. **Printer addon age** — `NEW Money Printers by Tomas` is from 2017. If it's creaky on x86-64, a modern replacement is the most justified ~$10 in this build.
12. **Delisted exposure** — 15 owned products are delisted; two are on the install list (`ZRewards 2`, `GlorifiedMap`). Plan replacements.

---

## APPENDIX — Directory layout

```
garrysmod/
├─ addons/
│  ├─ darkrpmodification/
│  │  └─ lua/darkrp_customthings/
│  │     ├─ categories.lua
│  │     ├─ jobs/            # one file per category
│  │     ├─ entities.lua
│  │     ├─ shipments.lua
│  │     └─ ammo.lua
│  ├─ meridian/              # ALL custom logic
│  │  ├─ lua/
│  │  │  ├─ autorun/
│  │  │  │  ├─ sh_meridian_init.lua
│  │  │  │  └─ sh_net.lua
│  │  │  └─ meridian/
│  │  │     ├─ config/       # every tunable
│  │  │     ├─ lang/en.lua   # every string
│  │  │     ├─ core/         # log, db, util
│  │  │     ├─ economy/      # budget, sinks, parts
│  │  │     ├─ drop/         # Phase 4
│  │  │     ├─ heat/
│  │  │     ├─ outbreak/
│  │  │     ├─ progression/
│  │  │     ├─ family/
│  │  │     └─ ui/
│  │  └─ sql/
│  └─ <purchased addons>/    # NEVER EDIT
└─ gamemodes/darkrp/         # NEVER EDIT
```
