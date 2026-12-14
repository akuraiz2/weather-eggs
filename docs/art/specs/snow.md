# Snow family spec
Sheet: `docs/art/phase-4/snow-family.jpg`. Pets: Snow Puff (`Snow`), Frost Cub (`Snow#2`), Glacier Fox (`Snow#3`). Status: untested in Studio.
Face: same parts and layout as the face table in `rain.md`. Stage 1 uses it as is. Stage 2 and 3: put it on the head front, scale 0.85.

## Colours
| Name | Hex | Use |
|---|---|---|
| main | #FFFFFF | body (Config) |
| shade | #E6F3FF | side shading, back steps |
| ice | #8FD3FF | crystals, foot tips, inner ears |
| icelight | #CDEEFF | crystal faces, tail tip |
| icedeep | #5AAEE8 | crystal core, snowflake centre (neon) |
| plate, ink, pink | as rain.md | face |

## Stage 1: Snow Puff (budget 14, now 10)
A wide white cube, side nubs, three ice crystals on top.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.6, 2.4, 3.0 | 0, -0.1, 0 | | main |
| Cap | 3.2, 0.3, 2.6 | 0, 1.25, 0 | | shade |
| Nub x2 | 0.8, 1.2, 1.1 | ±2.2, -0.3, 0 | | shade |
| Foot x2 | 1.0, 0.6, 1.2 | ±0.9, -1.5, -0.2 | | shade |
| CrystalMid | 0.9, 1.6, 0.9 | 0, 2.2, 0.1 | 0,45,0 | ice |
| CrystalMidTip | 0.5, 0.5, 0.5 | 0, 3.15, 0.1 | 0,45,0 | icelight |
| CrystalL / CrystalR | 0.7, 0.9, 0.7 | ±0.8, 1.8, 0.1 | 0,45,0 | ice |
| CrystalShine | 0.15, 0.9, 0.1 | -0.15, 2.3, -0.38 | | white, neon |
Look: chubby and wide (wider than Rain's cube). Crystals glow faintly.

## Stage 2: Frost Cub (budget 24, now 21)
Four legs, bear-cub head with round ears, snowflake badge on the chest, a short fluffy tail block.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.2, 2.0, 3.6 | 0, 0.1, 0.4 | | main |
| BodyStep (back fluff) | 2.6, 0.5, 2.8 | 0, 1.25, 0.6 | | shade |
| IceBack | 1.6, 0.3, 1.8 | 0, 1.6, 0.6 | | ice |
| Head | 2.8, 2.4, 2.2 | 0, 1.4, -1.9 | | main |
| Ear x2 | 0.8, 0.8, 0.5 | ±1.1, 2.95, -1.9 | | main |
| EarInner x2 | 0.4, 0.4, 0.1 | ±1.1, 2.9, -2.18 | | ice |
| ChestRuff | 2.6, 0.8, 0.6 | 0, 0.2, -1.6 | | shade |
| Flake centre | 0.5, 0.5, 0.15 | 0, 0.0, -1.95 | | icedeep, neon |
| Flake bars x2 | 1.1, 0.2, 0.12 / 0.2, 1.1, 0.12 | 0, 0.0, -1.98 | 0,0,45 for one pair | ice, neon |
| LegTop x4 | 0.9, 0.7, 0.9 | ±1.05, -0.65, -0.9 and ±1.05, -0.65, 1.6 | | main |
| LegTip x4 | 0.9, 0.45, 0.9 | same x,z, y -1.58 | | ice |
| Tail | 0.9, 0.9, 0.8 | 0, 0.7, 2.55 | | main |
Face on head front z = -3.0, centred y 1.3.
Look: the snowflake reads as a star of 2 crossed bars plus a centre. Legs white with ice-blue tips (not glowing).

## Stage 3: Glacier Fox (budget 28, now 27)
Four legs, tall pointed ice ears, crystal spikes along the back, a big ice tail that curves up.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.0, 2.0, 4.2 | 0, 0.2, 0.4 | | main |
| Head | 2.8, 2.2, 2.2 | 0, 1.5, -2.2 | | main |
| Snout | 1.4, 0.8, 0.6 | 0, 0.95, -3.55 | | main |
| Nose | 0.3, 0.25, 0.15 | 0, 1.25, -3.9 | | ink |
| BrowIce | 1.4, 0.3, 0.6 | 0, 2.7, -2.4 | | ice |
| EarBase x2 | 0.8, 0.9, 0.5 | ±0.9, 2.9, -2.1 | 0,0,±8 | ice |
| EarTip x2 | 0.5, 0.9, 0.4 | ±1.0, 3.7, -2.1 | 0,0,±8 | icelight |
| Collar (V ruff) | 2.6, 0.7, 0.6 | 0, 0.4, -1.75 | | shade |
| CollarPoint | 0.8, 0.6, 0.5 | 0, -0.15, -1.85 | 0,0,45 | shade |
| Gem | 0.45, 0.45, 0.15 | 0, 0.2, -2.1 | 0,0,45 | icedeep, neon |
| Spike x3 | 0.35, 1.1, 0.35 | 0, 1.7, -0.4 / 0.6 / 1.6 | 20,0,0 | ice, neon |
| LegTop x4 | 0.85, 0.8, 0.85 | ±1.0, -0.6, -1.1 and ±1.0, -0.6, 1.9 | | main |
| LegTip x4 | 0.85, 0.45, 0.85 | same x,z, y -1.58 | | ice |
| TailBase | 1.3, 1.2, 1.4 | 0, 0.9, 2.9 | | icelight |
| TailMid | 1.6, 1.6, 1.4 | 0, 1.9, 3.6 | | ice |
| TailTop | 1.3, 1.4, 0.9 | 0, 3.2, 3.8 | | main |
Face on head front z = -3.3, eyes slightly lower (y 1.55) because of the snout; mouth sits on the snout.
Look: ears are tall and the tallest point of the pet; tail is a big stepped ice plume, almost as tall as the head.
