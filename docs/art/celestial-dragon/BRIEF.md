# Celestial Dragon: hero model brief

Reference (source of truth): `reference-sheet.jpg` (Reaksa, 16 Dec). Open it before building.
Starting point already in the repo: `assets/blender/showcase/celestial_dragon.py` (v1: numpy voxel grid → outside faces only → Cycles render). Build v2 from it, don't start over.

## Reaksa's prompt (verbatim)
Create a colossal celestial dragon using a highly detailed voxel/block-building art style.
CRITICAL STYLE REQUIREMENT: The dragon must look like an elaborate voxel sculpture, NOT a smooth 3D dragon and NOT a collection of identical plain cubes. Use: multiple block sizes; rectangular voxel shapes; stair-stepped silhouettes; layered block geometry; pixel-like surface detailing; angular transitions and sharp edges; dense, carefully arranged geometry. Build the anatomy from individual blocks while maintaining recognizable dragon anatomy.
DESIGN: A gigantic heavenly dragon with four powerful legs, an elongated serpentine neck, massive layered wings, an enormous head, long horns, and an articulated segmented tail.
COLOR: Pearl white, ivory, champagne gold, luminous yellow and celestial blue.
DETAILS: layered voxel feathers; intricate gold block armor; glowing voxel eyes; block-built celestial crown; luminous chest core; floating golden halo rings; pixelated magical particles.
BLENDER: Use actual cube-based meshes and organized geometry. Do not use smooth sculpting as the primary modeling method. Use bevel modifiers sparingly. Keep the stepped voxel silhouette. Provide consistent front, back, left, right, top, bottom and three-quarter views. Each view must depict the same model. The final result should resemble an extraordinarily detailed Minecraft-inspired mythical dragon sculpture, with the visual complexity of a premium fantasy game asset.

## Build it LIVE in Reaksa's Blender (required)
Reaksa wants to watch it being built in his own Blender window, not get a picture.
- Use the Blender MCP (`mcp-for-blender`) connected to his open Blender 5.3. Build module by module in this order, so he sees each part appear: Body, Legs, Neck, Head + crown, Chest core, Wings, Tail, Armour, Halo, Particles.
- One collection per module, named objects, clean pivots. Glowing objects end in `_Neon` with emissive materials.
- After each module: take a viewport screenshot (MCP tool), compare with `reference-sheet.jpg`, fix, then say in one line what was added.
- The design follows `reference-sheet.jpg`, NOT the v1 look. v1 code (`celestial_dragon.py`) can be reused only for its helpers (voxel grid, outside-faces mesher, palette).
- Viewport: Material Preview or Rendered (EEVEE), dark celestial world colour, so he sees the glow.
- When done: save `build/blender/CelestialDragon.blend`, then render the 7 views (below).
- If the MCP is not connected: stop and give Reaksa the setup steps from GAME-MASTER.md, don't fall back to background renders.

## What v1 gets wrong vs the sheet (fix these first)
1. Head too small. The sheet's head is huge, roaring (open jaw, red mouth, white teeth), with a gold block crown and gold armour plates on the snout.
2. Neck too short and straight: make it a long S-curve.
3. Tail too short: long, segmented, with gold spikes along the top, curling at the end into a glowing tip.
4. Wings: wider and taller, white-to-gold feathers in clear stepped layers, gold arm with blue gems.
5. Gold armour everywhere the sheet has it: chest frame round the sun-orb core (with hanging gold tassels), shoulder and hip plates, leg bracers, gold claws.
6. Halo: one big gold ring behind the head plus a smaller cross/star ring. Blue crystal gems set into the armour.
7. Surface: "multiple block sizes" = bricks of 1×1, 2×1, 2×2, 3×1 on the body (stone-temple look, sheet's Block/Material Guide), not one uniform voxel.
8. Colours from the sheet's palette: white, ivory/champagne, gold, deep gold, light blue, celestial blue. Emissive: core, eyes, halo, runes, crystals.

## Modules (separate objects, clean pivots for rigging)
Head, Neck, Body, ChestCore, Leg ×4, Wing L/R, Tail segments, Halo, Ornaments. Name glowing objects with `_Neon`.

## Output
- Renders: front, back, left, right, top, bottom, 3/4 (same model, same light) → `docs/art/renders/celestial-dragon-v2-*.jpg` and one contact sheet. Dark celestial background like the sheet.
- Use `tools/blender/bloom.py` on renders for the glow.
- Stop after renders. Reaksa approves before any Roblox version.

## Roblox version (later, only after approval)
Full detail is far over Roblox's mesh triangle limit. Game version: bigger voxels, merge same-colour flat areas (greedy meshing), split into the modules above (each under the per-mesh limit), colours via the shared palette texture. Use as a boss or top-tier showcase, not a normal pet.
