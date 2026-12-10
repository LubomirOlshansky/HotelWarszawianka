# ADR-0007: The game clock runs 30× real time under the real Warsaw sun; stories run at real time

- Status: accepted
- Date: 2026-11-19
- PRs: the clock of 2026-11-19 (F), `hold_speed` of 2026-11-26 (story structure)
- Area: gameplay
- Owner: game/scripts/time_of_day.gd (the sun and the looks), game/scripts/game_time.gd, game/data/pacing.json `time`
- Guards: verify step `gametime` (check_game_time.gd); `nightsync` for the night globals (ADR-0008)

## Context
The day/night looks were fixed scenes picked by hand; night activities and their calls needed a
clock players could feel within one session, and promo shots needed the real light of Warsaw.

## Decision
- `speed` 30: one game day in 48 real minutes, one game hour in 2.
- The sun is computed for the game's date at 52.23 N, 21.01 E; a new game starts on this week's
  Friday at `DAY_START_HOUR` 11:00 (F, 2026-11-20; older comments still say 14:00).
- `golden` 2.5: the hour and a half round sunrise and sunset lasts 2.5 times longer than in life
  (time taken from midday and midnight).
- `hold_speed` 1: while a story chapter or questline runs, the clock runs at real time, so a
  3-minute race started at 21:00 ends at 21:03. Jobs, rides, rival races and rescues keep 30×.
- With `by_day` 1, the night friends call at any hour and saying yes jumps the clock to their opening.

## Consequences
- Anything that depends on the hour asks the clock (`tod.lit()`, `tod.is_night()`), never the OS time.
- Numbers are data in `pacing.json`; a change there is a feel change for F.

## Revisit when
Players' session length (PostHog) shows they never see a dusk, or always do.

## History
- 2026-11-19: clock speed, sun and golden hour (F).
- 2026-11-26: `hold_speed` for stories.
- 2026-12-06: written (backfilled).
