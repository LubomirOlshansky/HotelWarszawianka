- The full map no longer freezes the game when you open it again after switching between Polish and English.

## Backlog
- fixed: Astra bug hunt 2026-12-07 S1-3: after a language switch the map rebuilt its cards but kept the old, freed clock buttons; the next opening stopped on one before showing, with the game already paused (no map, Back did nothing). The rebuild now drops them; check_game_time switches the language and opens the map again.

## Decisions
- none: a one-line bug fix inside the map's own rebuild, no owner or pattern changes
