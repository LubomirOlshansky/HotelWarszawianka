- Loading a new part of the city is a little smoother: the fences and hedges arrive with their walls already built.

## Backlog
- fixed: TD-26 (architecture audit PR-F): with "Łamliwe płoty" off (the default) a sector no longer builds its fences' and hedges' colliders on the main thread as it loads; the sector carries them (`SoftHard_<class>` bodies, both city paths) and going soft only turns them off. Stream soak, cloud: 1.94 → 0.03 ms a prebuilt sector, 1.96 → 0.04 ms a runtime one
- found: the phone's stream soak with TD-26 is not measured yet (device run, `--prebuilt --stream-soak=6 --stream-log`)
- found: TD-26 makes the prebuilt sectors heavier on purpose (recorded in `tools/sector_weight.json`): 4,964 → 5,304 nodes, 3,541 → 3,717 pieces, 197.1 → 197.7 MB over 112 sectors (a `SoftHard_<class>` body and its collider pieces in every sector with soft fences or hedges)
