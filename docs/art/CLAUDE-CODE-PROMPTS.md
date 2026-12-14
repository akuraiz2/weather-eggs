# Claude Code prompts, one per session

Before each: `/clear`, `/model` = Opus 5.5, `/effort high`, Studio open, `rojo serve` running, `git pull`.
Every prompt starts with the same line (already included below).
After each: look at the screenshots yourself. If something looks wrong, say what in plain words. Max 3 fix rounds.

## 1. VFX textures
Read docs/art/ART-REVIEW.md (section 0, then sections 2 and 4). Cut the 4 sheets in docs/art/phase-1/ into separate textures: one shape per file, cut by its own outline with 8 px padding, brightness turned into alpha (subtract a floor of about 12 first), saved as 256x256 PNG in assets/vfx/. Name each file by what it is. Use the pixel sheet for sparkles and confetti. Then build one helper in src/client/Fx.lua that makes a layered effect (glow + particles + ring + light) from a short table. List the files I must upload to Roblox and where to paste the ids (Config). Don't touch gameplay. npm test, commit, push.

## 2. Eggs
Read docs/art/ART-REVIEW.md (section 0, then 2 and 4). Open docs/art/phase-2/eggs-all-12.jpg. First write a short spec for each egg in docs/art/specs/eggs.md (6 to 10 stacked slabs, the accessory as boxes, colours from Config), and stop for my OK. After my OK, rebuild the egg models in Models.lua from the spec. Screenshot all 12 eggs side by side from the same angle as the sheet, list what differs, fix. Max 3 rounds. npm test, commit, push.

## 3. Egg crack and hatch
Read docs/art/ART-REVIEW.md (section 0, then 2 and 4). Open docs/art/phase-2/egg-crack-stages-rain.jpg, docs/art/phase-3/hatch-storyboard-rain.jpg and rarity-bursts-7.jpg. Build the hatch on the client: tilt left, tilt right with crack 1, shake with glowing cracks 2 and 3, burst (4 to 5 shell shards fly, ring, rays, flash), pet pops with squash and stretch. Burst size and colour per rarity, as in the bursts sheet. Total about 2.5 s; skippable. Use the textures from session 1. Take 3 screenshots at crack, burst and pop for a Common and a Legendary hatch. Fix, max 3 rounds. npm test, commit, push.

## 4. Bases and name sign
Read docs/art/ART-REVIEW.md (section 0, then 2 and 4). Open docs/art/phase-8/island-v2.jpg, island-v4-tall-posts.jpg and island-tiers.jpg. Make each player island about 1.5x bigger (check bridges and spacing still work). Lay it out like the image: octagon, fence, 8 coloured pet stands around the nest, lamps, trees, path to the bridge. Build the gate sign from v4: thin tall posts, big board high up with a glowing frame and corner lights, the player's name on it, readable from the next island. Screenshot from above at the image's angle and from the next island. Fix, max 3 rounds. npm test, commit, push.

## 5. Pet family (one per session)
Read docs/art/ART-REVIEW.md (section 0, then 3 and 4), docs/art/specs/README.md and docs/art/specs/FAMILY.md. Open docs/art/phase-4/FAMILY-family.jpg. Build the 3 FAMILY pets exactly from the numbers. Raise the box limits in PetShapes.lua and its test if needed. Take 3 screenshots per pet from the sheet's angles (3/4 front, side, front). List what differs and fix the numbers. Max 3 rounds. Update the spec if you change numbers. npm test, commit, push.
(Replace FAMILY with rain, snow, sun, ... If the spec file does not exist yet, ask Reaksa; Claude in chat writes specs.)

## 6. Pet motion
Read docs/art/ART-REVIEW.md (section 0, then 4). Open the 8 sheets in docs/art/phase-6/ (motion only, ignore the pet looks). Rewrite pet follow and life (PetFollow, PetLife) per body shape: spring follow with hysteresis (start at 10 studs, stop at 5), idle bob, 4-frame walk done by moving the boxes (legs, wings, tail, ears), lean when starting, settle squash when stopping, happy jump on hatch or level up, look left and right when idle, sleep after 30 s idle. All on the client, 60 fps light. Record 3 short checks per body shape with screenshots (idle, walking, stopping). Fix, max 3 rounds. npm test, commit, push.

## 7. Faces
Read docs/art/ART-REVIEW.md (section 0). Open docs/art/phase-5/faces-v2-face-only.jpg. Cut the 16 faces into textures (ink to alpha, keep pink), assets/faces/. Put a face decal on each pet's face plate, keep the box eyes as fallback until ids are pasted. Switch faces by mood: happy when walking, sleeping when asleep, star eyes on hatch, heart eyes when petted, etc. List the uploads. Screenshot 4 moods. npm test, commit, push.

## 8. Event skies
Read docs/art/ART-REVIEW.md (section 0, then 4). Open docs/art/phase-7/aurora-layers.jpg and mood-aurora-night.jpg. Rebuild Aurora Night as 4 layers: sky colour (Lighting + Atmosphere), several wavy ribbons (Beams with the session 1 textures, slowly moving), stars, ground glow. Remove the old thin slabs. Screenshot and compare with the mood image. Then, one per session, do the same for mood-snowfall, mood-heatwave, mood-rainbow-drop and mood-thunderstorm. npm test, commit, push.

## 9. Rarity auras and name tags
Read docs/art/ART-REVIEW.md (section 0, then 4). Open docs/art/phase-9/rarity-auras.jpg and name-tag-frames.jpg. Give each of the 7 rarities its aura around the pet (sparkles, ring, crystals, orbiting cubes, rainbow glitch for ???), light on phones. Build the name tag above each pet with the matching frame (the rainbow frame cycles colour). Screenshot all 7 side by side. Fix, max 3 rounds. npm test, commit, push.
