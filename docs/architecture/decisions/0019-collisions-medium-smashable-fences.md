# ADR-0019: Collisions answer Medium by default and fences are smashable

- Status: accepted
- Date: 2026-11-16
- PRs: TestFlight build 12 (F, 2026-11-16); collide presets of the city objects plan (step 6)
- Area: gameplay
- Owner: game/scripts/collide_rules.gd, game/scripts/settings.gd (`collide_default`), game/scripts/soft_things.gd
- Guards: check_settings (an old file without `collide_default` gets Medium once, then keeps the choice); the race bench marks (a collision change re-records them, decisions.md)

## Context
Walls and objects made driving stop dead; the collide presets (`--collide=`) were built behind a
flag with the old answer as default. F tried them on the phone for build 12.

## Decision
- The default answer is Medium; smashable fences are on.
- An older settings file gets both once, then keeps the player's choice.
- The car knows classes, not objects (decisions.md); a new answer comes behind a flag first.

## Consequences
- Race marks are measured with the old Medium (`mid`); a change to the default re-records them in its own PR.

## Revisit when
Playtests show players stuck on a class the preset still treats as hard.

## History
- 2026-11-16: default for build 12. 2026-12-06: written (backfilled). 2026-12-31: Medium for players is
  `mid2` (its own wall table, narrow things by how squarely they are met, a relative answer to other cars), under
  the same saved index; the Medium before it stays in DEV for a run ("Old medium", `--collide=mid`). The real-car
  race guard runs with `mid2` and holds it to Medium's finish times.
