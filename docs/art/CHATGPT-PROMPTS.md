# Weather Eggs: ChatGPT art prompts, phase by phase

For Reaksa. Paste these into ChatGPT (image mode) to make the art that Claude Code builds from.
Claude Code can't make good art from plain boxes alone, so it needs these pictures and a short spec for each effect.

## How to use (read once)
1. **One new ChatGPT chat per phase.** Paste the STYLE LOCK first, upload the reference images it lists, wait for "ready", then paste the phase prompt.
2. **One image per message.** If it makes more than one thing at once, details get weak.
3. **Fix with short replies**, for example:
   - "Rebuild it using only boxes. No curves."
   - "Remove all text and letters."
   - "Make the grid cells equal and the shapes centred with space around them."
   - "Same sheet, but 20% bigger shapes and cleaner edges."
4. **Save the images** into `docs/art/phase-N/` in the repo (GitHub Desktop → commit → push). Keep each image under about 1600 px on the long side. Name them `what-it-is.png`, for example `vfx-soft-shapes.png`.
5. **Tell Claude Code** with the line at the end of each phase. It reads the images and `NOTES.md`, builds one effect, compares with the picture, and stops after 3 rounds.
6. Do the phases in order. Phase 1 gives the biggest jump in looks for the least work.

Texture note for Claude Code: VFX textures are white shapes on pure black. It should turn brightness into alpha (alpha = max(r, g, b)) with a small script, then upload. Additive effects (glows, sparks, rays) use `LightEmission = 1`.

---

## STYLE LOCK (paste this first in every new ChatGPT chat)
Upload: `docs/next-update/Reference_Images/11_Blocky_Environment_Asset_Reference.png`, `12_Pet_Index_Concept_Set_1.png`, `13_Pet_Index_Concept_Set_2.png`, and one gameplay screenshot (`03_Expanded_Islands_Bridges_And_Event.webp`).

```
You are my art director for a Roblox game called Weather Eggs. I uploaded reference images. Look at all of them before you answer.

GAME LOOK (never break it): a polished low-fi BLOCKY simulator. Everything is built from simple boxes, slabs and wedges, like Roblox Parts. No spheres, no smooth round blobs, no realistic detail, no gradients inside models. Use flat colour per box with 2 to 3 tones for shading (light top, mid sides, darker underside). Think "clean voxel toy". Details come from extra small boxes, not from painted texture.

PALETTE: mint/teal island tops, warm wood, pale cloud blocks, blue sky. Weather accents: rain blue #2B82F6, snow ice #BFE6FF, sun gold #FFD75A with orange #FF8A00, thunder violet #8E5CFF with yellow #FFE14D, rainbow pink #FF78C8.

RULES FOR EVERY IMAGE: no text, letters, numbers, logos or watermarks unless I ask for them. One subject per image unless I ask for a sheet. Even lighting, no cast shadows on the background, crisp edges, high resolution.

Reply only with "ready" and wait for my phase prompt.
```

---

## PHASE 1: VFX textures (most important)
Three sheets of effect pictures. Claude Code turns them into particle textures.
Start a new chat, paste STYLE LOCK, then paste each prompt below one at a time.

### 1A. Soft shapes
```
Make ONE texture sheet: a 4 by 4 grid, 16 equal square cells, on a PURE BLACK background, with no grid lines. Every shape is white or light grey only (no colour), centred in its cell with empty space around it. No text.

Cells, left to right, top to bottom:
1 soft round glow (smooth falloff to black), 2 small hard dot, 3 four-point sparkle star, 4 eight-point starburst, 5 thin ring, 6 thick soft ring, 7 horizontal light streak with tapered ends, 8 vertical light ray fading at both ends, 9 small diamond, 10 plus sign with soft glow, 11 soft smoke puff, 12 fluffy cloud puff, 13 flat confetti rectangle, 14 heart, 15 coin glint (small star with a short streak), 16 radial sunburst with 12 rays.
```
Then: `Same sheet, but each cell a square 512 px, edges clean.`

### 1B. Blocky pixel shapes (matches the low-fi look)
```
Make ONE texture sheet: a 4 by 4 grid, 16 equal square cells, on a PURE BLACK background, no grid lines, no text. Every shape is white or light grey only, built from big visible square pixels (a 12 by 12 pixel look, no smoothing).

Cells: 1 pixel sparkle (plus shape), 2 pixel star, 3 pixel heart, 4 single pixel square, 5 two-by-two pixel cluster, 6 pixel ring, 7 pixel cloud puff, 8 pixel droplet, 9 pixel snowflake, 10 pixel lightning bolt, 11 pixel diamond, 12 pixel leaf, 13 pixel flame, 14 pixel crescent moon, 15 pixel coin, 16 pixel confetti piece.
```

### 1C. Weather effects
```
Make ONE texture sheet: a 4 by 4 grid, 16 equal square cells, on a PURE BLACK background, no grid lines, no text. Shapes white or light grey only, centred, with empty space around them.

Cells: 1 long thin rain streak, 2 rain splash ring seen from the side, 3 chunky snowflake, 4 cluster of snow dots, 5 ice shard, 6 jagged lightning bolt, 7 second lightning bolt with a fork, 8 electric spark burst, 9 wavy heat shimmer line, 10 sun ray (long triangle fading out), 11 wind swirl line, 12 hailstone chunk, 13 soft fog wisp, 14 tall vertical aurora ribbon (brightest in the middle, fading at the top and bottom, soft wavy edges), 15 twinkling star, 16 spiral swirl.
```

### 1D. Hatch and crack effects
```
Make ONE texture sheet: a 4 by 4 grid, 16 equal square cells, on a PURE BLACK background, no grid lines, no text. Shapes white or light grey only, centred, with empty space around them.

Cells: 1 crack lines (stage 1, few thin cracks), 2 crack lines (stage 2, more cracks), 3 crack lines (stage 3, shattered web), 4 blocky shell shard, 5 second blocky shell shard (different shape), 6 third blocky shell shard (thin), 7 fan of burst rays, 8 shockwave ring (thin, bright edge), 9 soft vertical light pillar fading at the top, 10 glowing beam of light from the bottom, 11 pop starburst with 8 points, 12 ribbon trail strip (horizontal, fading at the right end), 13 radial flash (bright centre, soft edge), 14 magic dust speckles, 15 small blocky puff, 16 swirl of sparks.
```

**Then tell Claude Code:**
> Read docs/art/phase-1/. Cut the sheets into single textures like the icon atlas, turn brightness into alpha, tell me what to upload to Roblox, and list which texture you will use for each effect.

---

## PHASE 2: Eggs
```
Make ONE sheet of 12 weather eggs, 3 rows by 4, front view, on a plain light background, no text. Each egg is built from stacked boxes that step in to make an egg-shaped silhouette (wider at the bottom). 3 tones per egg. Each egg has its own weather pattern made of boxes and one small matching accessory, and the silhouettes must be different from each other.

Eggs (do not write the names):
Rain: main #8CA7C9, shade #5E789E, droplet pattern, small cloud on top.
Snow: main #FFFFFF, shade #E6F3FF, ice crown, snowflake mark.
Fog: main #DEE2EC, shade #B0B6C8, soft cloud wisps around the base.
Sun: main #FFF7C2, shade #FFE57A, sun rays around it.
Wind: main #C8FAE1, shade #78D2AA, leaf wings and swirl mark.
Thunder: main #6A4BA8, shade #442F75, yellow lightning marks, two bolt horns.
Hail: main #DCF4FF, shade #8CBEEB, ice cube chunks stuck to it.
Tornado: main #BEC8D2, shade #78828F, spiral band, small funnel on top.
Aurora: main #8CF5D7, shade #AA78FA, vertical light ribbons.
Eclipse: dark body with a gold crescent ring around it.
Cosmic: deep blue-violet with star specks and a thin planet ring.
Rainbow: soft pastel stripes, pink accent #FF78C8.
```

### 2B. Egg cracking stages (one hero egg)
```
Using the Rain egg from the sheet, make ONE image with 5 panels in a row, same camera, same size, plain light background, no text: 1 whole, 2 first crack with a thin line of light, 3 more cracks and glowing light leaking out, 4 almost shattered with big gaps and bright light, 5 burst: shell pieces flying outward as separate boxes, bright flash in the middle.
```

**Then tell Claude Code:**
> Read docs/art/phase-2/. Rebuild the eggs in Models from the sheet (boxes, 3 tones, the pattern per weather). Add the 3 crack stages as overlays and the shell shards, and show me a screenshot of one egg.

---

## PHASE 3: Hatch storyboard and rarity bursts
```
Make ONE storyboard image: 6 panels in a row, the same camera, plain soft background, blocky style, no text. Subject: the Rain egg being hatched into the Raindrop Sprite pet.
Panel 1: egg sits still. 2: egg tilts left, small anticipation squash. 3: egg tilts right, bigger, first crack. 4: egg shaking hard, glowing cracks. 5: burst: shell box pieces flying out, ring and rays of light. 6: the pet appears with a squash-and-stretch pop, a little sparkle around it.
Draw thin arrows showing movement.
```

### 3B. Rarity bursts
```
Make ONE image, 7 panels in a row (same camera, plain dark navy background, no text). Each panel shows the moment an egg bursts open, for a different rarity, getting bigger and fancier from left to right:
1 Common: tiny soft puff, grey-white.
2 Uncommon: small green sparkles.
3 Rare: blue ring and sparkles.
4 Epic: purple burst with rays.
5 Legendary: gold pillar of light and a ring.
6 Mythical: pink and gold burst with orbiting blocks.
7 "???": rainbow-shifting burst with a dark centre, spiral of stars, wide light pillar.
Keep it blocky. Effects made of square pixels and boxes, not smooth blobs.
```

**Then tell Claude Code:**
> Read docs/art/phase-3/. Rebuild the hatch sequence from the storyboard with timings (about 2.5 s total), using the Phase 1 textures. Then one burst per rarity as in the image. Take 3 timed screenshots of one hatch.

---

## PHASE 4: Pet construction sheets (36 pets, 12 families)
Use this template once per family. Fill in {FAMILY} and the 3 lines from the table below.
Do the families in this order: Rain, Snow, Sun, Thunder, Wind, Hail, Fog, Tornado, Aurora, Eclipse, Cosmic, Rainbow.

```
Make ONE character sheet for the {FAMILY} family of blocky pets, with 3 pets (stage 1 small, stage 2 bigger and more detailed, stage 3 grand with an aura hint). Plain light background, no text.

For each pet show:
- one big hero view from the front, a little from the side,
- small orthographic views: front, side, back,
- an "exploded boxes" breakdown where each box is a different tint, with rough proportions.

Rules: built only from boxes, slabs and wedges. Body 6 to 14 boxes plus small face boxes. Flat colour with 2 to 3 tones (lighter belly, darker back). One weather feature that makes the silhouette unique. The three pets must be recognisable by outline alone if filled solid black, and must not be the same shape in a different colour. Small and cute, readable from far away, no realistic detail. The face is a flat square on the front of the head; draw simple blocky eyes and a small mouth, with rosy cheek boxes.

Pets:
{PET 1: name, body shape, feature}
{PET 2}
{PET 3}
```

| Family | Pet 1 | Pet 2 | Pet 3 |
|---|---|---|---|
| Rain | Raindrop Sprite: cube, block droplet on its head | Rain Grove: four legs, cloud on its back, rain-streak legs | Storm Whale: long body, cloud halo ring, dripping fins |
| Snow | Snow Puff: blob, crown of ice blocks | Frost Cub: four legs, round ears, snowflake chest | Glacier Fox: four legs, big tail, crystal spikes along its back |
| Sun | Sunling: cube, square halo of sun rays | Solar Ram: four legs, curled horns made of rays | Radiant Lion: four legs, huge mane of ray blocks |
| Thunder | Thunder Bit: cube, two lightning-bolt horns | Volt Hound: four legs, spiky back, bolt tail | Thunder Titan: big body, bolt horns, cracked glowing chest |
| Wind | Breeze Bud: cube, one leaf wing on top | Wind Glider: bird, wide angled wings | Sky Serpent: serpent, ribbon fins along a wavy body |
| Hail | Hail Slime: blob, ice cubes stuck all over | Hail Golem: big, squat, thick ice armour plates | Cryshorn: four legs, rhino with a crystal horn |
| Fog | Mist Mote: floating, ring of cloud around it | Haze Hare: four legs, very tall ears, cloud tail | Fogbank Tortoise: four legs, low wide shell with a cloud on top |
| Tornado | Mini Cyclone: floating, stacked spinning slabs | Cyclone Drake: four legs, small dragon with swept wings | Vortex Raptor: big, leaning raptor with a funnel tail |
| Aurora | Aurora Wisp: floating, hanging ribbons of light | Aurora Stag: four legs, tall block antlers | Northern Spirit: floating, tall veil of vertical light |
| Eclipse | Shadow Orb: floating dark cube with a gold crescent halo | Eclipse Whelp: cat body with bat wings | Eclipse Sovereign: bird, huge wings, crescent crown |
| Cosmic | Star Speck: floating tiny cube with an orbiting ring | Orbit Ray: long flat manta body, star spots | Cosmic Kraken: floating, block tentacles, planet ring |
| Rainbow | Rainbow Cube: cube, rainbow stripes | Prism Pup: four legs, prism wings | Rainbow Phoenix: bird, striped tail fan |

Colours per family (give them to ChatGPT too): Rain #8CA7C9 / #5E789E. Snow #FFFFFF / #E6F3FF. Sun #FFF7C2 / #FFE57A. Thunder #6A4BA8 / #442F75. Wind #C8FAE1 / #78D2AA. Hail #DCF4FF / #8CBEEB. Fog #DEE2EC / #B0B6C8. Tornado #BEC8D2 / #78828F. Aurora #8CF5D7 / #AA78FA. Eclipse: dark navy with gold. Cosmic: deep violet with star specks. Rainbow: pastel stripes with pink #FF78C8.

**Use the Rain sheet as the layout for every other family.** The Rain result (hero view, small front/side/back, exploded boxes, and a view in the world with its effect) is the target. Upload it to each new family chat and add: "Use exactly this layout and style for the {FAMILY} family."
Keep the box budget: stage 1 and 2 about 6 to 14 boxes, stage 3 up to about 18. Rings are 4 slabs (a square ring), clouds are 3 boxes, and glowing leg patterns are 2 thin bars, not many tiny pixels.
For measuring, add as a second message: "Now draw front, side and top views of each pet large, to the same scale, on a grid where 1 square = 1 stud."

If a pet looks weak: "Redo pet 2 only. Give it a stronger silhouette and 4 more small detail boxes."

**Then tell Claude Code (one family at a time):**
> Read docs/art/phase-4/{family}.png. Rebuild those 3 pets in PetShapes from the box breakdown (keep the box budget and the catalogue ids). Use the lighter belly and darker back tones. Screenshot the three side by side and compare with the sheet.

---

## PHASE 5: Faces
Faces as a picture on the front of the head box give the biggest "not flat" change for the least work.
```
Make ONE sheet: a 4 by 4 grid of 16 equal square cells, each a front view of a pet's head face on a flat pastel mint square, no text. Drawn in a square-pixel style (a 16 by 16 pixel look). Keep a consistent cute style: simple dark eyes with one white shine pixel, tiny mouth, rosy cheek pixels.
Expressions: 1 neutral, 2 happy, 3 blink (eyes closed), 4 sleepy, 5 surprised, 6 excited (star eyes), 7 shy, 8 proud, 9 sad, 10 sleeping, 11 laughing, 12 wink, 13 determined, 14 dizzy spiral eyes, 15 love hearts eyes, 16 sparkle eyes.
```
Then: `Same sheet again, but on a pure black background with only the face features in white (no square behind them), so I can recolour them.`

**Then tell Claude Code:**
> Read docs/art/phase-5/. Make the faces textures, put the neutral face on every pet's head front, and swap in blink, happy and sleepy at the right moments (blink every few seconds, happy when it is petted or a hatch finishes).

---

## PHASE 6: Pet motion key poses (one sheet per body shape)
Body shapes in the game: CUBE, BLOB, FLOAT, QUAD, BIRD, SERPENT, BIG, LONG. Use one sample pet per shape.
```
Make ONE animation key-pose sheet for a blocky {BODY SHAPE} pet (sample: {SAMPLE PET}), side view, plain light background, no text, blocky style. Show the poses in rows:
Row 1 Idle: 2 poses (breathe in, breathe out).
Row 2 Follow movement: 4 poses (contact, passing, contact, passing), with {MOVEMENT STYLE}.
Row 3 Start and stop: 3 poses (lean into a start, normal, settle with a small squash at a stop).
Row 4 Reactions: 3 poses (happy jump, look around, sleep).
Draw thin arrows for the movement and mark squash and stretch with small guide lines.
```
| Body shape | Sample pet | Movement style |
|---|---|---|
| CUBE | Sunling | short hops, squash on landing, stretch in the air |
| BLOB | Snow Puff | wobbly squish and slide |
| FLOAT | Aurora Wisp | gentle bob and slow spin, tail of light following behind |
| QUAD | Frost Cub | trot with a little head bob and swinging tail |
| BIRD | Wind Glider | flap, glide with wings angled, small bob |
| SERPENT | Sky Serpent | S-curve wave travelling along the body |
| BIG | Thunder Titan | heavy stomp, small body sway, ground bump each step |
| LONG | Storm Whale | slow swim glide, tail sweep |

**Then tell Claude Code:**
> Read docs/art/phase-6/{shape}.png. Rewrite pet follow movement for that body shape. Each pet chases a spot behind the player with a spring (not a tween), bobs with a sine wave scaled by speed, leans into its direction, and does the start and stop squash from the poses. Keep it on the client. Take 3 timed screenshots.

---

## PHASE 7: Event skies and the aurora
Upload `03_Expanded_Islands_Bridges_And_Event.webp` (and the newest gameplay screenshot of your game if you have one).

### 7A. Event moods (one image per event)
```
Using the uploaded gameplay screenshot as the base, keep the same island layout, bridges, camera angle and leave the HUD empty (no text). Repaint only the sky, lighting and effects for this event: {EVENT}. Keep the blocky style: effects are square pixels, boxes and flat bands, not smooth blobs. Do not hide the player or the islands.
```
Fill {EVENT} with, one at a time:
- **Calm day:** bright blue sky, a few blocky clouds, soft light.
- **Thunderstorm:** dark violet cloud mass over the field, rain streaks, a yellow lightning bolt, wet shine on the grass.
- **Snowfall:** pale sky, falling blocky snowflakes, light fog, ice-blue tint, snow dust on the islands.
- **Heatwave:** warm orange sky, rising heat shimmer lines, bright sun with square rays, golden tint.
- **Rainbow Drop:** clear sky, a big blocky rainbow arc over the field, falling sparkles and glowing drops.
- **Aurora Night:** deep navy night sky with stars, 3 to 5 large vertical aurora curtains in mint and violet, soft glow reflecting on the island tops.

### 7B. Aurora layers (so it is built from many layers, not one thin slab)
```
Make ONE image with 4 panels, each on a PURE BLACK background, no text, showing the separate layers of an aurora night sky for a blocky game:
1 Sky gradient: deep navy at the top to dark teal near the horizon.
2 Aurora ribbons: three large wavy vertical curtains in mint #8CF5D7 and violet #AA78FA, brightest in the middle, fading at the top and bottom, different heights.
3 Stars: scattered twinkling pixel stars, a few larger ones with a cross shape.
4 Ground glow: soft mint light washing over island tops and clouds.
```

**Then tell Claude Code:**
> Read docs/art/phase-7/. Rebuild Aurora Night from the layers: a sky gradient change in Lighting, 3 to 5 aurora ribbons as Beams or flat meshes with the ribbon texture that sway slowly, star particles, and a mint glow on the islands. Not one flat slab. Then do the other events one at a time from the mood images.

---

## PHASE 8: Bases (bigger island and a name sign you can read from far away)
```
Make ONE concept image of a bigger blocky player island for a floating-island pet game, 3/4 top view, plain sky background, no text. The platform is about 1.5 times wider than before, mint-green top, dark brown block underside. On it: a wooden egg nest in the middle, 8 pet stands in a neat ring (small raised blocks with coloured edges), a few trees, a lamp post at each corner, a fence with an opening at the bridge. At the front edge, a tall name sign: a wooden post with a large flat sign board on top (leave the board blank for a name), mounted high enough to be seen from the other islands, with a soft glowing frame.
```

### 8B. Island tiers (progression)
```
Make ONE image, 4 panels in a row, same camera, plain sky background, no text: the same blocky island at tier 1 (simple), tier 2 (more trees and lamps), tier 3 (flower beds, small arch), tier 4 (crystal clusters, glowing stands, banner flags). Each tier clearly fancier but still the same footprint.
```

### 8C. Name sign styles
```
Make ONE sheet of 6 blocky name sign designs, 3 by 2, front view, plain background, no text (the board is blank). Each is a wooden post with a board and a frame, in tiers from plain wood to gold with crystals. Boards are big and wide so the name can be read from far away.
```

**Then tell Claude Code:**
> Read docs/art/phase-8/. Make each player island about 1.5 times bigger (keep bridges connected and the pet stands on it), build the tall name sign from the sign designs with the name on it large and readable from far away, and show the four island tiers. Fix the stands and fences to fit. Screenshot your island from the field and from the far side.

---

## PHASE 9: Rarity looks
```
Make ONE image, 7 panels in a row, same plain navy background, no text. Each panel shows the same simple blocky pet (a plain cube pet) with the glow that marks its rarity, getting more special from left to right:
1 Common: no aura.
2 Uncommon: faint green sparkles.
3 Rare: soft blue glow and a few blue sparkles.
4 Epic: purple glow, small floating crystals.
5 Legendary: gold glow, orbiting small gold blocks.
6 Mythical: pink and gold glow, orbiting crystals, light rays behind it.
7 "???": colour-shifting glow, glitch slices, small stars orbiting.
All effects built from boxes and square pixels.
```
Then:
```
Make ONE image of 7 name tag frames for the same rarities, 7 panels in a row, no text (tags blank): plain white, green, blue, purple, gold, pink and gold, and a rainbow-shifting frame. Blocky corners.
```

**Then tell Claude Code:**
> Read docs/art/phase-9/. Rebuild the rarity auras and name tag frames from the images with the Phase 1 textures. Auras follow the Low/Medium/High effects setting. Screenshot a Rare, an Epic and a Legendary pet.

---

## Progress
| Phase | Made in ChatGPT | Saved in repo | Built by Claude Code |
|---|---|---|---|
| 1 VFX textures | | | |
| 2 Eggs | | | |
| 3 Hatch + rarity bursts | | | |
| 4 Pets (12 families) | | | |
| 5 Faces | | | |
| 6 Motion poses (8 shapes) | | | |
| 7 Event skies + aurora | | | |
| 8 Bases + name signs | | | |
| 9 Rarity looks | | | |
