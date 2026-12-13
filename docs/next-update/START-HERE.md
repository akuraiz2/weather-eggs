# Next big update: start here (for Claude Code)

Reaksa wants ONE planned, complete update this time, not small patches.
The flow matters more than speed. Follow this file in order.

## 1. Read everything first (no code yet)
Read in this order, all of it:
1. `CLAUDE.md` (project rules, code map).
2. `docs/next-update/MASTER_PROMPT.md`: the full brief. It was written for a
   chat session, so section 0 below overrides the parts that don't fit.
3. `docs/next-update/Reference_Images/REFERENCE_INDEX.md`: what each image
   means and which ones are the source of truth.
4. **Open and look at every image** in `docs/next-update/Reference_Images/`
   with the Read tool (01 to 18). Look most closely at 11, 12, 13, 15, 16,
   17, 18. Use `Reference_Contact_Sheet.jpg` only as an overview.
   For each image, write 1 to 3 lines of what you take from it into
   `docs/next-update/NOTES.md` (layout, colours, shapes, what to skip).
   Later sessions read NOTES.md instead of re-opening every image.
5. `docs/VFX-PLAN.md` and the current code (`src/`), only the files you need.

## 0. Overrides to the master prompt
- The repo IS the project. Don't ask for a .rbxl file. Rojo syncs `src/`
  into Studio; check work with the Roblox Studio MCP (playtest, one or two
  screenshots, Output log).
- Keep everything that works today. Audit `src/` first; extend, don't rewrite.
- Save data: keep store name `WeatherEggs_v1`. Add a `version` field in
  `SaveShape` and migrate old saves (old pets, eggs, coins must survive).
  Existing pet ids must map into the new catalogue.
- Music: ONLY two songs, alternating. Already set in `Config.Sound.Music`:
  Morning Mood (Grieg, "Peer Gynt Suite No.1") `1846088038` and Classic
  Easter (AXS Music, Grow a Garden theme) `1836009208`. The ids come from a fan
  list: play each in Studio, read the asset name, fix the id if it's wrong.
  Don't add other songs.
- Reward and achievement sounds: Reaksa finds them too much. Make them
  calm and rewarding, matching the soft low-fi feel:
  - One sound family: a short soft chime (bell, glockenspiel, kalimba or
    marimba), under 1 second, no fanfares, no stings, no voices.
  - Volumes about 0.25 to 0.35. Bigger rarity = slightly higher pitch
    (Common 1.0 up to ??? about 1.25), and only the top 2 tiers add one
    extra soft note. Not louder, not longer.
  - Coins: a tiny soft tick, random pitch 0.95 to 1.05, at most one every
    0.12 s so streams of coins don't stack.
  - Purchase, rebirth, daily, spin win: the same chime family, maybe with a
    soft airy whoosh under it.
  - Dip the music about 30% for under a second on big rewards instead of
    making the sound louder.
  - You can't hear sounds. Pick 2 or 3 candidates per sound with the
    `search_asset` tool (read their names and lengths), put them in
    `Config.Sound`, and list them in the report so Reaksa can choose.
- Paid randomness: the "Storm Lord Pack" in `Config.Store.Bundles` gives
  `luck = 1` (a Lucky Charm). That is a paid luck modifier, which the brief
  forbids. Remove the luck from paid items (keep Lucky Charm as a free/earned
  reward only). Limited offers (`ends`) are fine only if the date is real,
  shown clearly, and never reset.

## 2. Phase A output (stop and wait for Reaksa)
Write `docs/next-update/BLUEPRINT.md` with the Phase A deliverables from the
master prompt (audit, Must/Should/Optional/Don't build, pet catalogue, economy
table, UI map for desktop/tablet/phone, settings spec, Robux list without
prices, save migration, test plan). Use tables. Keep it readable for a
non-coder. Then STOP and ask Reaksa to approve before Phase B.

## 3. Building (Phases B to F)
- One phase (or one subsystem) per session. Use `/clear` between them.
- After each subsystem: `npm test`, Studio playtest, one or two screenshots,
  Output log clean, commit, push.
- Keep `docs/next-update/PROGRESS.md` up to date: what's done, what's
  tested, what's untested, what's next. Every new session reads
  `START-HERE.md`, `NOTES.md`, `BLUEPRINT.md` and `PROGRESS.md` first, so it
  can continue without re-reading everything.
- Keep the blocky low-fi style: boxes only, pets about 6 to 14 parts.
- Say "untested" for anything not checked in Studio.

## Prompt Reaksa pastes into Claude Code
> Read docs/next-update/START-HERE.md and do exactly what it says. Read every
> file it lists and open every reference image before planning. Write NOTES.md,
> then BLUEPRINT.md, then stop and wait for my approval.

For later sessions:
> Read docs/next-update/START-HERE.md, NOTES.md, BLUEPRINT.md and PROGRESS.md.
> Continue with the next item in PROGRESS.md.
