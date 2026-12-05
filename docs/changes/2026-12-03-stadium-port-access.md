- The map now routes you all the way to the stadium gate parking, the boats on the Port Czerniakowski spit and the DeSki club on Zaruskiego, along their real access roads.

## Backlog
- fixed: PT-63 (rest), no route to the Narodowy gate, the chapter 4 / meet2 finish and the boat CAR_SPOT: the service roads that reach them (Ryszarda Siwca and the gate stub; the port road, Zaruskiego and the spit road) join the lane graph as quiet access lanes
- found: the port arm meets only Czerniakowska's northbound carriageway, which no in-map road leads to; a game-only left turn in from the southbound side (F, 2026-12-03) makes it reachable
- found: game/data/police_traps.json `graph_edge` values were already stale against main's graph
- found: a fresh OSM bake drifts a few Krucza/Marszałkowska graph edges by 1-3 m; tools/graft_graph.py now splices only the new access lanes into the committed graph
- found: check_walk (TD-31) finds 100 cells on the new access lanes, recorded in its baseline as known (F, 2026-12-04): HOLE 37 (worst 1.94 m at the port-mouth bridge's south end, where approach fill 69 carries the lane above the drawn terrain; 1.03-1.04 m on Zaruskiego beside a road fill), SAG 55, GRADE 8; for TD-31 to fix with the other fill-corridor HOLE cells

## Roadmap
- nothing to tick: PT-63 is a playtest bug-log row (docs/PLAYTEST.md), no v1.0 checklist line
