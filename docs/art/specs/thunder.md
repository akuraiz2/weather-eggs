# Thunder family spec
Sheet: `docs/art/phase-4/thunder-family.jpg`. Pets: Thunder Bit (`Thunder`), Volt Hound (`Thunder#2`), Thunder Titan (`Thunder#3`). Status: untested in Studio.
Face: same layout as `rain.md`, plate #F4F0FA.

## Colours
| Name | Hex | Use |
|---|---|---|
| main | #6A4BA8 | body (Config) |
| dark | #442F75 | legs, side nubs, armour back (Config shade) |
| light | #8A6BC8 | tops, armour front |
| bolt | #FFD83A | bolts, foot bands (neon for bolts) |
| boltlight | #FFF09A | bolt highlight |
| fur | #ECE4F7 | chest fluff |

## How to build a bolt (used everywhere)
A bolt is 3 boxes in a Z: Upper bar (w 0.45, h 1.0) tilted 20°, a short Step bar (0.8 × 0.35) going sideways, Lower bar (0.45 × 1.0) tilted 20°, offset sideways by the step. Depth 0.35. All `bolt`, neon. Scale the whole bolt with `k`.

## Stage 1: Thunder Bit (budget 14, now 13)
Purple cube, side nubs, two bolts on top like antennae.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.0, 2.6, 3.0 | 0, 0, 0 | | main |
| Cap | 2.6, 0.3, 2.6 | 0, 1.45, 0 | | light |
| Nub x2 | 0.7, 1.1, 1.0 | ±1.85, -0.1, 0 | | dark |
| Foot x2 | 0.9, 0.6, 1.1 | ±0.85, -1.5, -0.2 | | dark |
| Bolt x2 (3 boxes each, k = 1) | | base at (±0.8, 1.6, 0.2), leaning out 15° | | bolt, neon |
Look: bolts flicker brighter every 2 to 4 s (effect).

## Stage 2: Volt Hound (budget 24, now 24)
Four legs, pointed ears, white chest fluff with a bolt, bolt spikes on the back, a big bolt tail.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 2.8, 1.8, 3.8 | 0, 0.1, 0.4 | | main |
| Head | 2.4, 2.2, 2.0 | 0, 1.2, -1.8 | | main |
| Ear x2 | 0.6, 1.0, 0.5 | ±0.8, 2.75, -1.8 | | main |
| EarInner x2 | 0.3, 0.6, 0.1 | ±0.8, 2.7, -2.06 | | bolt |
| Snout | 1.0, 0.6, 0.5 | 0, 0.8, -3.0 | | fur |
| ChestFluff | 2.4, 1.0, 0.6 | 0, 0.0, -1.5 | | fur |
| ChestBolt (one 3-box bolt, k 0.6) | | at (0, 0.0, -1.85) | | bolt, neon |
| BackSpike x2 | 0.4, 1.0, 0.4 | 0, 1.4, 0.0 and 0, 1.4, 1.0 | 25,0,0 | bolt |
| LegTop x4 | 0.8, 0.8, 0.8 | ±0.95, -0.6, -0.9 and ±0.95, -0.6, 1.7 | | dark |
| LegBand x4 | 0.8, 0.35, 0.8 | same x,z, y -1.62 | | bolt |
| TailBolt (one 3-box bolt, k 1.4) | | base at (0, 0.8, 2.4), leaning back 40° | | bolt, neon |
Look: from the side the tail bolt sticks up and back, taller than the ears.

## Stage 3: Thunder Titan (budget 28, now 28)
Heavy four-legged beast with armour plates, big yellow horns like a crown, bolt on the chest, bolt fins on the back.
Merge the armour from the sheet into a few big plates; keep the outline.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.6, 2.4, 4.4 | 0, 0.4, 0.5 | | main |
| Head | 2.4, 2.2, 2.0 | 0, 1.8, -1.9 | | main |
| HelmetCrest | 0.7, 0.7, 0.3 | 0, 3.1, -2.6 | 0,0,45 | bolt, neon |
| Horn per side (3 boxes: up, out, up = 6) | 0.6,1.0,0.6 at (±1.0, 3.2, -1.9); 1.0,0.5,0.6 at (±1.6, 3.7, -1.9); 0.5,1.0,0.6 at (±2.0, 4.2, -1.9) | | | bolt |
| ShoulderPlate x2 | 1.4, 1.6, 2.0 | ±2.0, 1.0, -0.8 | 0,0,±15 | dark |
| ShoulderEdge x2 | 0.3, 1.4, 1.8 | ±2.7, 0.9, -0.8 | 0,0,±15 | bolt |
| ChestPlate | 2.8, 1.4, 0.5 | 0, 0.4, -1.6 | | light |
| ChestBolt (3 boxes, k 0.8) | | at (0, 0.4, -1.9) | | bolt, neon |
| BackFin x2 | 0.4, 1.6, 1.2 | ±0.8, 2.2, 1.0 | 20,0,±10 | bolt |
| LegTop x4 | 1.1, 0.9, 1.1 | ±1.2, -0.55, -1.0 and ±1.2, -0.55, 2.0 | | dark |
| LegBand x4 → merged: use 2 colours via 1 box each? keep x4 | 1.1, 0.35, 1.1 | same x,z, y -1.62 | | bolt |
Over 28? Drop ShoulderEdge first, then one BackFin.
Look: wide and heavy, the widest pet in the family. Horns form a crown above the head; shoulders flare out.
