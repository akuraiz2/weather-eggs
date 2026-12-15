# Weather Eggs: instructions for Claude Code

Owner: Reaksa (rksaa), first Roblox game, learning as we go. Answer in plain, short, verb-first words. Say "untested" when something wasn't checked in Studio.

## What this is
A blocky low-fi Roblox simulator: catch weather eggs in the Storm Field, hatch them into pets on your island, earn coins, upgrade, steal, rebirth. Gameplay (Phases 0–8) is done. The current focus is **VFX, animation and feel**: follow `docs/VFX-PLAN.md` (steps 1–9 are done, plus a polish pass: decorated map, wooden bridges, far islands, 8 egg types, new pet look, cinematic intro and area titles; next is step 10: sounds, then a phone performance pass).

## Start every session here
Read `docs/GAME-MASTER.md` first: what the game is, where it stands, the plan in order, and the prompts. Models (pets, eggs, map props) are built in Blender with the `blender-voxel` skill.

## Next big update (current focus)
Before any work on the next update, read `docs/next-update/START-HERE.md` and follow it. It points to the master brief, the reference images, and the progress files.

## Art references (read before any art, VFX, pet or animation work)
Read `docs/art/ART-REVIEW.md` first. It says which concept image is the source of truth, which pet families are ready, the box budget, and how to work (one family or effect per session, compare screenshots with the reference, stop after 3 tries).

## Style rules
- Everything is made of **boxes** (blocky low-fi), not spheres or cylinders.
- Colours come from `src/shared/Config.lua` (egg `color`/`accent`), matching the reference sheet.
- UI icons come from the atlas (`Config.Icons.Atlas`, map in `src/shared/Icons.lua`).
- The HUD scales with the screen; keep new UI inside the layout groups at the end of `HUD.client.lua`.

## Code map
- `src/shared/`: pure rules (no Roblox services), tested by `npm test`. Config, Eggs, Hatch, Steal, Events, Comeback, Collection, Rebirth, Income, SaveShape, Models, Icons, Rarity (7 tiers, pet size, egg weight), Pets (inventory/equip), Store (Robux store maths), Layout (incl. rare-egg zones).
- `src/server/`: GameServer (loop, joins, nest, shop), PlayerData (state, remotes, `fx`/`fxAll`), Field, EggSpawner, WeatherEvents, Stealing, IslandVisuals, BackStack, SaveData (ProfileStore), MapBuilder, StoreServer (ProcessReceipt, passes; ids in `Config.Store`, 0 = Studio test, never saved).
- `src/client/`: HUD, Fx (effects library), FxPlayer (server-triggered effects), PetLife, EventFx, Movement, Ambience (world motion: cloud, wind, bridges, birds, cloud sea), Cinematic (join intro, area titles, vignette), Ui (shared panel style), Inventory (P), Store (B), NestTray (nest card: egg tiles with progress), Rewards (DAILY 7-day calendar + SPIN wheel; rules in shared Rewards, server RewardsServer), Sfx (Audio API sound library: buses, 2D/3D, music), SoundFx (hooks sounds to Fx events, music, MUSIC/SFX toggles; ids in `Config.Sound`), PetFollow, RarityFx, ZoneWind (gusts on Storm's Edge paths).
- Egg areas (`Config.Zones`): Storm Field (common), Gale Isles (rare, long bridges), Storm's Edge (Legendary+, narrow windy paths). Rare eggs are heavy (slow you down).
- `src/server/MapDecor.lua`: the box-built decorations (trees, lamps, fences, bridges, arches, far islands) that MapBuilder places.
- The server decides everything; clients only display. Effects go through the `Fx` remote.

## How to work
1. Make small edits in `src/`. Put tuning numbers in `Config.lua`.
2. Run `npm test` (syntax plus rule tests) before saying anything works.
3. Rojo is already running (`rojo serve`); Studio syncs on save.
4. Use the Roblox Studio MCP to check your work:
   - Start a playtest.
   - Take **one or two** screenshots at the moments that matter.
   - Read the Output log for errors.
   - Stop the playtest.
5. Commit with a clear message and push to `main`.

## Save tokens
- Read only the files you need. Don't re-read whole big files (HUD.client.lua is long).
- Take screenshots only when checking visuals. Don't record video unless asked.
- Use `/clear` between unrelated tasks.
- Keep reports short: what changed, how it was tested, what's left.
