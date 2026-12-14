# Sun family spec
Sheet: `docs/art/phase-4/sun-family.jpg`. Pets: Sunling (`Sun`), Solar Ram (`Sun#2`), Radiant Lion (`Sun#3`). Status: untested in Studio.
Face: same layout as `rain.md`. On this family the face plate is barely lighter than the body: use plate #FFF8E6. Eyes ink #2A1E14.

## Colours
| Name | Hex | Use |
|---|---|---|
| main | #FFF2C9 | body (cream) |
| shade | #F5DFA0 | body sides, steps |
| gold | #FFD23F | rays, horns, mane |
| goldlight | #FFE98A | ray tops, highlights |
| orange | #FFA51F | foot tips, horn shadow, mane back |
| core | #FFF27A | sun gem (neon) |

## Stage 1: Sunling (budget 14, now 13)
Cream cube with 8 sun rays around the head like a flower.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.0, 2.6, 3.0 | 0, 0, 0 | | main |
| Foot x2 | 0.9, 0.6, 1.1 | ±0.85, -1.5, -0.2 | | orange |
| RayTop | 0.9, 1.2, 0.9 | 0, 2.0, 0.2 | | gold |
| RaySide x2 | 1.2, 0.9, 0.9 | ±2.1, 0.1, 0.2 | | gold |
| RayDiag x4 | 1.0, 0.8, 0.8 | ±1.6, 1.6, 0.2 and ±1.6, -1.3, 0.2 | 0,0,±45 | goldlight |
| RayBottomSmall | 0.6, 0.4, 0.6 | 0, -1.75, 0.6 | | gold |
| Back gem | 0.6, 0.6, 0.2 | 0, 0.3, 1.6 | 0,0,45 | core, neon |
Rays sit 0.2 behind the face so they frame it. They turn slowly (5 deg/s around Z) as an effect.

## Stage 2: Solar Ram (budget 24, now 22)
Four legs, curled gold horns, sun medallion on the chest, little tail tuft.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.0, 1.9, 3.8 | 0, 0.15, 0.4 | | main |
| BackGold | 2.2, 0.35, 2.8 | 0, 1.2, 0.6 | | gold |
| Head | 2.4, 2.2, 2.0 | 0, 1.3, -1.9 | | main |
| Ear x2 | 0.7, 0.4, 0.5 | ±1.45, 1.4, -1.8 | 0,0,∓20 | shade |
| Horn per side (x2 sides, 4 boxes each = 8) | A 0.7,1.0,0.7 at (±1.0, 2.7, -1.7); B 1.0,0.7,0.7 at (±1.6, 3.2, -1.7); C 0.7,1.0,0.7 at (±2.0, 2.6, -1.7); D 0.6,0.6,0.6 at (±1.6, 2.2, -1.7) | | | gold, D = orange |
| Medallion | 0.9, 0.9, 0.2 | 0, 0.2, -1.55 | 0,0,45 | core, neon |
| MedallionRays | 1.3, 0.3, 0.15 + 0.3, 1.3, 0.15 | 0, 0.2, -1.6 | | gold |
| LegTop x4 | 0.85, 0.75, 0.85 | ±1.0, -0.6, -0.9 and ±1.0, -0.6, 1.7 | | main |
| LegTip x4 → merged into LegTop colour bands? no: | 0.85, 0.45, 0.85 | same x,z, y -1.58 | | orange |
| Tail | 0.5, 0.5, 0.8 | 0, 0.6, 2.6 | 30,0,0 | gold |
Count note: if over 24, drop MedallionRays to one bar.
Look: horns are the silhouette. Each horn is a square spiral made of 4 boxes going up, out, down, in.

## Stage 3: Radiant Lion (budget 28, now 28)
Big mane of gold blocks around the head, gem on the forehead, crystal on the chest, a long tail ending in a sun block.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.2, 2.1, 4.2 | 0, 0.3, 0.6 | | main |
| Head | 2.4, 2.2, 2.0 | 0, 1.6, -1.9 | | main |
| ForeheadGem | 0.6, 0.6, 0.2 | 0, 2.4, -2.95 | 0,0,45 | core, neon |
| Mane ring: 10 blocks around the head, behind the face (z -1.6) | 1.0, 1.4, 0.8 each | on a circle radius 1.9 around (0, 1.6), angles 0,36,...,324; each rotated so its long side points out | | alternate gold / goldlight, back layer orange |
| ManeBack | 3.6, 3.6, 0.6 | 0, 1.6, -1.2 | | orange |
| ChestCrystal | 0.8, 1.0, 0.3 | 0, 0.1, -1.7 | 0,0,45 | core, neon |
| LegTop x4 | 0.95, 0.8, 0.95 | ±1.05, -0.55, -0.9 and ±1.05, -0.55, 2.1 | | main |
| LegTip x4 | 0.95, 0.45, 0.95 | same x,z, y -1.58 | | orange |
| TailA | 0.5, 1.6, 0.5 | 0, 1.4, 2.9 | -20,0,0 | main |
| TailSun | 0.9, 0.9, 0.9 | 0, 2.5, 3.2 | 0,0,45 | core, neon |
| TailSunRays | 1.4, 0.3, 0.3 + 0.3, 1.4, 0.3 | 0, 2.5, 3.2 | | gold |
Total is at 28: if Studio is slow on phones, cut the mane to 8 blocks.
Look: from the front the mane is a full sunburst framing the face; from the side the tail curls up with the sun block above the back.
