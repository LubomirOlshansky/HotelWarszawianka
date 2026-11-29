## Backlog
- fixed: CI's "map (smoke and landmarks)" shard hit the 90 min job limit (#1211 88 min: a 15 min setup, then smoke 55.5 min and landmarks 15.5 min of checks; #1213 killed 15 min into landmarks). The map setup (the split and the prebuilt sectors) now runs once in its own job, `map setup`, which saves the derived files to the cache under their inputs' key. Every shard restores exactly that city (fail-on-cache-miss) and never bakes, so the shards no longer each spend 15 min baking the same city. Smoke's three long steps (`finite` 15 min, `lanedrive` 9, `drift-quest` 7) are a new group `smokelong` with a shard of its own, and landmarks has its own shard: about 25, 31 and 16 min of checks, after one setup
- found: the gate's `needs` lists `map-setup` and `map`. A failed or cancelled setup, or any failed shard of the `map` matrix (smoke, smoke long, landmarks, roads and drive, water, drape and ground, runs), fails the gate; a tier that skips the map skips both

## Roadmap
- added: "CI: one map setup per run, shards of at most ~35 min of checks"
