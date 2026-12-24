## Evidence
The map batch recipe (`bake-map/batch.md`) runs `check_walk.gd` before the push: it was the one red map job of the first batch (#2033).

## Backlog
- fixed: the map batch recipe left out the walk check, so its first batch lost a CI run
