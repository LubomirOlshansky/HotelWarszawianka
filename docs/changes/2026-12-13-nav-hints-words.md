## Backlog

- fixed: main's `architecture` step failed after #1566 (Polish literals outside sign scripts 1,126 over the 1,125 band); the nav hints row's four labels now live in `game/data/dialogue.json` group `settings`, read with the new static `Dialogue.words(group, key)` (back to 1,124)
- guard: check_settings fails if the four `settings` words are missing; the ratchet itself stays the guard against new literals
