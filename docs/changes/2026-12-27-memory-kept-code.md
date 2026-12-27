- The game needs about 120 MB less memory on every phone.

## Backlog
- fixed: Godot kept the parse trees of 56 scripts for good (108 MB), because five groups of scripts held each other; `check_load_memory` now also fails on what the loaded scripts keep
- fixed: the terrain's heights, the lane graph's source lists and one full colour for each triangle of the small map stayed in memory beside their packed copies
- found: nothing answers a phone's memory warning yet (TD-46), and Android 17's memory limiter reads as "other" in `exit_reason.gd`

## Decisions
- ADR-0054
