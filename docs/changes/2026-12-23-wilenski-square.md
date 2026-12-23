- Dworzec Wileński looks like the real one: the mall's round white corner with its glass wing, the turned clock tower over the station door and the round glass roof behind it.
- The square in front of it is alive: round granite steps, flower towers, a café terrace, a pretzel cart, a flower stall, people waiting and pigeons.
- The metro entrances at Dworzec Wileński are the long folded shards of blue glass that stand there, with glass lift houses beside them.
- Behind the Orthodox church stand the long cream block of ul. Świętych Cyryla i Metodego 4 and the parish house in its real colours, and the trees round the church are full.

## Backlog

- fixed: Galeria Wileńska was one dark shell with flat bands; site `galeria_wilenska` is rebuilt in its real tiers (6,084 triangles, budget 7,500)
- fixed: Świętych Cyryla i Metodego 4 was a generic dark red block; it is site `cyryla_metodego_4` now
- fixed: the metro entrances at Dworzec Wileński were plain railings; they wear the form `shard`, turned by the table `WILENSKI_FLIGHTS` because the streamed map carries no steps. `check_parodies.gd` holds the table against the map's own flights
- found: the metro lift houses (OSM `elevator_housing`) are hidden under the scanned roofs citywide; only the ones on this square are drawn, by the place script
- found: a camera pitch given with `--pitch` is overridden by the default driving view unless `--camview=0` is passed too
