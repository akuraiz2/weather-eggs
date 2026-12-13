# Weather Eggs: next big update blueprint (Phase A)

Status: **approved 14 Dec 2026.** Decisions (section 15): no real players yet, so Studio builds and tests on the normal store; merge, Weather Tokens and area locks as recommended. Extra asks: notifications (toasts, banners, cards, `!` dots) get smaller on phone layouts, and every new action or reward gets a satisfying (calm) sound. Monetization hand-steps go in `MONETIZATION.md`.
Sources: `START-HERE.md`, `MASTER_PROMPT.md`, all 18 reference images (see `NOTES.md`), and an audit of `src/` (commit `e8168f3`, `npm test` all passed).

How to read this: section 0 is the short version. Sections 1 to 14 are the details. Section 15 lists the 4 questions I need answered before building.

---

## 0. The short version

**One update, six parts:**
1. **Pets get real shapes.** 12 weather families × 3 stages = 36 pets, each with its own box-built silhouette (6–14 parts). Today every pet is the same box with a different hat.
2. **Merge, the one pet upgrade.** 3 of the same pet → 1 pet of the next stage that earns 4× as much. It's the use for duplicates. You see the exact cost and result before you merge, and it always works (no chance).
3. **A new HUD and Settings** matching mockup 16, with real layouts for desktop, tablet, phone landscape and phone portrait, all built from one set of components.
4. **Gentle goals:** daily and weekly goals, a daily calendar that never resets, event goals, and **Weather Tokens**, one new earn-only currency spent in a small fixed-price token shop.
5. **Fair money:** no paid luck anywhere (the Storm Lord Pack loses its Lucky Charm, and the Lucky Charm leaves the coin shop because coins can be bought with Robux). The Robux store stays direct and guaranteed.
6. **Safe saves:** a `version` field, a migration that keeps every old pet, coin and egg, purchases that are only confirmed after they're saved, and rate limits on every remote.

**Not in this update:** paid eggs, paid spins, luck passes, a season pass, trading, enchanting, island decorating, new map areas.

---

## 1. Audit: what exists today

### 1.1 Code map (Rojo: `src/shared` → ReplicatedStorage.Shared, `src/server` → ServerScriptService.Server, `src/client` → StarterPlayerScripts.Client)

| Area | Files | Status |
|---|---|---|
| Rules (pure, tested) | `Config, Eggs, Hatch, Pets, Collection, Rarity, Income, Rebirth, Store, Rewards, Comeback, Events, Steal, Layout, SaveShape, Models, Icons` | Working. 14 test files, all pass. |
| Server loop | `GameServer` (join, island claim, nest prompt, 1 s tick: income, hatching, save copy), `PlayerData` (state push, remotes, toasts, fx) | Working |
| Field and zones | `Field`, `EggSpawner`, `WeatherEvents` | Working: Storm Field, Gale Isles (4), Storm's Edge (rocks with gusts) |
| Stealing | `Stealing`, `BackStack` | Working |
| Map | `MapBuilder`, `MapDecor`, `IslandVisuals` (nest, pets, clouds, island tier looks) | Working |
| Saves | `SaveData` (ProfileStore, store `WeatherEggs_v1`, key = UserId, `AddUserId` set) | Working; no version field |
| Robux | `StoreServer` (ProcessReceipt, passes), `Store.client` | Working; all ids are `0` (Studio test only) |
| Rewards | `RewardsServer` (daily claim, spin), `Rewards.client` | Working |
| Client feel | `HUD` (1,342 lines), `Fx`, `FxPlayer`, `PetLife`, `PetFollow`, `RarityFx`, `EventFx`, `Ambience`, `Cinematic`, `ZoneWind`, `Movement`, `NestTray`, `Inventory`, `Sfx`, `SoundFx`, `Ui` | Working |

### 1.2 Working vs mockup-only

| Feature | Real today? | Notes |
|---|---|---|
| Catch eggs, bag, heavy rare eggs | ✅ | ProximityPrompt (E), 10 studs |
| Nest hatching, clouds, Warm Nest | ✅ | |
| Pets: inventory 60, equip 3 (+2 pass), island spots 8→16, sell (hold R) | ✅ | |
| Pet Index (24 entries = 12 pets + 12 shiny) with coin bonus | ✅ | Simple grid, no filters/detail |
| Shiny pets (2%, Lucky Charm +1%/level) | ✅ | |
| Weather events: Thunderstorm, Heatwave, Rainbow Drop | ✅ | Random order, random 3–5 min gap per server |
| Rebirth (+0.5× coins each) | ✅ | Confirm twice; no reset preview |
| Daily 7-day calendar, free spin every 8 h | ✅ | **Missing a day resets the streak** (brief says no) |
| Offline earnings (50%, max 4 h) | ✅ | |
| Robux store: 2 boosts, 3 coin packs, 2 bundles, 4 passes | ✅ code / ❌ live | ids are 0 |
| Music + SFX | ✅ | Two pills on the HUD (target: one speaker + Settings) |
| Settings popup, UI scale, graphics, camera shake, hide pets | ❌ | Mockup 16 only |
| Pet stages / evolution, 36-pet roster | ❌ | Mockups 12, 13 only |
| Weather tokens, quests, event goals | ❌ | Mockups 10, 17 only |
| Island unlocks with requirements | ❌ | Island "1" on the HUD is just your plot number |
| Notification `!` dots, logo, event progress bar | ❌ | Mockups 14–16 |
| Phone portrait layout | ❌ | Today: one scale + "compact" when height < 560 |
| Season pass, enchant, leaderboards, trading, paid eggs | ❌ | Mockups 17–18 only. Most are **Don't build** |

### 1.3 Current numbers (from `Config.lua`)

**Eggs.** Rarity has **7 tiers** (Common, Uncommon, Rare, Epic, Legendary, Mythical, "???"). I keep all 7: the brief lists 5, but the game already uses 7 and saves depend on them.

| Egg | Tier | Value (coins) | Hatch (s) | Pet coins/s | Storm Field | Gale Isles | Storm's Edge |
|---|---|---|---|---|---|---|---|
| Rain | Common | 10 | 30 | 1 | 31.9% | 9.7% | – |
| Snow | Common | 10 | 35 | 1 | 23.9% | 7.3% | – |
| Fog | Common | 14 | 45 | 2 | 19.9% | 6.1% | – |
| Sun | Uncommon | 25 | 70 | 3 | 12.8% | 19.4% | – |
| Wind | Uncommon | 35 | 90 | 5 | 8.9% | 13.6% | – |
| Thunder | Rare | 60 | 150 | 8 | 1.6% | 22.6% | – |
| Hail | Rare | 90 | 180 | 12 | 0.96% | 13.6% | – |
| Tornado | Epic | 160 | 240 | 20 | 0.07% | 7.3% | 57.5% |
| Aurora | Legendary | 400 | 360 | 40 | – | 0.58% | 34.5% |
| Eclipse | Mythical | 1,500 | 600 | 90 | – | 0.01% | 7.7% |
| Cosmic | ??? | 10,000 | 900 | 400 | – | – | 0.34% |
| Rainbow | Mythical (event) | 250 | 150 | 25 | Rainbow Drop only (max 5 per drop) | | |

**Sinks:** Bag 120×1.75ⁿ (10 levels, 42,938 total), Nest 300×1.95ⁿ (6 levels, 17,044), Speed (19,641), Stamina (10,485), Warm Nest (15,840), all 9 clouds (19,350), Island tier 20k / 80k / 320k / 1.28M, Lucky Charm 5k → 195k, Rebirth 25k × 3.5ⁿ (25k, 87.5k, 306k, 1.07M, 3.75M, 13.1M).

**Multiplier today** = Index (1 + 5% per entry + 25% normal set + 50% shiny set, max ×2.95) × Rebirth (1 + 0.5 per rebirth) × equipped pets' coin bonus × boosts (2× coins, VIP ×1.5).

### 1.4 Saved fields today (`SaveShape.TEMPLATE`)
`coins, bagLevel, speedLevel, staminaLevel, warmLevel, islandTier, luckLevel, bought, nestLevel, pets, equipped, passes, boosts, receipts, clouds, nest, lastSeen, streak, lastGiftDay, spins, nextSpin, index, rebirths`.
Pet ids are egg names, with `"Shiny "` in front for shinies (`"Thunder"`, `"Shiny Thunder"`).

### 1.5 Remotes today (all in `ReplicatedStorage.Remotes`)

| Name | Type | From → to | Args | Checks today |
|---|---|---|---|---|
| State, Toast, Reward, Fx | RemoteEvent | server → client | tables | n/a |
| Buy | RemoteEvent | client → server | item id (string) | type + `Hatch.canBuy`; **no rate limit** |
| Pets | RemoteEvent | client → server | action, id | type + ownership; **no rate limit** |
| StoreBuy | RemoteEvent | client → server | key | type + `Store.canBuy`; **no rate limit** |
| ClaimDaily, Spin | RemoteFunction | client → server | none | busy lock per player |

### 1.6 Problems found (to fix in this update)

| # | Problem | Why it matters | Fix |
|---|---|---|---|
| P1 | `ProcessReceipt` says "granted" before the save is written | A server crash right after could lose a paid purchase | Save, wait for ProfileStore `OnAfterSave` with the receipt id inside, then return `PurchaseGranted` |
| P2 | Game passes are granted from `PromptGamePassPurchaseFinished` alone | The brief asks for a server ownership check | Re-check `UserOwnsGamePassAsync` before granting |
| P3 | Storm Lord Pack gives `luck = 1` | Paid luck modifier = paid random rules | Remove the luck from it |
| P4 | Lucky Charm is bought with coins, and coins are sold for Robux | Counts as an indirect paid luck boost | Lucky Charm leaves the coin shop; earned with Weather Tokens and Index milestones only |
| P5 | No rate limits on client → server remotes | Spam could lag the server | One `Guard` module: per-player limits + type/range checks |
| P6 | Daily streak resets when you miss a day | Brief: no punishing streaks | Calendar moves on whenever you claim; never resets |
| P7 | State is pushed every second with everything (shop list, inventory, index) | Wasted network, worse on phones | Split into a fast part (coins, timers) and a slow part (sent only when it changes) |
| P8 | Studio playtests write to the real `WeatherEggs_v1` store | Brief: don't test against live player data | See question Q1 |
| P9 | Every pet is the same body with a different hat | Brief: no colour-swap pets | New catalogue + body plans (section 3) |
| P10 | Rainbow Drop glow washes out the screen (image 06) | Hides the player | Lower bloom and neon during events; respect the Effects setting |

---

## 2. Scope: what goes in

| | Feature | Why |
|---|---|---|
| **Must** | Save v2: `version`, migration, tests | Old pets, eggs, coins must survive |
| **Must** | Purchase + remote safety (P1, P2, P5) | Brief acceptance criteria |
| **Must** | Remove paid luck (P3, P4) | Roblox paid-random rules |
| **Must** | Pet catalogue: 36 pets, body-plan templates, new models | The heart of the update |
| **Must** | Merge 3 → next stage (with preview, always succeeds) | One clear use for duplicates + a medium/long goal |
| **Must** | New Pet Index (families, search, rarity filter, detail, silhouettes, milestones) | Collection is the long-term goal |
| **Must** | New HUD (mockup 16) with 4 layout modes | Main UI target |
| **Must** | Settings popup + one speaker icon, saved per player | Mockup 16 |
| **Must** | Calendar never resets (P6) | Brief |
| **Must** | Calm reward sounds, music check (START-HERE overrides) | Reaksa's request |
| **Must** | Rebirth preview: what resets, what stays, what you gain | Brief |
| **Must** | Onboarding: catch → nest → hatch → equip → merge → index | New players learn in 5 minutes |
| **Should** | Weather Tokens + token shop (Lucky Charm moves here) | Gives events and goals a reward |
| **Should** | Daily goals (3) and weekly goals (5) inside the DAILY panel | Short/medium goals |
| **Should** | Fixed event schedule (same on every server) + Snowfall + Aurora Night + event goals | Honest countdowns, more variety |
| **Should** | Area unlocks for new players (Gale Isles, Storm's Edge) + "Island Lv" pill | Clear progression |
| **Should** | `!` dots only when something is claimable or new | Mockups 14–16 |
| **Should** | Best-pet showcase pedestal on your island | Cheap "show off" goal |
| **Should** | "+3 Nest Slots" game pass | Brief candidate, fair convenience |
| **Should** | Split state push (P7) | Phone performance |
| **Should** | Economy simulator (`tools/sim`) run by `npm` | Balance with numbers, not guesses |
| **Optional** | Built-in Friends/Global leaderboard (Index count) via OrderedDataStore | Roblox shows it for free; needs Creator Hub setup |
| **Optional** | Weather trails (cosmetic) in the token shop + a trail pass | Cosmetic only |
| **Optional** | Egg Magnet pass (+6 catch distance) | Mild convenience |
| **Optional** | AnalyticsService funnel for onboarding | Measure where new players quit |
| **Don't build** | Robux eggs, paid spins, mystery boxes, luck passes or boosts ("x2 Luck", "Premium Egg Pack") | Paid randomness |
| **Don't build** | Season / event pass | Paid + time pressure, big scope |
| **Don't build** | Enchanting, pet levels, fusing different pets | Merge already covers upgrades; one system only |
| **Don't build** | Trading, guilds, combat | Exploits and scope |
| **Don't build** | Island decoration editor | Big scope; island tiers already change the look |
| **Don't build** | New map areas | 3 areas are plenty for this release |
| **Don't build** | A 4th "grand/Mythical form" stage | Stage 3 *is* the grand form; a 4th adds 12 models for little gain |
| **Don't build** | Fake timers, "limited stock", resetting offers | Brief |

---

## 3. Pet Master Catalogue

### 3.1 Rules
- **Family** = the egg it hatches from (12 families, the same as today's 12 eggs). The family sets the **rarity tier** and colours.
- **Stage** = 1 Baby (hatched), 2 Grown (merge 3 Babies), 3 Grand (merge 3 Growns). Shown as ★ / ★★ / ★★★.
- **Shiny** = any stage can be shiny (2% at hatch, gold halo, earns 3×). Merging needs 3 of the exact same pet (3 shiny → shiny).
- **Pet ids** (saved): stage 1 keeps today's id (`"Rain"`, `"Shiny Rain"`), so **old saves need no pet rename**. Stage 2/3 add `#2`/`#3`: `"Rain#2"`, `"Shiny Rain#3"`. Display names come from the catalogue.
- **Size:** stage 2 = 1.25×, stage 3 = 1.6× (on top of today's rarity size).
- **Earnings:** stage 2 = 4× the baby's coins/s, stage 3 = 16×. Equip bonus ×1 / ×1.5 / ×2.
- Every pet must read clearly as a black silhouette (the Index shows undiscovered pets that way).

### 3.2 Body plans (reusable templates in `Models`)

| Plan | Shape (boxes) | Parts |
|---|---|---|
| CUBE | one cube body, cube eyes, a topper on the head | 6–8 |
| BLOB | wide low slab body, no legs, things stuck on top | 6–9 |
| FLOAT | floating body, no legs, hanging ribbons or bits below | 7–11 |
| QUAD | box body, box head, 4 legs, tail, ears/horns | 10–13 |
| BIRD | body, 2 big flat wings, small feet, tail fan | 9–13 |
| SERPENT | 4–5 body segments in a wave + head | 8–12 |
| BIG | wide biped: torso, head, 2 thick arms, 2 legs | 10–14 |
| LONG | long flat body with fins and a tail (whale, ray) | 8–12 |

Each catalogue row picks a plan, then adds its family feature (drops, rays, bolts, ice, funnel, ribbons, crescent, stripes, stars).

### 3.3 The roster (36 pets)
Colours are the family's `Config.Eggs` colour / accent. ✎ = name changed from the mockups to avoid a duplicate silhouette or name.

| id (stage 1 / 2 / 3) | Family · tier | Stage 1 (Baby) | Stage 2 (Grown) | Stage 3 (Grand) | Feature and aura |
|---|---|---|---|---|---|
| `Rain` | Rain · Common · `#87D8FF/#2B82F6` | **Raindrop Sprite** (CUBE, block droplet on head) | **Rain Grove** (QUAD, cloud back, rain-streak legs) | **Storm Whale** (LONG, cloud halo ring, drips) | Block droplets; slow drip particles |
| `Snow` | Snow · Common · `#FFFFFF/#BFE6FF` | **Snow Puff** (BLOB, ice crown) | **Frost Cub** (QUAD, round ears, snowflake chest) | **Glacier Fox** (QUAD, big tail, crystal back spikes) | Icy crown/crystals; drifting flakes |
| `Fog` | Fog · Common · `#CED2E0/#848CA8` | **Mist Mote** ✎ (FLOAT, cloud ring) | **Haze Hare** ✎ (QUAD, tall ears, cloud tail) | **Fogbank Tortoise** ✎ (QUAD low, cloud on shell) | Cloud puffs; soft fog wisps |
| `Sun` | Sun · Uncommon · `#FFD75A/#FF8A00` | **Sunling** (CUBE, square ray halo) | **Solar Ram** ✎ (QUAD, curled ray horns) | **Radiant Lion** (QUAD, mane of ray blocks) | Rectangular rays; warm light |
| `Wind` | Wind · Uncommon · `#A0F0C8/#24A880` | **Breeze Bud** (CUBE, leaf wing) | **Wind Glider** (BIRD, wide angled wings) | **Sky Serpent** (SERPENT, ribbon fins) | Angled trail when moving |
| `Thunder` | Thunder · Rare · `#8E5CFF/#FFE14D` | **Thunder Bit** (CUBE, bolt horns) | **Volt Hound** (QUAD, spiky back, bolt tail) | **Thunder Titan** (BIG, bolt horns, cracked chest) | Lightning blocks; rare spark flicker |
| `Hail` | Hail · Rare · `#C4ECFF/#468CDC` | **Hail Slime** (BLOB, ice cubes stuck on) | **Hail Golem** (BIG, squat, ice armour plates) | **Cryshorn** (QUAD rhino, crystal horn) | Chunky ice armour; tiny ice bits |
| `Tornado` | Tornado · Epic · `#96A5AF/#B25CFF` | **Mini Cyclone** (FLOAT, stacked spinning slabs) | **Cyclone Drake** (QUAD + small wings) | **Vortex Raptor** (BIG leaning raptor, funnel tail) | Rotating funnel; swirl ring |
| `Aurora` | Aurora · Legendary · `#46E1BE/#BE6EFF` | **Aurora Wisp** (FLOAT, light ribbons) | **Aurora Stag** (QUAD, block antlers) | **Northern Spirit** (FLOAT tall, vertical light veil) | Vertical colour ribbons; slow shimmer |
| `Eclipse` | Eclipse · Mythical · `#281E32/#FFC428` | **Shadow Orb** (FLOAT, crescent halo) | **Eclipse Whelp** (QUAD cat, bat wings) | **Eclipse Sovereign** (BIRD, huge wings, crescent crown) | Dark core + gold crescent |
| `Cosmic` | Cosmic · ??? · `#190F37/#78DCFF` | **Star Speck** ✎ (FLOAT tiny, orbit ring) | **Orbit Ray** ✎ (LONG manta) | **Cosmic Kraken** ✎ (FLOAT, block tentacles, planet ring) | Star dots; slow orbiting cube |
| `Rainbow` | Rainbow · Mythical (event) · `#FF78C8/#FFFFFF` | **Rainbow Cube** (CUBE, stripes) | **Prism Pup** (QUAD, prism wings) | **Rainbow Phoenix** (BIRD, striped tail fan) | Prismatic stripes; colour trail |

Silhouette check: the 12 Grand forms are a whale, fox, tortoise, lion, serpent, giant, rhino, raptor, veil spirit, winged lord, kraken and phoenix. All different.

**Index text** (one line each, written while building; e.g. Storm Whale: "Born from endless rain. It drifts through the sky with a storm on its back.").
**Egg source / unlock** for every pet: stage 1 = hatch that egg (the detail shows where it drops and the real %); stage 2/3 = "Merge 3 × <previous stage>".

### 3.4 Rarity look (stays 7 tiers)

| Tier | Ring under pet | Extra | Size |
|---|---|---|---|
| Common | none | – | 1.0 |
| Uncommon | thin green | – | 1.08 |
| Rare | soft blue | – | 1.18 |
| Epic | purple | 2–3 sparkles | 1.3 |
| Legendary | gold | slow sparkles | 1.45 |
| Mythical | pink | small light | 1.6 |
| ??? | dark star | star dots | 1.8 |

Grand (★★★) pets add one gentle family effect (drips, flakes, sparks). "Low effects" turns rings and sparkles off for other players' pets.

---

## 4. Eggs, events, areas, goals, tokens

### 4.1 Events (fixed schedule)
One event slot every **4 minutes**, worked out from UTC time, so **every server shows the same real countdown** and it can never jump back. Studio keeps a fast test cycle. A 6-slot cycle (24 min):

| Slot | Event | Length | What changes | Event goal (tokens) | Banner |
|---|---|---|---|---|---|
| 1 | Thunderstorm | 60 s | Thunder eggs ×8, lightning | Catch 3 Thunder eggs (+20) | purple |
| 2 | Snowfall *(new)* | 60 s | Snow ×6, Hail ×4, field eggs last longer | Catch 3 Snow or Hail eggs (+20) | sky blue |
| 3 | Heatwave (Sunshine) | 60 s | Nests hatch 2×, Sun ×5, snow melts | Drop 2 eggs in your nest (+20) | gold |
| 4 | Rainbow Drop | 45 s | Up to 5 Rainbow eggs | Catch 1 Rainbow egg (+25) | rainbow |
| 5 | Thunderstorm | 60 s | as slot 1 | as slot 1 | purple |
| 6 | Aurora Night *(new)* | 60 s | Night sky + aurora ribbons, Aurora ×8 on Gale Isles | Catch 1 Epic+ egg (+25) | teal/lavender |

Every egg caught during any event also gives **+1 token** (max 30 per event).

### 4.2 Areas and island level

| Area | Unlock (new players) | What drops |
|---|---|---|
| Storm Field | start | Common, Uncommon, a little Rare |
| Gale Isles | **5 Index entries** | Uncommon–Epic, rare Legendary |
| Storm's Edge | **12 Index entries** | Epic+ only |

- Old saves keep both areas open (set by migration).
- A locked bridge has a glowing gate and a sign ("Discover 5 pets to open"). The server refuses catches in a locked area; the gate is solid only for players who haven't unlocked it.
- The Index count is kept through rebirth, so areas never re-lock.
- HUD pill shows **"Island Lv 1–5"** (= island tier + 1, already in the game) instead of the plot number.

### 4.3 Goals (inside the DAILY panel: tabs Calendar | Daily Goals | Weekly Goals)

| Daily (3 a day, same for everyone, from a pool) | Reward |
|---|---|
| Catch 25 eggs | 10 tokens + 10 min of income |
| Hatch 3 eggs | 10 tokens |
| Catch 3 Rare+ eggs | 15 tokens |
| Catch 3 eggs during an event | 15 tokens |
| Catch an egg on Gale Isles | 15 tokens |
| Merge a pet | 20 tokens |
| **All 3 done** | +15 tokens |

| Weekly (5, all week) | Reward |
|---|---|
| Catch 300 eggs | 60 |
| Hatch 30 eggs | 60 |
| Take part in 8 events | 60 |
| Merge 5 pets | 80 |
| Finish all daily goals on 3 days | 80 |

Forgiving: nothing is lost if you miss a day. Finished goals you forgot to claim are claimed for you at the reset. No streaks.

**Daily calendar:** 7 gifts as today, but the next gift is always the next day in the list, even after a break. The pill says **"Day N"** (days claimed in total) with the flame; the "Miss a day and the streak resets" text goes.

### 4.4 Weather Tokens (the only new currency)
- **Earned only:** events, event goals, daily/weekly goals, Index milestones (+50 every 6 entries), each rebirth (+50).
- **Never sold for Robux, and no Robux item gives, multiplies or speeds up tokens.** This keeps the token shop free of paid-random rules.
- **Token shop** (a tab in SHOP), fixed prices:

| Item | Price (tokens) | Notes |
|---|---|---|
| Lucky Charm level 1 → 5 | 150, 250, 400, 600, 900 | +1% shiny each, kept through rebirth. Existing levels are kept |
| Current event's egg (e.g. a Rainbow egg in Rainbow Drop) | 60–200 by rarity | Goes straight into your nest |
| Weather trail (Rain, Thunder, Aurora, Rainbow) *(Optional)* | 300 each | Cosmetic |

---

## 5. Economy

### 5.1 Sources and sinks

| | Currency | Source / sink | Scaling | Cadence |
|---|---|---|---|---|
| Source | Coins | Sell eggs at the nest | egg value × multiplier | every trip (~1 min) |
| Source | Coins | Pet income (island + equipped) | pet rate × stage (1/4/16) × multiplier | every second |
| Source | Coins | First Index find | egg value × 5 (shiny × 20) | once per entry |
| Source | Coins | Offline | 50% of rate, max 4 h | per visit |
| Source | Coins | Daily gift, spin, goals | max(fixed, N minutes of income) | daily |
| Source | Coins | Sell a pet | egg value × 2 × 3^(stage−1) | when you choose |
| Source | Coins | Robux coin packs | max(min, N minutes of income) | paid |
| Sink | Coins | Gear: Bag, Speed, Stamina | Base × Growthⁿ (unchanged) | early game |
| Sink | Coins | Nest, Warm Nest, Clouds | unchanged | early–mid |
| Sink | Coins | **Merge fee (new)** | Grown: egg value × 10; Grand: egg value × 60 | mid–late |
| Sink | Coins | Island Lv 2–5 | 20k, 80k, 320k, 1.28M (kept on rebirth) | mid–late |
| Sink | Coins | Rebirth | 25k × 3.5ⁿ (resets coins) | mid–late |
| Source | Tokens | Events, goals, milestones, rebirth | fixed numbers above | ~60–100 a day when active |
| Sink | Tokens | Lucky Charm, event egg, trails | fixed prices | days–weeks |

Merge fee examples: Rain 100 / 600 · Thunder 600 / 3,600 · Aurora 4,000 / 24,000 · Eclipse 15,000 / 90,000 · Cosmic 100,000 / 600,000.

### 5.2 Index bonus with 72 entries (36 pets × normal/shiny)
Today's 24 entries keep **exactly** their bonus, so nobody's income drops:
- Stage 1 entries (today's 24): **+5% each** (unchanged). Normal Baby set +25%, Shiny Baby set +50% (unchanged).
- Stage 2 and 3 entries (48 new): **+3% each** (+144% max).
- New: "all 36 normal pets" set +50%.
- Max Index bonus goes from ×2.95 to ×4.89, reached only after many hours of merging. All numbers live in `Config.Collection`.

### 5.3 Time to goals (estimates; the Phase F simulator checks them)

| Stage of play | Typical income | Goals in reach | Target time |
|---|---|---|---|
| Early (first 30 min) | 5–40 coins/s | Bag/Nest/Speed lvl 1–3 (120–1,000), first cloud (150), 5 Index entries → Gale Isles, first Grown merge (100) | each goal 1–5 min |
| Mid (1–5 h) | 100–1,000/s | Island Lv 2–3 (20k–80k), Rebirth 1–2 (25k, 87.5k), 12 entries → Storm's Edge, Lucky Charm 1 (tokens, ~2 days) | each goal 10–40 min |
| Late (10 h+) | 5,000+/s (like image 03: 5,478/s ×10.26) | Rebirth 4+ (1M+), Grand Aurora/Eclipse, shiny sets, Index 72/72 | days–weeks |

**Inflation checks:** rebirth costs grow 3.5× while its bonus grows by +0.5 (each rebirth takes longer: good). Grand pets are 16× but need 9 eggs plus a fee and still use island spots (max 16 + 5 equipped). Paid multipliers (VIP ×1.5, 2× coins) don't touch tokens or the Index.

---

## 6. UI map

### 6.1 Theme (one table in `Ui.lua`, from image 15)
Navy `#2B3560` (outlines, dark tabs), cream `#FFF4E0` (panels), gold `#FFD34E`, mint `#45D5B5`, sky `#75C8F3`, pink `#F17BC2`, lavender `#9A80E8`, white, coral (close/errors). Outline 3 px navy. Corners: panels 24, tiles 20, pills full round. Fonts: FredokaOne (titles, numbers), GothamMedium (small text). Icons from the atlas (add: speaker, speaker-off, gear, token, lock, star).

### 6.2 Components (all states: default, hover, pressed, disabled, selected, loading, locked, new, claimable)

| Component | Used for |
|---|---|
| Pill (icon + number) | coins, rate, multiplier, island, day |
| Side tile (icon, label, key badge, `!` dot) | the 7 menu buttons |
| Button (primary mint / gold / plain / danger coral) | Claim, Buy, Merge, Close |
| Toggle (mint on, grey off, label says On/Off) | Settings |
| Slider | UI Scale |
| Segmented control | Effects Low / Medium / High, tabs |
| Progress bar (plain, rainbow) | events, goals, nest |
| Tag | PERMANENT, 60 MIN, ONE TIME, ENDS 1 FEB 2027 |
| Stars ★★★ | pet stage |
| Card rows | store item, goal, shop upgrade |
| Pet tile (render, name, stars, rarity colour, shiny gold edge, "???" silhouette) | Pets, Index |
| Modal (navy title tab with cloud ends, red round close, cream body, scroll) | every panel |
| Confirm dialog | rebirth, merge, sell, Robux |
| Toast, banner (themed per event) | messages, events |

**Modal manager:** one big panel open at a time; opening one closes the other; gamepad B, the X button or the same hotkey closes (Roblox keeps Esc for its own menu); layer order HUD < panel < confirm < toast. Open/close animations are short (0.15–0.25 s) and turn off with "Reduced motion".

### 6.3 Layout modes (one HUD, four arrangements, picked from the screen size)

| Mode | When | What changes |
|---|---|---|
| Desktop | width ≥ 1000 and height ≥ 600, wide | Full HUD as in mockup 16 |
| Tablet | height ≥ 600, screen ratio < 1.45 | Same layout, tiles 72 px, nest card slightly smaller |
| Phone landscape | height < 600 | Icon-only tiles in one column, compact coins, nest becomes a `NEST 1/9` chip (tap opens it), bag shows 8 slots + count |
| Phone portrait | height > width | Top: coins + rate, event pill. Bottom: a row of 7 icon tiles. Bag chip above it. Nest chip under the event |

UI Scale (80–120%) multiplies inside each mode, never below 44 px touch targets. Key badges show only when `UserInputService.PreferredInput` is keyboard/mouse (current best practice, instead of `KeyboardEnabled`).

**Desktop (mockup 16):**
```
┌──────────────────────────────────────────────────────────────────────┐
│ ☁ WEATHER EGGS ☁                                  ┌─────────────────┐│
│ (●) 5,478,920                                     │🌈 RAINBOW DROP   ││
│ ↑ +5,478/s   x10.26                               │⏱ 0:30 left ▓▓▓░ ││
│ [🔊] [⚙ Settings]                                 └─────────────────┘│
│                                              [📍 Island Lv 2][🔥 Day 35]
│ ┌Q───┐┌P───┐                                   ┌ NEST 1/9  Pets 16/16┐│
│ │SHOP││PETS│                                   │ [egg 2:23] [+] [+]  ││
│ └────┘└────┘                                   │ [+]  [+]  [+]       ││
│ ┌I───┐┌B───┐!          (player + world)        │ [+]  [+]  [+]       ││
│ │INDX││STOR│                                   └─────────────────────┘│
│ └────┘└────┘                                                         │
│ ┌────┐┌G───┐!                                                        │
│ │RBRT││DALY│                                                         │
│ └────┘└────┘                                                         │
│ ┌H───┐                                                               │
│ │SPIN│               ┌🎒 BAG 0/15 [ ][ ][ ][ ][ ][ ][ ][ ][ ]…┐       │
│ └────┘               └───────────────────────────────────────┘       │
└──────────────────────────────────────────────────────────────────────┘
```
(Rebirth has no hotkey: R is already "hold R to sell" on pets.)

**Phone landscape:**
```
┌───────────────────────────────────────────────────────┐
│(●)5.47M  ↑5.4K/s x10      [🌈 RAINBOW 0:30 ▓▓░]       │
│[🔊][⚙]                    [Lv2][Day35] [NEST 1/9]      │
│[🛍]                                                    │
│[🐾]                                                    │
│[🥚]           (player + world)                         │
│[🪙]                                                    │
│[⬆]                                              ( ⤒ )  │
│[📅]•   ( ◎ )      [🎒 0/15 ▢▢▢▢▢▢▢▢ +7]                 │
│[✨]•                                                   │
└───────────────────────────────────────────────────────┘
```
**Phone portrait:**
```
┌─────────────────────────┐
│(●)5.47M  [🌈 RAINBOW 0:30]│
│↑5.4K/s x10  [NEST 1/9]   │
│[🔊][⚙]                   │
│                         │
│     (player + world)    │
│                         │
│ ( ◎ )            ( ⤒ )  │
│   [🎒 0/15 ▢▢▢▢▢▢ +9]     │
│[🛍][🐾][🥚][🪙][⬆][📅][✨]│
└─────────────────────────┘
```
Tablet looks like desktop with smaller tiles (image 15, top left).

### 6.4 Panels

| Panel | Key | Contents |
|---|---|---|
| SHOP | Q | Tabs: Gear, Nest, Island, Clouds, **Tokens**. Cards with level pips, price, Buy |
| PETS | P | Grid sorted equipped → rarest; tile tap = equip/unequip; Equip best, Unequip all; **Merge** button on tiles with 3+ copies; sell |
| INDEX | I | Left: All + 12 families with counts. Middle: search, rarity filter, grid (found / shiny / "???" silhouette). Right: 3D view, name, tier, ★, stage chain, About, where it drops (real %), owned/equipped count. Top: Discovered N/72, milestone bar |
| STORE | B | Sections: Boosts (temporary), Coins, Passes (permanent), Bundles. Each row says what you get, how long, any cap, and Owned/Active |
| REBIRTH | – | Preview: "You lose" list, "You keep" list, "You gain" (×N coins, +50 tokens), price, confirm |
| DAILY | G | Tabs: Calendar, Daily Goals, Weekly Goals |
| SPIN | H | Free wheel with each prize's odds (free only, as today) |
| SETTINGS | ⚙ | See section 7 |
| Nest card | – | Existing NestTray; chip on phones |

**Merge preview:** "3 × Raindrop Sprite → 1 × Rain Grove ★★ · Earns 4/s (was 3/s for all three) · Costs 100 coins · Always works". Buttons: Merge / Cancel.

---

## 7. Settings spec

| Setting | Control | Default | What it really does | Saved |
|---|---|---|---|---|
| Music | toggle | On | Music bus volume 0 / normal | profile |
| SFX | toggle | On | Effects bus volume 0 / normal | profile |
| UI Scale | slider 80–120%, step 5 | 100% | Multiplies HUD scale within the layout mode | profile |
| Effects | Low / Medium / High | Medium on phones, High on PC | Game particles, trails, bloom strength, pet aura sparkles (`Fx.quality` 0.35 / 0.7 / 1). The label says "game effects"; it doesn't change Roblox's own graphics level | profile |
| Camera Shake | toggle | On | Fx.shake on/off | profile |
| Show Other Pets | toggle | On | Hides other players' followers and their pets' particles | profile |
| Reduced Motion | toggle | Off | No screen flashes, no slam banners, instant panels | profile |
| Coin Pop-ups | toggle | On | Floating "+25" numbers | profile |

- **Speaker icon** on the HUD: tap = mute everything / unmute back to your Music and SFX choices. Shows a crossed speaker when muted.
- Saved in the profile (`settings`), sent once on join; changes go through a `Settings` remote. The server only accepts known keys and values in range.
- Works with mouse, touch and gamepad (selection highlight, B closes).

---

## 8. Robux catalogue (no prices yet)
Prices in `Config` today are placeholders. I'll propose a price ladder after you approve this list.

| Item | Type | Permanent or temporary | Exact benefit | Cap / rule | Status |
|---|---|---|---|---|---|
| 2× Coins | Developer Product | 60 min, stacks | Doubles coins (not tokens) | – | Keep |
| 2× Hatch Speed | Developer Product | 60 min, stacks | Nests hatch twice as fast | – | Keep |
| Coin Sack / Vault / Treasury | Developer Product | one-off | 60 / 240 / 720 min of your current income, at least 50k / 250k / 1M; the panel shows the live number | – | Keep |
| Starter Pack | Developer Product | one per player | 1 h 2× coins + 2× hatch, 2 h of coins, +1 Island level | once | Keep |
| Storm Lord Pack | Developer Product | one per player, until 1 Feb 2027 | Shiny Rainbow Cube pet, 2 h 2× coins | once; real end date, never extended | **Change: remove Lucky Charm** |
| VIP | Game Pass | permanent | ×1.5 coins, gold tag | – | Keep |
| +2 Pet Slots | Game Pass | permanent | Equip 5 instead of 3 | max 5 | Keep |
| Mega Bag | Game Pass | permanent | +5 bag space | – | Keep |
| Turbo Shoes | Game Pass | permanent | +6 walk speed, 2× stamina | – | Keep |
| +3 Nest Slots | Game Pass | permanent | Hatch 3 more eggs at once | max nest 12 | **New (Should)** |
| Weather Trails | Game Pass | permanent | All 4 trails (also earnable with tokens) | cosmetic | New (Optional) |
| Egg Magnet | Game Pass | permanent | Catch from 16 studs instead of 10 | – | New (Optional) |

Real ids: you create these in Creator Hub (or I can create them with Open Cloud if you allow it). Until then they stay `0` = Studio test only, "coming soon" live.

---

## 9. Sounds (START-HERE rules)
- One family: short soft chime (bell, glockenspiel, kalimba or marimba), under 1 s, volume 0.25–0.35. No fanfares, stings or voices.
- Pitch rises with rarity: Common 1.0 → ??? about 1.25. Only Mythical and ??? add one extra soft note.
- Coins: tiny soft tick, pitch 0.95–1.05, at most one every 0.12 s.
- Purchase, rebirth, daily, spin win, merge: same chime family, maybe a soft airy whoosh under it.
- Big rewards dip the music about 30% for under a second instead of being louder.
- Music: only Morning Mood (`1846088038`) and Classic Easter (`1836009208`), alternating. Check both names in Studio and fix the ids if wrong.
- I'll pick 2–3 candidates per sound with `search_asset` (name + length) and list them so you can choose.

---

## 10. Data: save v2 and migration

### 10.1 Schema v2 (same store `WeatherEggs_v1`, same key)

| Field | New? | Meaning | Rebirth |
|---|---|---|---|
| `version` | new | 2 | kept |
| `coins, bagLevel, speedLevel, staminaLevel, warmLevel, nestLevel, clouds, nest` | – | as today | reset |
| `pets, equipped` | – | ids; now may include `#2`/`#3` | reset |
| `index` | – | ids ever found (72 possible) | kept |
| `islandTier, luckLevel, rebirths, passes, bought, receipts, boosts` | – | as today | kept |
| `streak` | meaning changes | days of gifts claimed (never resets) | kept |
| `lastGiftDay, spins, nextSpin, lastSeen` | – | as today | kept |
| `tokens` | new | Weather Tokens | kept |
| `settings` | new | the 8 settings | kept |
| `quests` | new | `{ day, daily = {progress, claimed}, week, weekly = {…} }` | kept |
| `eventGoal` | new | `{ slot, progress, claimed }` for the current event | kept |
| `unlocked` | new | `{ isles = bool, edge = bool }` | kept |
| `showcase` | new | pet id shown on the pedestal | reset with pets |
| `tutorial` | new | last onboarding step done | kept |

### 10.2 Migration v1 → v2 (`SaveShape.migrate`, runs on load before anything else, safe to run twice)
1. No `version` → it's version 1.
2. Pets, equipped, index: ids are unchanged (stage 1 keeps today's ids), so nothing is renamed. `"Shiny Rainbow"` from the Storm Lord Pack is valid as is.
3. `streak`, `luckLevel`, `islandTier`, everything else: kept as they are.
4. `unlocked = { isles = true, edge = true }` for every version-1 save (old players keep their areas).
5. `tutorial` = done if they already have pets or coins.
6. New fields get defaults (`tokens = 0`, default settings, empty quests).
7. `version = 2`.

Tests: a v1 save fixture (copied from a real-looking save) → migrate → check every pet, egg, coin, pass and receipt survived; migrate again → no change.

### 10.3 Rollout safety
- **Newer-save guard:** if a save says `version` higher than the code knows, the server loads it read-only and never writes it. Protects future rollbacks.
- **Rolling back to today's code is not safe** once players have `#2/#3` pets (today's code would drop them). So the rollback plan is: switch features off with flags in `Config` (merge, tokens, goals, area locks) and fix forward. Roblox keeps old versions of each save for 30 days as a last resort.
- Publish with "Shut down all servers" so no old server keeps running beside new ones.

---

## 11. Server safety

| Remote | Args | Checks | Limit |
|---|---|---|---|
| Buy (coin shop + token shop) | item id | known id, price from server, coins/tokens enough, area/level rules | 5/s |
| Pets | action, id | action in {equip, unequip, best, clear, sell, merge, showcase}, id owned, merge has 3 copies + fee | 5/s |
| StoreBuy | key | known key, `canBuy`, pass not owned | 2/s |
| ClaimDaily, Spin | – | as today + limiter | 1/s |
| Settings *(new)* | table | known keys, booleans / numbers in range | 2/s |
| ClaimGoal *(new RemoteFunction)* | goal id | goal exists, complete, not claimed | 2/s |

- One `Guard` server module does type checks (string length, no NaN/inf) and per-player token buckets; logs and drops spam.
- Purchases: P1 and P2 fixes (section 1.6). Grants are idempotent: purchase ids remembered (as today), goal/milestone claims stored as claimed before the reward is added.
- All new rewards (tokens, goals, merges, unlocks) are decided on the server; the client only shows them.

### 11.1 How the systems connect
```mermaid
flowchart LR
  Config[Config + PetCatalog] --> Rules[Shared rules<br/>Eggs, Hatch, Pets, Merge,<br/>Collection, Tokens, Quests, Events]
  Rules --> Server[GameServer / PlayerData]
  Save[(ProfileStore<br/>WeatherEggs_v1)] <-->|migrate v1→v2, save| Server
  Server -->|State fast/slow, Fx, Toast| Client[HUD + panels + Fx]
  Client -->|Buy, Pets, Settings, ClaimGoal, StoreBuy| Guard[Guard: rate limit + checks] --> Server
  Events[WeatherEvents<br/>UTC schedule] --> Server
  Store[StoreServer<br/>ProcessReceipt] -->|grant, then wait for save| Save
  Server --> World[IslandVisuals, Field, Models]
```
**Hatch:** nest timer ends (server) → roll shiny → add pet → Index discover (+coins, +milestone tokens) → goal progress → save copy → `hatch` Fx to everyone → state to owner.
**Merge:** client asks `merge` → server checks 3 copies + fee → removes 3, adds 1 next stage → Index → goal progress → Fx → state.
**Purchase:** Roblox calls ProcessReceipt → already seen? granted → grant → remember id → save → wait until saved → granted.

---

## 12. Build order (one release, about one session per line)

| Phase | Step | Checkpoint |
|---|---|---|
| **B** foundations | B1 Save v2 + migration + newer-save guard | tests: fixture migrates, nothing lost |
| | B2 `PetCatalog` data, `Collection` ids with stages, rates, Index bonus | tests |
| | B3 `Guard`, receipt-after-save, pass re-check, remove paid luck (P1–P5) | tests + Studio test purchase |
| | B4 Settings data + remote | tests |
| | B5 UI theme, modal manager, layout-mode module | Studio screenshots at 4 sizes |
| **C** pets + world | C1 Body-plan templates + 36 models | Studio: one screenshot per family line-up |
| | C2 Merge (server + Pets panel + preview) | tests + playtest merge |
| | C3 New Index panel + milestones | playtest |
| | C4 Hatch/follow/idle/rarity effects use the catalogue | playtest hatch |
| | C5 Missing props (archway, direction sign, banner, crystal), softer event glow | screenshot |
| **D** progression | D1 UTC event schedule + Snowfall + Aurora Night + event goals | tests + playtest event |
| | D2 Weather Tokens + token shop (Lucky Charm moves) | tests |
| | D3 Daily/weekly goals + calendar that never resets | tests |
| | D4 Area unlocks + gates + Island Lv pill | playtest new save |
| | D5 Rebirth preview + showcase pedestal | playtest |
| | D6 Onboarding steps + `!` dots | fresh-save playtest |
| **E** UI + money | E1 HUD redesign in 4 modes | Device Simulator screenshots |
| | E2 Settings popup + speaker | playtest, rejoin keeps settings |
| | E3 All panels on the modal framework | playtest |
| | E4 Store updates (+3 Nest pass, labels, owned states) | Studio test purchases |
| | E5 Calm sound pass + music id check | candidates listed for you |
| **F** release | F1 Economy simulator + tuning | sim report in PROGRESS.md |
| | F2 Full QA (below), exploits, multi-client | checklist |
| | F3 Phone performance pass | MicroProfiler / scene numbers |
| | F4 Release checklist, update notes | ready to publish |

`PROGRESS.md` is updated after every step.

---

## 13. Test plan and acceptance criteria

| Area | How | Pass when |
|---|---|---|
| Rules | `npm test` (new tests for migrate, merge, catalogue, tokens, goals, schedule, guard) | all pass |
| Migration | v1 fixtures: empty, mid, late, shiny-heavy, Storm Lord buyer | every pet/egg/coin/pass/receipt kept; running twice changes nothing |
| Fresh player | Studio, new save | catch → nest → hatch → equip → merge → index in under 5 min, guided |
| Returning player | load a v1 save | same coins, pets, multiplier as before; both areas open |
| Events | fast Studio cycle | countdown matches the real start; goals pay once |
| Goals / calendar | change the clock in tests | no reset after a missed day; unclaimed goals paid at reset |
| Purchases | Studio test grants + receipt replay (same PurchaseId twice) | granted once; never saved as test; luck nowhere in paid items |
| Remotes | spam scripts in a 2-player Studio test | limits hold; bad args ignored; no errors |
| Saves | leave/rejoin, two servers, "shut down" in Studio | nothing lost or doubled |
| UI | Device Simulator: 1920×1080, 1366×768, iPad 4:3, phone landscape, phone portrait | nothing overlaps; touch targets ≥ 44 px; text readable |
| Settings | toggle each, rejoin | applied and kept; Effects Low really lowers particles |
| Performance | phone emulation + MicroProfiler, 8 players' pets | no big frame spikes; effects cleaned up |
| Output log | every playtest | no errors or warning spam |

**Ready to ship when:** all rows pass, plus the brief's list: data preserved, onboarding works, everything server-authoritative, Index accurate, pets clearly low-fi and different, UI fits every size, settings honest and saved, one speaker icon, purchases direct and idempotent, no paid randomness, no fake timers or punishing streaks, safe saves, OK on phones, release + rollback checklist written.

## 14. Release checklist (short)
1. All Phase F tests pass; Output clean.
2. Real product/pass ids in `Config.Store`; descriptions match what's granted.
3. Experience questionnaire updated if anything changed (no paid random items).
4. Publish → "Shut down all servers".
5. Watch for 24 h: errors in the Error Report, purchases granted, save failures, onboarding drop-off (if analytics added).
6. Problem → turn the feature off in `Config` and fix forward (section 10.3).
7. Player update notes: new pets and merge, new Index, goals and tokens, new HUD and settings, calendar no longer resets.

---

## 15. Questions for Reaksa (answered 14 Dec 2026)

Answers: 1 = no players yet, build on this place and its store (no separate Studio store). 2, 3, 4 = go with the recommendations (merge, Weather Tokens, area locks for new saves).


1. **Does the game have real players' saves yet?** If not, I'll point Studio at a separate test store (`WeatherEggs_v1_Studio`) so testing never touches real data. If yes, same idea, plus one careful migration test on a copy of your own save.
2. **Merge (3 → 1 next stage) as the one pet upgrade.** OK? (The alternative is pet levels bought with coins; I recommend merge because it also clears duplicates.)
3. **Weather Tokens** as the only new currency, earn-only. OK?
4. **Area locks for new players** (Gale Isles at 5 Index entries, Storm's Edge at 12; old saves stay open). OK, or keep all areas open?

Also, whenever you like: approve the Robux list in section 8 so I can propose prices, and say if the ✎ renamed pets in section 3.3 are fine.
