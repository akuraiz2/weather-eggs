# Weather Eggs: master plan (read this first, every session)

Owner: Reaksa (rksaa). First Roblox game. Very visual, often on his phone, at work or asleep.
This file says **what the game is, where it stands, and what to do next, in order**.
It sits on top of `CLAUDE.md` (rules, code map) and points to the detail docs.

## 1. The game in one breath
Blocky low-fi floating-island simulator. Catch weather eggs in the Storm Field, Gale Isles and Storm's Edge, hatch them in your nest, pets earn coins on your island, merge 3 → next stage, fill the Index, rebirth, steal, events every 4 minutes (UTC schedule). Calm, cosy, rewarding. Polished low-fi, not detailed fantasy.

## 2. Docs map (open only what the task needs)
| Need | File |
|---|---|
| Rules, code map, how to test | `CLAUDE.md` |
| Full design brief (long) | `docs/next-update/MASTER_PROMPT.md` (section 0 of START-HERE overrides it) |
| Approved design: catalogue, economy, UI map, build order | `docs/next-update/BLUEPRINT.md` |
| What is done / tested / next | `docs/next-update/PROGRESS.md` (update after every step) |
| Image notes (instead of re-opening every image) | `docs/next-update/NOTES.md` |
| Which art image wins, box budget, art sessions | `docs/art/ART-REVIEW.md` |
| Exact box numbers per pet family | `docs/art/specs/*.md` |
| Blender / voxel models | skill `blender-voxel` (`.claude/skills/blender-voxel/SKILL.md`) |
| Robux steps for Reaksa | `docs/next-update/MONETIZATION.md` |
| Old VFX plan (steps 1–9 done) | `docs/VFX-PLAN.md` |

## 3. Where it stands (15 Dec 2026)
- **Gameplay** Phases 0–8: done.
- **Next update** (BLUEPRINT section 12): B1–B5, C1–C5, D1–D4 done and checked in Studio. **Left:** D5, D6, E1–E5, F1–F4.
- **Style change (15 Dec):** Reaksa hates the cute face plate. New direction to test: "badass + cubie details" (armour plates, small scale cubes, glowing slit eyes, no face plate). Showcase: Voltwing Drake. If he likes it in Studio, the families get redesigned in this style.
- **Art:** reference sheets for all 12 families are in `docs/art/`. Rain was rebuilt from its spec in Studio parts; Reaksa was not happy with the head and face. That is why we now go through Blender.
- **New (15 Dec):** Blender pipeline works: box data → bevelled mesh + shared palette texture + preview sheets + FBX. Tested in the cloud on the Rain family (`docs/art/renders/rain-blender-test.jpg`). **Untested:** importing the FBX into Studio.

## 4. Decisions that are fixed (don't reopen)
- Boxes and voxels only. No spheres, no smooth sculpts, no realistic textures.
- Pets, eggs and hero props (islands, trees, bridges, arches, signs, lamps) are built in **Blender with the `blender-voxel` skill**. The game's box data (`PetShapes.lua`, prop JSON) stays the source of truth; the box version stays as a fallback.
- The map **layout** stays in code (`MapBuilder`, `MapDecor`). Never one giant map mesh.
- Colours: `Config.lua` egg `color`/`accent`, shared through `assets/blender/palette.png`.
- Server decides everything; clients only display. Effects go through the `Fx` remote.
- No paid randomness, no fake timers, no punishing streaks. Calm, soft sounds.
- Save store stays `WeatherEggs_v1` with versioned migration. Never lose a player's pets, eggs or coins.

## 5. How every session works
1. Read this file, then `PROGRESS.md` (and `ART-REVIEW.md` for art). Open only the files you need.
2. One phase step, one pet family, one prop group or one effect per session. `/clear` between them.
3. **Look before you say it's done.** Art: Blender render next to the reference first, then a Studio screenshot. Gameplay: `npm test`, Studio playtest, one or two screenshots, Output log clean.
4. Max 3 fix rounds on the same look, then stop and tell Reaksa what's still wrong.
5. Show Reaksa pictures he can open on his phone: commit sheets to `docs/art/renders/` and say the file name. When a look is a taste choice, give 2–3 labelled options (A/B/C) instead of picking.
6. Update `PROGRESS.md` (and the art progress table below). Commit with a clear message, push to `main`.
7. Report in 3 lines: what changed, how it was checked, what's left. Say "untested" for anything not seen.

## 6. The plan, in order
Track A (look) goes first because that's where the game is weakest. Track B finishes the update. After A3, alternate one A and one B session if Reaksa wants gameplay progress too.

### Track A: look (Blender)
| Step | What | Done when |
|---|---|---|
| A0 | Setup: Blender installed, skill runs on Reaksa's PC. Build the showcase **Voltwing Drake** (`assets/blender/showcase/storm_drake.py`, render in `docs/art/renders/showcase-voltwing-drake.jpg`) | his render matches the committed one |
| A0.2 | **Celestial Dragon v2** hero model from `docs/art/celestial-dragon/BRIEF.md` (renders only) | Reaksa approves the contact sheet |
| A0.5 | Get the drake into Studio as one test model (FBX import, palette upload, `_Neon` parts set to Neon), standing on Reaksa's island. No game code yet besides a Studio-only test spot | Reaksa sees it in a playtest and says yes/no to the style |
| A1 | Mesh support in the game: `Config.Meshes`, `Models.pet` uses MeshParts when ids exist (box fallback), `_Neon` → Neon, Eye blink and PetLife work on meshes. First FBX import checklist (skill) done with Rain | Rain family in Studio as meshes, screenshot next to the reference |
| A2 | Rain family redo: fix head, face and proportions from `specs/rain.md` and the sheet, in Blender renders first | Reaksa says yes to the render, then the Studio screenshot |
| A3 | The other families, one per session: Snow, Sun, Thunder, Hail, Fog, Tornado, Wind, Eclipse, then Aurora, Rainbow, Cosmic | each: render approved → imported → Studio screenshot |
| A4 | Eggs: 12 eggs as voxels from `phase-2/eggs-all-12.jpg` (6–10 stacked layers each) + crack overlays | sheet of 12 approved, then in game |
| A5 | Hatch: shell shards (voxel), 6 beats, 7 rarity bursts (`phase-3`) | 3 timed screenshots |
| A6 | Map hero props in Blender: island block edges, trees, bushes, rocks, crystals, bridges, arches, lamps, tall name sign (`phase-8`). `MapDecor` places the meshes | before/after screenshots from the same camera spots |
| A7 | Pet motion per body plan (`phase-6`): moves the separate mesh objects (Leg_n, Wing_n, Tail_n, Ear_n) | 3 checks per body plan |
| A8 | Faces (`phase-5/faces-v2-face-only.jpg`) as decals on the face plate | 4 moods screenshot |
| A9 | Event skies (`phase-7`), Aurora Night first | screenshot vs mood image |
| A10 | Rarity auras + name tag frames (`phase-9`) | all 7 side by side |

### Track B: finish the update (BLUEPRINT section 12)
| Step | What |
|---|---|
| B-D5 | Rebirth preview + showcase pedestal |
| B-D6 | Onboarding steps + `!` dots (fresh save) |
| B-E1 | HUD redesign in 4 layout modes |
| B-E2 | Settings popup + one speaker icon |
| B-E3 | All panels on the modal framework |
| B-E4 | Store updates (+3 Nest pass, labels, owned states) |
| B-E5 | Calm sound pass + music id check (list candidates for Reaksa) |
| B-F1 | Economy simulator + tuning |
| B-F2 | Full QA, exploits, multi-client |
| B-F3 | Phone performance pass (meshes from Track A should help: count parts and triangles before/after) |
| B-F4 | Release checklist + update notes |

### Art progress (update this table)
| Item | Render approved | In Studio |
|---|---|---|
| Pipeline test (Rain, cloud) | test only | no |
| Rain | | |
| Snow | | |
| Sun | | |
| Thunder | | |
| Hail | | |
| Fog | | |
| Tornado | | |
| Wind | | |
| Eclipse | | |
| Aurora | | |
| Rainbow | | |
| Cosmic | | |
| Eggs | | |
| Map props | | |

## 6b. Blender live (Blender MCP)
Reaksa likes to watch models being built in his own Blender. Setup once (Windows PowerShell):
1. `winget install --id=astral-sh.uv -e`, then open a NEW terminal.
2. `uvx mcp-for-blender setup` (pick Claude Code; it also installs the Blender addon). Manual fallback: `claude mcp add blender uvx mcp-for-blender` and `uvx mcp-for-blender install-addon`.
3. Blender: Edit → Preferences → Add-ons → enable "Interface: MCP for Blender" (turn telemetry off in its preferences). In the 3D view press N → MCP tab → Start MCP Server.
   If Blender says `No module named 'blender_mcp'`: the auto-install put the file in the wrong version folder. Fix: save https://raw.githubusercontent.com/ahujasid/mcp-for-blender/main/addon.py, then Add-ons → ⌄ (top right) → Install from Disk → pick it → tick it.
4. Restart Claude Code, check `/mcp` shows `blender`.
Then Claude Code builds through the MCP: one module at a time, viewport screenshot after each.

## 7. Things only Reaksa can do (ask, then wait)
- Install Blender (blender.org, default folder).
- Import FBX files and upload `palette.png` in Studio, then paste the asset ids (unless he gives an Open Cloud API key).
- Upload VFX textures, face decals, sounds. Make Robux products and passes.
- Approve every look (pet, egg, prop, effect) and every economy change.
- Publish the game.

## 8. Prompts Reaksa pastes into Claude Code
Start of any session:
> Read docs/GAME-MASTER.md and do the next step in its plan. Tell me first which step that is.

Specific steps:
> **A0:** Read docs/GAME-MASTER.md and the blender-voxel skill. Find Blender on my PC. Run `python assets/blender/showcase/storm_drake.py` (or with Blender's python), then build `assets/blender/showcase/storm_drake.json` with --render --fbx --bg dark --views q,front,side. Show me the render path. Don't change the game yet.

> **A0.5:** Read docs/GAME-MASTER.md and the blender-voxel skill. Walk me click by click through importing build/blender/Showcase_VoltwingDrake.fbx and uploading assets/blender/palette.png in Studio. Then, with the Studio MCP, put the drake on my island, set every part ending in _Neon to Neon, playtest, and take 2 screenshots (3/4 and side). Do the first-import checklist and fix the export if anything is off.

> **A1:** Read docs/GAME-MASTER.md and the blender-voxel skill. Do step A1: add mesh support with the box fallback, then walk me through importing Rain step by step and wait for my asset ids. Then do the first-import checklist and fix the export if needed.

> **A2/A3 (one family):** Read docs/GAME-MASTER.md, ART-REVIEW.md and the blender-voxel skill. Do the <Family> family: spec numbers → Blender renders next to the sheet → fix max 3 rounds → commit the sheet to docs/art/renders and stop for my approval.

> **A4–A10:** Read docs/GAME-MASTER.md and ART-REVIEW.md. Do step A<n>. Renders or screenshots first, my approval before importing.

> **Track B:** Read docs/GAME-MASTER.md and PROGRESS.md. Do step <B-xx>. npm test, Studio playtest, screenshots, update PROGRESS.md, push.

Overnight:
> Read docs/GAME-MASTER.md. Work through Track A renders for <families> on your own. Don't import or change game code. Commit each render sheet to docs/art/renders and leave a morning report in docs/art/NIGHT-LOG.md.
