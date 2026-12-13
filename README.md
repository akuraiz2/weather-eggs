# Weather Eggs

Low-fi Roblox game: catch weather eggs in the Storm Field, carry them home, hatch them under matching clouds, steal and chase.

- Code and map live in `src/` and sync into Studio with Rojo (`rojo serve`, then Plugins > Rojo > Connect).
- The map is built by `src/server/MapBuilder.server.lua` when you press Play.
- All numbers live in `src/shared/Config.lua`.
- `npm test` syntax-checks every script and runs the logic tests (for Claude; you don't need Node).


## Next: visuals
Gameplay (Phases 0–8) is done. The game is now VFX, animation and feel focused. Read `docs/VFX-PLAN.md` before any visual work and follow its build order.
