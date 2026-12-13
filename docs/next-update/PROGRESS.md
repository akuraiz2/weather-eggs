# Next update: progress

Read `START-HERE.md`, `NOTES.md`, `BLUEPRINT.md`, then this file. Step names match BLUEPRINT section 12.
"Tested" = `npm test` passed. "Studio" = checked in a Studio playtest. Anything not marked Studio is **untested in Studio**.

## Decisions (14 Dec 2026)
- No real players yet: Studio builds and tests on the normal `WeatherEggs_v1` store.
- Merge 3 → next stage, Weather Tokens, area locks for new saves: approved as recommended.
- Notifications (toasts, banners, cards, `!` dots) must be smaller on phone layouts.
- Every new action or reward gets a satisfying, calm sound.
- Monetization hand-steps for Reaksa live in `MONETIZATION.md`.

## Phase B: foundations
| Step | State | Notes |
|---|---|---|
| B1 Save v2 + migration + newer-save guard | Done, tested. Studio: checked 14 Dec | `SaveShape.VERSION = 2`, `SaveShape.migrate` runs before `Reconcile` in `SaveData.load`. Old saves keep everything, get both areas open and skip the guide. Saves from a newer version load read-only. Tests: `tests/migrate.test.lua` |
| B2 Pet catalogue + stage ids + rates + Index bonus | Done, tested. Studio: loads without errors; new names not looked at yet | `src/shared/PetCatalog.lua` (36 pets: names, body plan, feature, Index text). Ids: `Rain`, `Rain#2`, `Shiny Rain#3`. Stage numbers in `Config.Pets.Stages` (rate 1/4/16, equip bonus 1/1.5/2, size 1/1.25/1.6, merge 3, fee ×10/×60). Index: 72 entries, old 24 keep +5%, new +3%, new "all normal" set +50%. Names now show in toasts, island nameplates, Pets panel, old Index. Tests: `tests/catalog.test.lua` |
| B3 Guard, receipt-after-save, pass re-check, remove paid luck | Done, tested. Studio: checked 14 Dec | `src/shared/RateLimit.lua` (pure token bucket + arg checks) and `src/server/Guard.lua` on Buy, Pets, StoreBuy, ClaimDaily, Spin. `ProcessReceipt` grants once, remembers the id, then `SaveData.confirm` saves and waits for Roblox to have it before `PurchaseGranted`. Passes re-check `UserOwnsGamePassAsync`. Storm Lord Pack no longer gives luck; Lucky Charm left the coin shop (owned levels kept; token shop in D2). Test: no Robux item has luck/spins/eggs/tokens. Tests: `tests/ratelimit.test.lua`, `tests/store.test.lua` |
| B4 Settings data + remote | Done, tested. Studio: checked 14 Dec | List in `Config.Settings` (music, sfx, uiScale, effects Auto/Low/Medium/High, cameraShake, otherPets, reducedMotion, popups). `src/shared/Settings.lua` checks values; saved in the profile; `Settings` remote (guarded). Client `src/client/PlayerSettings.lua` loads them once and saves changes. Already obeyed: music/sfx (the current pills now save), effects quality (`Fx.quality`), camera shake, coin pop-ups, screen flashes, other players' followers. Tests: `tests/settings.test.lua` |
| B5 UI theme, modal manager, layout modes | Done, tested. Studio: checked 14 Dec | `Config.Screen` + `src/shared/ScreenLayout.lua` (Desktop / Tablet / PhoneLandscape / PhonePortrait, HUD scale × UI Scale, never below tappable, smaller **notice scale** on phones). Client `src/client/Screen.lua` (mode, scales, `showKeys` from `PreferredInput`, `Screen.bind`). `Ui.lua`: `Ui.Theme` (sheet 15 palette), `Ui.Z` layers, gamepad B closes the top panel (not Esc: Roblox keeps Esc for its menu), reduced motion, gamepad selection, `Ui.confirm` dialog (with open sound), `Ui.dot` (smaller on phones). HUD, toasts, alert, banners, come-back card and area titles now scale from `Screen`; key hints only with keyboard. Hatch pop-ups use pet names. Tests: `tests/screen.test.lua` |

## Phase C: pets + world

| Step | Status | Notes |
|---|---|---|
| C1 Body plans + 36 pet models | Done, tested. Studio: line-up looked at (see below) | `src/shared/PetShapes.lua`: 8 plans (CUBE, BLOB, FLOAT, QUAD, BIRD, SERPENT, BIG, LONG) + one feature function per pet, as plain box lists. `Models.pet` builds from them (pivot 1.8 above the ground, root `Body`, `Eye`/`EyeShine`, `CosmicGlow` kept). 6–14 boxes per pet + 4 face boxes. Tests: `tests/petshapes.test.lua` (every pet builds, matches its catalogue plan, has a face, stays in the box budget, stands on/above the ground, has its own silhouette). Island sell prompt shows the pet name. |
| C2 Merge (server + Pets panel + preview) | Done, tested. Studio: merge checked | `Pets.mergeInfo` / `Pets.merge` (3 of the exact same pet → next stage; shiny stays shiny; unequipped copies go first, an equipped one hands its slot to the new pet; fee egg value ×10 / ×60; always works). Switch `Config.Features.Merge`. Server action `merge` (Index first-find reward, toast, `merge` Fx). Pets panel: ★ stars on tiles, **MERGE ★★** button on the first tile of 3+ copies, preview dialog (`Ui.confirm`). Calm chime `merge` (vol 0.35; Grand adds a soft higher note) + music dips 30% for 0.8 s (`Sfx.dip`). Studio-only `ServerStorage.DevTools` test hook (givePets, coins, dump). Tests: `tests/merge.test.lua` |
| C3 New Index panel + milestones | Done, tested. Studio: checked 14 Dec | New `src/client/Index.client.lua` (old panel removed from HUD; INDEX button / I key open it): milestone bar, family list with counts, All/Normal/Shiny + rarity + search filters, grid with silhouettes, detail with spinning 3D pet (silhouette until found), ★, stage chain, About, real drop % per area (`Eggs.chances`), owned/equipped, bonus. Milestones: +50 Weather Tokens every 6 entries (`Config.Collection.Milestone`), saved `indexMilestones`, paid on join (old saves catch up), hatch and merge, with a toast + soft chime. Tests: `tests/index.test.lua`. Studio: 22/72 shown, catch-up paid 150 tokens, no errors. |
| C4 Hatch/follow/idle/rarity effects use the catalogue | Done, tested. Studio: checked 14 Dec | Rarity rings tried and removed (looked sloppy). Stage 1–2 pets give off a little weather; Grand (★★★) pets more, bigger, with a soft light. "Low" effects hides sparkles on other players' pets. Fixed: the pop-in animation could leave a pet 5× too big (parts streamed in mid-animation); it now restores each part's exact size. |
| C5 Missing props, softer event glow | Done. Studio: checked 14 Dec | New box props in `MapDecor`: `sign` (direction sign), `banner`, `crystals`. Banners beside each Gale Isle arch, an arrival sign on each Gale Isle (STORM'S EDGE / STORM FIELD), purple crystal clusters on the isles. Event screen tint softer (0.84 white mix, brightness -0.015). |

C1 Studio look (Edit mode line-up, 14 Dec): 34 of 36 read clearly. Fixed after looking: Cosmic Kraken (tentacles now splay out), Wind Glider (shorter wings). Mini Cyclone was redesigned twice (now rings widening upward); the last version wasn't seen because Studio's 3D view stopped capturing.

C2 Studio (14 Dec): gave 3 Raindrop Sprites with DevTools, merged through the remote → toast, MERGED! banner, Rain Grove ★★ (+4/s) in the panel and on the island, Index 18 → 19. Not clicked: the preview dialog itself (the mouse tool can't hit game UI here). Reaksa's save now has 1 extra Raindrop Sprite, 1 Rain Grove and +5,000 test coins. (D3 test later added ~+4.2M coins and some tokens from a test goal claim.)

## Phase D: progression

| Step | Status | Notes |
|---|---|---|
| D1 UTC event schedule + Snowfall + Aurora Night + event goals | Done, tested. Studio: checked 14 Dec | `Events.at(t)`: 4-minute slots from UTC time (Studio 75 s), cycle Thunderstorm, Snowfall, Heatwave, Rainbow Drop, Thunderstorm, Aurora Night; every server shows the same countdown. Snowfall (Snow ×6, Hail ×4, eggs last 1.6×, falling snow), Aurora Night (Aurora ×8 on the isles, night sky + box light ribbons). Each event has a goal (+20/+25 tokens) shown in a pill under the event banner, and every catch during an event gives +1 token (max 30). New server hub `Activity` (catch / nest / hatch / merge). DevTools `activity` command. Tests in `tests/events.test.lua`. Studio: schedule, goal pill, catch tokens checked. Aurora Night sky not looked at yet. |
| D2 Weather Tokens + token shop | Done, tested. Studio: checked 14 Dec | SHOP → TOKENS tab: Lucky Charm (150/250/400/600/900 tokens) and the running event's egg (straight into the nest, 60–200 by rarity). Rebirth pays +50 tokens. `Config.Tokens`. Tests: `tests/tokens.test.lua`. Studio: tab, maxed charm, Rainbow Egg 200 during Rainbow Drop. |
| D3 Daily/weekly goals + calendar that never resets | Done, tested. Studio: checked 14 Dec | `src/shared/Goals.lua` (3 daily goals a day from a pool, same for everyone; 5 weekly; all-3 bonus +15; finished-but-unclaimed goals paid at the reset; saved in `goals`). DAILY panel has tabs Calendar / Daily goals / Weekly goals with progress bars, CLAIM / CLAIMED / GO and `!` dots. Calendar never resets (missing a day gives the next gift); "Day N" pill. Tests: `tests/goals.test.lua`, updated rewards/comeback tests. Studio: goals counted, claim pays once (+10 tokens, +10 min coins), panel looked at. |
| D4 Area unlocks + gates + Island Lv pill | Done, tested. Studio: checked 14 Dec | `Config.Unlocks`: Gale Isles at 5 Index entries, Storm's Edge at 12 (old saves already open). `Collection.unlockAreas` / `zoneOpen`; server refuses catches in a locked area (toast) and opens areas on join, hatch and merge with a NEW AREA! banner + chime. Gates (`Decor.gate`, tag `AreaGate`) on each isle bridge and edge path: open on the server, closed only on your client while locked (`AreaGates.client`), with a "Discover 5 pets to open the Gale Isles" sign. HUD pill "Island Lv N · Day N". DevTools `lockAreas` / `unlockCheck`. Aurora Night looked at: ribbons visible; made softer and the night lighter after looking. |

## Extras (asked by Reaksa)
- **Your island glow** (`src/client/MyIsland.client.lua`, numbers in `Config.MyIsland`): only you see a soft mint wall (22 studs tall) around your island's edge that fades out going up and breathes slowly (still with Reduced motion). Studio: checked 14 Dec, visible up close and from the intro camera.

## Next
D5: rebirth preview + showcase pedestal. Owed looks: Mini Cyclone, the merge preview dialog (tap MERGE on a tile).

## Monetization
- `docs/next-update/MONETIZATION.md`: Reaksa's hand steps (make products/passes, send ids, Studio test, Managed Pricing check, dashboards).
- Store panel shows live prices from `GetProductInfoAsync` (Config `robux` is only the fallback). Untested in Studio.
- Waiting on: product and pass ids from Reaksa.

## Studio checks still owed
- Store: with real ids, buttons show Creator Hub prices.
- B5: Device Simulator at iPad and phone landscape: HUD fits, toasts/banners smaller on phone, no key hints on touch. (Desktop checked.)

## Studio check results (14 Dec 2026)
- B1: Output "SaveData: moved Reaksa008009's save to version 2"; 7 rebirths, 18 Index entries kept. Second join: no second move.
- B3: spamming Buy → one "Guard … too fast" warning. Studio test purchase (2x Coins) works. Note: the spam test really bought ~8 Speed upgrades on Reaksa's save (coins 3,838 → ~300).
- B4: music off + effects Low survived a rejoin; junk setting ignored. Put back to on/Auto after.
- B5: Desktop mode at 2271×1124, scale 1.15, key hints shown (PreferredInput = KeyboardAndMouse). Confirm dialog sits above the store. Esc does NOT reach the game (Roblox menu takes it) → removed Esc-to-close; gamepad B stays.
- Output: only `rbxassetid://203785492 … Asset type does not match` (not in our code or the game tree; likely a Studio plugin).
