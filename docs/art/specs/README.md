# Build specs: from picture to numbers

Why this exists: Claude Code builds badly when it only "looks" at a picture. A spec gives every box as numbers (size, position, colour), read from the picture. Claude Code types the numbers in, then checks the result against the picture.

## How to use a spec (Claude Code)
1. Read the family spec and look at its sheet (path at the top of the spec).
2. Write the boxes into `src/shared/PetShapes.lua` exactly as listed. Use `Plans.CUSTOM`-style lists (absolute positions), not the old plan helpers, unless the spec says otherwise.
3. Studio playtest. Take 3 screenshots from the sheet's angles: 3/4 front, side, front. Put them next to the sheet.
4. List what differs (proportion, colour, missing part). Fix by changing the numbers, not by redesigning. Max 3 rounds, then stop and tell Reaksa.
5. Keep the spec up to date if you change a number. `npm test`, commit, push.

## Units and rules
- Studs. +Y up. Face looks at -Z, tail at +Z. Ground y = -1.8 (feet bottom). Position = box centre. Sizes are {x, y, z}.
- `r` = rotation in degrees {x,y,z}. `neon` = glowing material.
- Boxes only. Every colour name is in the table at the top of each spec.
- The face group (plate, eyes, shines, mouth, cheeks) does NOT count toward the box budget. The budget limit per stage is in each spec. Raise `MAX_BODY_PARTS` in `PetShapes.lua` and `tests/petshapes.test.lua` to match (stage 1: 14, stage 2: 24, stage 3: 28). If the phone test is slow, remove drips and glow bars first, never the silhouette.
- Eyes are named `Eye`, shines `EyeShine` (PetLife blinks them). Name the other face parts `FacePlate`, `Mouth`, `Cheek`.

## Spec status
| Family | Spec | State |
|---|---|---|
| Rain | `rain.md` | written, untested in Studio |
| Snow | `snow.md` | written, untested |
| Sun | `sun.md` | written, untested |
| Thunder | `thunder.md` | written, untested |
| Others | not written yet | after Rain passes |
