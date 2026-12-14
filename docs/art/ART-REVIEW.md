# Art review: what we have, what each image is for, what is still missing

Reviewed 14 Dec 2026 by Claude (every image looked at). Claude Code: **read this file before touching any art, VFX, pet model or animation.** Then open only the images you need for the task.

Images are in `docs/art/phase-N/`. They are concept art made in ChatGPT, not game assets. They are copies resized to 1600 px or less (Phase 1 are PNG, the rest JPG).

## 0. Round 2 arrived (15 Dec): this section wins over the tables below
- **Faces:** `phase-5/faces-v2-face-only.jpg` replaces the cat-head sheet. Face only, 4x4, white background. Order, row by row: neutral, happy, happy-closed (^ ^), flat/sleepy, surprised (small o mouth), star eyes with tongue, shy (blush lines), angry with sparks, sad with tears, sleeping (zzz), laughing (> <), wink, determined, dizzy swirl, heart eyes, sparkle eyes. For a texture: turn the dark ink into alpha, keep pink as colour.
- **Aurora** (`phase-4/aurora-family.jpg`): Aurora Wisp, Aurora Stag, Northern Spirit. READY. Replaces the fox sheet.
- **Rainbow** (`phase-4/rainbow-family.jpg`): Rainbow Cube, Prism Pup (winged four-legged), Rainbow Phoenix. READY. Replaces the hound sheet. Phoenix tail fan: 5 to 6 thin slabs.
- **Cosmic** (`phase-4/cosmic-family.jpg`): Star Speck, Orbit Ray, Cosmic Kraken. READY. Kraken: 6 block tentacles. Orbit Ray tail: 5 small boxes in steps.
- **Thunderstorm** mood: `phase-7/mood-thunderstorm.jpg`.
- **Name sign:** `phase-8/island-v4-tall-posts.jpg` is the one to use (tall posts, big glowing board; it hides some stands from this angle, so make the board high and the posts thin). `island-v3` is the older low gate.
- **Name tag frames:** `phase-9/name-tag-frames.jpg`, 7 frames: white, green, blue, purple, gold, pink-gold, rainbow.
- All 12 pet families now have a sheet. Black-background face sheet was not made: not needed.

## 1. Rules about which image wins
| Topic | Source of truth | Ignore |
|---|---|---|
| Egg models | `phase-2/eggs-all-12.jpg` | the smooth faceted eggs in phase 3 |
| Egg crack stages and shell pieces | `phase-2/egg-crack-stages-rain.jpg` | |
| Hatch timing (6 beats) and rarity burst colours | `phase-3/*` | the egg and pet drawn in phase 3 (different from the real ones) |
| Pet designs | `phase-4/*-family.jpg` | pet looks in phase 6 and phase 9 |
| Pet movement and timing | `phase-6/motion-*.jpg` | pet looks in phase 6 |
| Sky, light and weather mood | `phase-7/*` | the exact island layout (use the real map) |
| Island, tiers, name signs | `phase-8/*`; for the name sign use `island-v3-tall-sign.jpg` (glowing gate board with corner lights, on two posts at the bridge) | the low board in `island-v2.jpg` |
| Rarity glow | `phase-9/rarity-auras.jpg` | the cube pet shape |
| Particle textures | `phase-1/*` | |

If two images disagree, the earlier row of this table wins. If something is not in the table, ask Reaksa.

## 2. Verdict per phase
| Phase | Verdict | Notes |
|---|---|---|
| 1 VFX textures (4 sheets, 64 shapes) | **Great, use as is** | White shapes on black. The black is not pure: subtract a floor of about 12 before turning brightness into alpha, or a faint square shows. Shapes are not exactly on the 4×4 grid: cut each shape by its own bounding box with padding, not by fixed cells. The shaded 3D-looking shards, gems and rocks do not match the box style: use them only for small shell shards, use the pixel sheet (1b) for sparkles and confetti. |
| 2 Eggs (12 + crack stages) | **Great** | Stepped voxel shapes, one clear accessory each (cloud cap, ice crown, sun rays, leaf wings, bolt horns, ice cubes, funnel, aurora curtains, gold crescent, star specks with ring, rainbow stripes). Fog and Tornado are both grey: keep the funnel on Tornado and the cloud wisps on Fog. Build each egg from about 6 to 10 stacked slabs, not every voxel. Crack stages: 3 white crack overlays, then the burst with 4 to 5 shell pieces. |
| 3 Hatch storyboard + 7 rarity bursts | **Great for timing and colour** | Beats: idle, tilt left, tilt right with first crack, hard shake with glowing cracks, burst with ring and rays, pet pops with squash and stretch. Bursts: Common grey puff, Uncommon green sparkles, Rare blue ring, Epic purple rays and crystals, Legendary gold pillar and ring, Mythical pink and gold with orbiting blocks, ??? rainbow pillar with glitch bars and a dark centre. |
| 4 Pet sheets | **9 families ready, 3 need work** (see section 3) | Same layout everywhere: hero, front/side/back, exploded boxes, and a view in the world with its effect. The face is a pale plate with two dark rectangle eyes, a small smile and pink cheek boxes. |
| 5 Faces | **Redo** | The 16 expressions are right, but each is a whole cat head with ears and fur. A face texture needs the face only. See round 2, prompt B. |
| 6 Motion (8 body shapes) | **Great, use for motion only** | Each sheet has idle (up and down), walk (4 frames), start and stop (lean, normal, settle squash), and reactions (happy jump, look left and right, sleep). |
| 7 Event moods | **Great, 1 missing** | Calm day, Aurora Night, Snowfall, Heatwave, Rainbow Drop and the aurora layer breakdown. Thunderstorm is missing. |
| 8 Island, tiers, signs | **Great, 1 problem** | The name sign is a low board at the front. It must be tall or high up to be read from far away. See round 2, prompt D. |
| 9 Rarity auras | **Good** | 7 tiers. The name tag frames (second image) were not made. See round 2, prompt E. |

Also: `phase-4/` had an exact duplicate of the Tornado sheet. It was left out.

## 3. Pet families: ready, changed, missing
Pet ids stay the same (`Rain`, `Rain#2`, `Rain#3`). Only display names and shapes change, so saves are not affected.

| Family | Sheet | Names on the sheet | Status |
|---|---|---|---|
| Rain | `rain-family.jpg` | Raindrop Sprite, Rain Grove, Storm Whale | **Ready.** Whale: halo ring = 4 slabs, cloud = 3 boxes, leg glow = 2 thin bars. |
| Snow | `snow-family.jpg` | Snow Puff, Frost Cub, Glacier Fox | **Ready.** |
| Sun | `sun-family.jpg` | Sunling, Solar Ram, Radiant Lion | **Ready.** Ram horns are curls: build each as 3 to 4 boxes. Lion mane about 6 ray blocks. |
| Thunder | `thunder-family.jpg` | Thunder Bit, Volt Hound, Thunder Titan | **Ready.** Titan armour: merge into bigger boxes (budget below). |
| Hail | `hail-family.jpg` | Hail Slime, Hail Golem, Cryshorn | **Ready.** |
| Fog | `fog-family.jpg` | Mist Mote, Haze Hare, Fogbank Tortoise | **Ready.** Cloud pieces: 3 boxes each. |
| Tornado | `tornado-family.jpg` | Mini Cyclone, Cyclone Drake, **Vortex Drake** | **Ready.** Stage 3 is renamed from Vortex Raptor (Reaksa's choice). |
| Wind | `wind-family.jpg` | Breeze Bud, Wind Glider, **Wind Strider** | **Ready with a change.** Stage 3 is a bird, so the catalogue's Sky Serpent is dropped. The sheet has text labels: ignore them. |
| Eclipse | `eclipse-family.jpg` | **Eclipse Pup, Eclipse Wolf**, Eclipse Sovereign | **Ready with a change.** Replaces Shadow Orb and Eclipse Whelp. Crescent tail = 3 boxes in an L. Halo = square ring. Text labels: ignore. |
| Aurora | `aurora-family.jpg` | Aurora Pup, Aurora Fox, Aurora Kitsune | **Hold.** Fox line, not the catalogue's Wisp, Stag, Northern Spirit. Looks too much like the Rainbow and Eclipse lines. |
| Rainbow | `rainbow-family.jpg` | Rainbow Pup, Rainbow Hound, Rainbow Seraph | **Hold.** Fox/hound line, not the catalogue's Cube, Prism Pup, Phoenix. Same silhouette problem. Stage 3 has a round halo and many feather panels. |
| Cosmic | none | | **Missing.** No sheet yet. |

**The silhouette problem:** Aurora, Rainbow and Eclipse all use the same shape: a pup with pointed ears and a big fluffy tail. Players tell pets apart by outline first, so each family needs a different animal. Default plan: keep Eclipse as drawn (wolf), redo Aurora and Rainbow with the catalogue animals (round 2, prompts A1 and A2), and make Cosmic (prompt A3).

### Box budget (the number to respect)
- Stage 1 and 2: about 6 to 14 boxes plus the face. Stage 3: up to about 18.
- Heaviest stage 3 pets: Thunder Titan, Radiant Lion, Wind Strider, Eclipse Sovereign. Merge small facets into larger boxes, keep the silhouette.
- Wings are 2 to 3 slabs each (a tilted slab with a glowing inner slab).
- Round things (halos, crescents, horn curls) are built from boxes, never spheres or cylinders.
- Cheek boxes and the face plate are always present on stage 1. Stage 2 and 3 may use angry eyes (slanted dark slits), as drawn.

## 4. How Claude Code should work (quality over speed)
0. **Read the family spec in `docs/art/specs/` first** (exact box numbers made from the sheet). Build from the numbers, then compare screenshots with the sheet. `specs/README.md` explains the method. Only Rain has a spec so far.
1. One family, one effect, or one animation per session. `/clear` between them.
2. Before building, write 3 to 5 lines in `docs/art/NOTES.md`: what you will build, the boxes or layers, and what you will cut.
3. Build, then take 2 to 3 screenshots from the same angle as the reference and list what differs.
4. Fix, repeat at most 3 times. If it still does not match, stop and tell Reaksa what is wrong.
5. `npm test`, commit, push. Update `docs/art/PROGRESS.md`.
6. Never say "done" for how something looks without a screenshot. Say "untested" for anything not seen in Studio.

### Suggested order of sessions
1. **VFX textures:** cut Phase 1 into textures. Tell Reaksa what to upload. Build the shared particle helper that uses them.
2. **Eggs:** rebuild the 12 egg models from `eggs-all-12.jpg`.
3. **Hatch:** crack stages, shell shards, the 6 beats, and the rarity bursts (3 timed screenshots).
4. **Bases:** bigger island, tall name sign, tiers (also fixes the small base and the low name tag).
5. **Pet families**, one per session, in this order: Rain, Snow, Sun, Thunder, Hail, Fog, Tornado, Wind, Eclipse.
6. **Pet motion:** follow movement per body shape (spring, bob, lean, squash).
7. **Faces:** after the face redo arrives.
8. **Event skies:** Aurora Night first (layers, not one slab), then the other events.
9. **Rarity auras and name tags.**
10. **Aurora, Rainbow and Cosmic families** when their new sheets are in.

## 5. Round 2: what is still to make in ChatGPT
Use the STYLE LOCK from `CHATGPT-PROMPTS.md` first. Upload `phase-4/rain-family.jpg` as the layout reference for every family sheet. For all family sheets add: "No text, no labels, no colour swatches."

**A1. Aurora family (redo)** (family template from `CHATGPT-PROMPTS.md`, Phase 4)
> Use exactly the layout and style of the uploaded Rain sheet for the Aurora family. No text, no labels, no swatches. Colours: main #8CF5D7, shade #AA78FA. Pets: Aurora Wisp (floating cube with hanging ribbons of light), Aurora Stag (four legs, tall block antlers), Northern Spirit (floating, a tall veil of vertical light). Silhouettes must be clearly different from a fox or a pup: no pointed ears and no big fluffy tail.

**A2. Rainbow family (redo)**
> Use exactly the layout and style of the uploaded Rain sheet for the Rainbow family. No text, no labels, no swatches. Pastel stripes with pink #FF78C8. Pets: Rainbow Cube (cube with rainbow stripes), Prism Pup (four legs, prism wings), Rainbow Phoenix (bird, striped tail fan). Do not draw a fox or a hound. Halos are square rings. Wings are 2 to 3 slabs.

**A3. Cosmic family (new)**
> Use exactly the layout and style of the uploaded Rain sheet for the Cosmic family. No text, no labels, no swatches. Colours: deep violet with star specks and a pale ring. Pets: Star Speck (floating tiny cube with an orbiting ring), Orbit Ray (long flat manta body, star spots), Cosmic Kraken (floating, block tentacles, planet ring). Rings are square rings made of slabs.

**B. Faces (redo)**
> Upload the Raindrop Sprite face from the Rain sheet as the style reference. Make ONE sheet, 4 by 4 grid, 16 equal square cells. Each cell is ONLY the face drawn on a flat white square, with no head, no ears, no fur and no outline. Style: simple dark rectangle eyes, a small mouth, pink cheek boxes, drawn in big square pixels. Expressions: neutral, happy, blink (line eyes), sleepy, surprised, excited (star eyes), shy, proud, sad, sleeping, laughing, wink, determined (slanted slits), dizzy, love hearts, sparkle eyes. No text.
Then: `Same sheet on a pure black background with only the features in white.`

**C. Thunderstorm mood**
> Using the same gameplay screenshot as the other mood images, repaint only the sky and effects for a Thunderstorm: dark violet cloud mass over the field, rain streaks, one yellow lightning bolt, wet shine on the grass. Keep the island layout. Blocky pixel effects. No text.

**D. Tall name sign**
> Redraw the player island from the uploaded island image with the name sign changed: two tall wooden posts, about three times taller than the current board, with a large blank board at the top and a glowing frame, so it can be read from the other islands. Keep everything else the same. No text.

**E. Name tag frames**
> One image, 7 panels in a row, no text: blocky name tag frames (blank) for the 7 rarities: plain white, green, blue, purple, gold, pink and gold, and a rainbow-shifting frame. Square blocky corners.

**F. Optional: measurements** (any family sheet, in the same chat)
> Draw front, side and top views of each pet large, to the same scale, on a grid where 1 square = 1 stud.
