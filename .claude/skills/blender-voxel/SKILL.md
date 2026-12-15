---
name: blender-voxel
description: Build Weather Eggs pets, eggs and map props as blocky/voxel meshes in Blender (bevelled boxes, one shared palette texture), render preview sheets to compare with the reference art, and export FBX for Roblox. Use for any pet, egg or prop model work, or when Reaksa says Blender, voxel, mesh or model.
---

# Blender voxel models for Weather Eggs

Style rules: if the community skill `blender-voxel-style` is installed, follow it for art direction (grid size, stepped silhouettes, small palette). This skill is the Weather Eggs pipeline (game data → Blender → renders → FBX → Roblox) and wins where they differ.

The game's box data stays the source of truth. Blender only makes it look better
(rounded edges, clean faces, one mesh instead of many Parts) and gives us
pictures to check BEFORE anything goes into Studio.

```
src/shared/PetShapes.lua --(export_pets.js)--> build/pets/<id>.json
      JSON (pets, props, voxel eggs) --(voxel_build.py)--> preview PNG + FBX + palette.png
      FBX --(Studio 3D Importer, Reaksa or Open Cloud)--> MeshParts --> Config.Meshes ids
```

## Files
| File | What |
|---|---|
| `tools/blender/export_pets.js` | Pet ids → JSON boxes with real RGB colours (same palette as `Models.pet`). |
| `tools/blender/voxel_build.py` | JSON → Blender meshes, previews, FBX. Options are at the top of the file. |
| `assets/blender/palette.json` / `.png` | ONE shared colour texture for every model. Append-only: never reorder or delete, old UVs point at their cell. |
| `assets/blender/examples/egg_voxel.json` | Example of a voxel shape (layers of text rows) plus boxes. |
| `assets/blender/props/*.json` | Map prop box lists (make this folder when the first prop is built). |
| `build/` | Output, not in git. |
| `docs/art/renders/` | Preview sheets that Reaksa should see: commit them so he can open them on his phone on GitHub. |

## Running it
Windows (Claude Code in Git Bash). Find Blender once:
```bash
ls "/c/Program Files/Blender Foundation/"      # e.g. Blender 4.5
B="/c/Program Files/Blender Foundation/Blender 4.5/blender.exe"
node tools/blender/export_pets.js Rain Rain#2 Rain#3
"$B" -b -P tools/blender/voxel_build.py -- build/pets/Rain.json build/pets/Rain_2.json build/pets/Rain_3.json --render --fbx --ref docs/art/phase-4/rain-family.jpg
```
Cloud/Linux: `pip install bpy` then `python3 tools/blender/voxel_build.py <json...> --render --fbx`.
If Blender is not installed, tell Reaksa: "Install Blender from blender.org (default folder), then tell me." Do not continue without it.

Output per model: `build/blender/<id>.png` (views: 3/4, front, side, back), `<id>-compare.png` (reference on the left) with `--ref`, `<id>.fbx`.

## JSON format
Roblox studs, +Y up, the face looks at -Z, ground at y = -1.8 for pets. Rotation in degrees, CFrame.Angles order.
```json
{ "id": "Rain#3",
  "parts":  [ { "n": "Body", "s": [3.4,3,6.5], "p": [0,1.5,0.3], "r": [0,0,0], "c": [62,91,140], "neon": false } ],
  "voxels": [ { "name": "Shell", "size": 0.5, "origin": [-1.75,0,-1.75],
                "layers": [ ["..#..", ".###."], ["....."] ],
                "colors": { "#": [135,216,255] } } ] }
```
- `parts`: bevelled boxes. Use for pets and most props.
- `voxels`: a grid. `layers` go bottom to top, each layer is rows from front (-z) to back, characters along +x, `.` = empty. Only outside faces are made, so it stays light. Use for stepped shapes (eggs, rocks, cloud blobs, island edges). No bevel.

## How objects are split (so code can animate them)
- Boxes named `Eye, EyeShine, Leg, Wing, Tail, Ear, Flipper, Fluke, Fin, Arm, Halo, Horn, Head` stay separate objects: `Leg_1`, `Leg_2`, ... (the list is `MOVING` in `voxel_build.py`).
- Every other box joins into one `Body` mesh. Static glowing boxes join into `Glow_Neon`.
- A name ending in `_Neon` means the game must set `Material = Neon` on that MeshPart.
- `--single` joins everything into one mesh (props that never move).

## Workflow (one family, one egg set or one prop group per session)
1. Read `docs/art/ART-REVIEW.md` and the family spec in `docs/art/specs/` if there is one.
2. Change the box numbers in `src/shared/PetShapes.lua` (pets) or the prop JSON. Never invent a new style: boxes and voxels only.
3. Export, build with `--render --ref <sheet>`, then **look at the compare image with the Read tool**. Write what differs (proportion, colour, missing part) in 3 to 5 lines.
4. Fix the numbers, rebuild. At most 3 rounds, then stop and tell Reaksa what is still wrong.
5. Copy the final sheet to `docs/art/renders/<name>.png`, commit, push, and tell Reaksa to look (he decides; offer A/B sheets when unsure).
6. Only after he says yes: FBX → Studio (below). `npm test` must still pass (box data is tested there).

## Getting it into Studio (untested until the first import is checked)
1. Reaksa: Studio → Home → Import 3D → pick `build/blender/<id>.fbx`. Settings: Scale unit = Stud, keep "Anchored" on. Also upload `assets/blender/palette.png` once as an Image (any change to the palette means one new upload).
2. Publish the imported model to Roblox (right-click → Save to Roblox) or keep it in `ServerStorage/Meshes/<id>` (Studio-only until saved). Write each object's MeshId and the palette TextureId into `Config.Meshes` (`Config.Meshes["Rain#3"] = { Body = "rbxassetid://...", Leg_1 = ... , texture = "rbxassetid://..." }`).
3. `Models.pet` uses meshes when `Config.Meshes[id]` exists and falls back to boxes when it doesn't. Never remove the box fallback.
4. **First import checklist** (do once, write the result into this file): the face looks at -Z, 1 Blender unit = 1 stud, object names kept, palette colours look right, `_Neon` parts glow, the pet stands on the ground like the box version. Fix the export settings in `voxel_build.py` if any fail.
5. Optional later: upload with the Open Cloud Assets API if Reaksa makes an API key (never commit the key; read it from an env var).

## Budgets
- Pets: stage 1 ≤ 2.5k triangles, stage 2 ≤ 4k, stage 3 ≤ 6k. Map props: ≤ 3k each, repeated props share one mesh.
- Lower triangles: `--bevel 0.08` or fewer boxes; voxels are already minimal.
- Max 256 palette colours. Reuse existing colours when they are close.

## Don'ts
- Don't sculpt, smooth-shade, or add spheres/cylinders. Don't use image textures other than the palette.
- Don't edit `palette.json` by hand except to append.
- Don't say a model "looks right" without opening the render. Say "untested in Studio" until it was seen in a playtest.
