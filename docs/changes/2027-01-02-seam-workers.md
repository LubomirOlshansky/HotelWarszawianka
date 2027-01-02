- Building the city from the map files no longer crashes now and then (a developer and CI path; phones load the saved result).

## Backlog

- fixed: exit 134 / signal 11 in `map_builder.gd _seam_gather` on CI's map checks: the TD-31 seams are made on one thread (same output; about 15 s slower on the runtime city and the bake)
