# Next update: progress

Read `START-HERE.md`, `NOTES.md`, `BLUEPRINT.md`, then this file. Step names match BLUEPRINT section 12.
"Tested" = `npm test` passed. "Studio" = checked in a Studio playtest. Anything not marked Studio is **untested in Studio**.

## Decisions (14 Dec 2026)
- No real players yet: Studio builds and tests on the normal `WeatherEggs_v1` store.
- Merge 3 → next stage, Weather Tokens, area locks for new saves: approved as recommended.
- Notifications (toasts, banners, cards, `!` dots) must be smaller on phone layouts.
- Every new action or reward gets a satisfying, calm sound.
- Monetization hand-steps for Reaksa live in `MONETIZATION.md`.

## Phase B: foundations
| Step | State | Notes |
|---|---|---|
| B1 Save v2 + migration + newer-save guard | Done, tested. Studio: untested | `SaveShape.VERSION = 2`, `SaveShape.migrate` runs before `Reconcile` in `SaveData.load`. Old saves keep everything, get both areas open and skip the guide. Saves from a newer version load read-only. Tests: `tests/migrate.test.lua` |
| B2 Pet catalogue + stage ids + rates + Index bonus | Next | |
| B3 Guard, receipt-after-save, pass re-check, remove paid luck | | |
| B4 Settings data + remote | | |
| B5 UI theme, modal manager, layout modes | | |

## Studio checks still owed
- B1: join with Reaksa's v1 save → Output shows "moved … save to version 2", coins and pets unchanged.
