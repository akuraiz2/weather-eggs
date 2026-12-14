# Rain family spec
Sheet: `docs/art/phase-4/rain-family.jpg`. Pets: stage 1 Raindrop Sprite (id `Rain`), stage 2 Rain Grove (`Rain#2`), stage 3 Storm Whale (`Rain#3`). Status: untested in Studio.

## Colours
| Name | Hex | Use |
|---|---|---|
| main | #8CA7C9 | body (from Config) |
| light | #A9C0E2 | caps, tops |
| dark | #5E789E | feet, legs, ears, nubs (from Config shade) |
| navy | #3E5B8C | whale body |
| cream | #E8EDF5 | whale belly |
| plate | #EEF2FA | face plate |
| ink | #1B2640 | eyes, mouth |
| pink | #F4A0B8 | cheeks |
| gem | #7CC4FF | crystal (egg accent) |
| gemlight | #D6F0FF | crystal tip, shine |
| cloud | #F4F6FB | clouds, halo |
| glow | #6EC6FF | legs, drips (neon) |

## Face (same on all three; shown for stage 1, front z = -1.5)
| Part | Size | Position | Colour |
|---|---|---|---|
| FacePlate | 2.3, 1.7, 0.2 | 0, 0.2, -1.55 | plate |
| Eye x2 | 0.45, 0.8, 0.15 | ±0.65, 0.35, -1.68 | ink |
| EyeShine x2 | 0.18, 0.18, 0.1 | ±0.58, 0.62, -1.78 | white |
| Mouth centre | 0.5, 0.14, 0.12 | 0, -0.15, -1.68 | ink |
| Mouth ends x2 | 0.14, 0.14, 0.12 | ±0.32, -0.05, -1.68 | ink |
| Cheek x2 | 0.45, 0.35, 0.12 | ±1.0, -0.05, -1.68 | pink |
Smile = low centre bar, ends raised. For stage 2 move the same layout to the head front (z = -3.2) and scale by 0.85.

## Stage 1: Raindrop Sprite (budget 14, now 9)
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.2, 2.6, 3.0 | 0, 0, 0 | | main |
| Cap | 2.8, 0.35, 2.6 | 0, 1.45, 0 | | light |
| Nub x2 (side blocks, like arms) | 0.8, 1.3, 1.1 | ±2.0, -0.2, 0.1 | | dark |
| Foot x2 | 1.0, 0.7, 1.2 | ±0.9, -1.45, -0.2 | | dark |
| GemCore | 0.9, 1.5, 0.9 | 0, 2.35, 0 | 0,45,0 | gem |
| GemTip | 0.5, 0.5, 0.5 | 0, 3.35, 0 | 0,45,0 | gemlight |
| GemShine | 0.25, 0.7, 0.1 | -0.2, 2.5, -0.47 | | white, neon |
Look: a friendly cube, big white face plate, crystal on top that bobs 0.15 studs and glows.

## Stage 2: Rain Grove (budget 24, now 23)
Four-legged. Floppy ears. A small cloud on the back drips glowing rain.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.4, 1.9, 3.6 | 0, 0.15, 0.3 | | main |
| Head | 2.6, 2.2, 2.2 | 0, 1.0, -2.1 | | main |
| Ear x2 (hang down) | 0.5, 1.5, 1.0 | ±1.55, 1.0, -2.1 | 0,0,∓10 | dark |
| LegTop x4 | 0.9, 0.8, 0.9 | ±1.15, -0.4, -0.9 and ±1.15, -0.4, 1.4 | | dark |
| LegGlow x4 | 0.9, 1.0, 0.9 | same x,z as LegTop, y -1.3 | | glow, neon |
| Tail | 0.5, 0.5, 1.0 | 0, 0.5, 2.4 | 25,0,0 | dark |
| CloudBase | 3.6, 0.55, 2.8 | 0, 1.45, 0.7 | | cloud |
| CloudMid | 2.6, 0.5, 2.0 | 0, 2.15, 0.6 | | cloud |
| CloudTop | 1.4, 0.4, 1.0 | -0.3, 2.6, 0.5 | | cloud |
| Drip x4 | 0.22, 1.2, 0.22 | ±1.95, 0.6, -0.2 and ±1.95, 0.6, 1.6 | | glow, neon |
| GemCore | 0.8, 1.3, 0.8 | 0, 2.8, -2.1 | 0,45,0 | gem |
| GemTip | 0.4, 0.4, 0.4 | 0, 3.5, -2.1 | 0,45,0 | gemlight |
| GemShine | 0.2, 0.6, 0.1 | -0.15, 2.9, -2.45 | | white, neon |
Face: on the head front, z = -3.2 (plate at z -3.25). Same layout as the face table, scaled 0.85, centred at y 1.0.
Look: legs are dark on top and glowing blue on the bottom half. Cloud has 3 steps. Drips fall past the sides of the body and respawn (animated by the effect, not a model change).

## Stage 3: Storm Whale (budget 28, now 26)
Floating whale, nose at -Z, tail at +Z. Four glowing rain legs hold it up. Halo ring and crystal above, cloud on the back.
| Part | Size | Position | Rot | Colour |
|---|---|---|---|---|
| Body (root) | 3.4, 3.0, 6.5 | 0, 1.5, 0.3 | | navy |
| Belly | 3.0, 0.9, 5.6 | 0, 0.4, -0.3 | | cream |
| Snout | 2.8, 2.4, 1.2 | 0, 1.3, -3.4 | | navy |
| TailA | 2.0, 2.0, 1.6 | 0, 2.3, 4.2 | | navy |
| TailB | 1.4, 1.4, 1.4 | 0, 3.0, 5.4 | | navy |
| Fluke | 3.6, 0.4, 1.5 | 0, 3.9, 6.0 | | dark |
| Flipper x2 | 0.4, 0.5, 2.2 | ±2.0, 0.7, -0.9 | 0,0,±25 | light |
| Leg x4 | 0.55, 1.8, 0.55 | ±1.0, -0.9, -1.4 and ±1.0, -0.9, 2.0 | | glow, neon |
| CloudBase | 3.0, 0.6, 3.2 | 0, 3.3, 0.8 | | cloud |
| CloudMid | 2.2, 0.5, 2.2 | 0, 3.85, 0.7 | | cloud |
| CloudTop | 1.3, 0.4, 1.3 | 0.2, 4.3, 0.6 | | cloud |
| Drip x4 | 0.22, 1.4, 0.22 | ±1.9, 2.4, 0.4 and ±1.9, 2.4, 1.6 | | glow, neon |
| HaloFront / HaloBack | 4.2, 0.35, 0.6 | 0, 5.6, 0.3 ∓ 1.8 | | cloud |
| HaloLeft / HaloRight | 0.6, 0.35, 3.0 | ±1.8, 5.6, 0.3 | | cloud |
| GemCore | 0.8, 1.4, 0.8 | 0, 5.9, 0.3 | 0,45,0 | gem, neon |
| GemTip | 0.4, 0.4, 0.4 | 0, 6.8, 0.3 | 0,45,0 | gemlight |
| GemShine | 0.2, 0.7, 0.1 | -0.15, 6.0, -0.07 | | white, neon |
Face (no plate): Eye x2 0.5, 0.6, 0.15 ink at (±0.95, 1.8, -4.05); EyeShine x2 0.2 at (±0.85, 2.0, -4.15) white; Cheek x2 0.5, 0.4, 0.12 pink at (±1.25, 1.2, -4.05); Mouth 0.9, 0.12, 0.12 ink at (0, 1.0, -4.05).
Look: dark navy whale, cream belly, pale blue flippers, tail that steps up. Halo hovers and turns slowly; gem bobs.

## Effects tied to this family (separate sessions, not models)
- Puddle under each pet: 5 to 7 flat boxes (height 0.15), glow colour, 60% see-through, slowly shift.
- Rain streaks around stage 2 and 3: thin vertical bars (0.15 x 1.0), fall and respawn every 1.2 s.
- Stage 3 halo: spins 15 deg/s.

## Check after building
Studio screenshots must show: plate and cheeks readable from 20 studs; crystal clearly a gem (kite shape, not a cube); stage 2 legs clearly two-tone; whale clearly a whale from the side (rising tail, flipper, belly). Anything missing: fix the numbers first.
