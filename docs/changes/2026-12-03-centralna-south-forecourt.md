- The car park in front of Warszawa Centralna on Aleje Jerozolimskie no longer traps your car: its edge is a low granite kerb you can roll over, not a two-metre wall. On the station's north side, the bus islands' edges are now low grey street railings instead of tall wire fences.

## Backlog
- fixed: F's stuck spot (2026-12-03 screenshot): the station's south forecourt walled in by one 154 m hard wall (line 329), three narrow exits and a dead-end notch
- fixed: the five untagged OSM fences round the bus terminus north of the hall (lines 417-420, 516) drawn as 1.5 m chain link; now typed `rail_street` by id (object_types VERSION 5; the kerb-side one by Złote Tarasy is a type guess)
- found: the forecourt's planter boxes, bollards and taxis are not drawn yet (area pass PR A, Centralna ring)
- found: tools/street_pass.py places can now carry verdicts by id (REPLACE/REMOVE/HARD), the first step of the area pass's `--place` mode
