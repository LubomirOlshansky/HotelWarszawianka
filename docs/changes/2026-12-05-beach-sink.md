- The beaches and wild banks have no invisible wall any more: drive off the sand into the Vistula (or a park pond), the car sinks out of sight and is pulled back out a moment later, on the beach it went in from.

## Backlog
- fixed: an invisible 3 m wall stood at the foam line of every natural bank (3.2 km of beaches, 11.6 km of green banks), so the car stopped dead on the sand by Falka with nothing drawn there; check_water now fails if under half the natural banks are open, verify step `beach` drives off the Poniatówka sand with the collision on
- fixed: a tow from a wide beach with no lane within 80 m (Poniatówka) put the car 234 m away on Wał Miedzeszyński; it now comes back 8 m inland on the same beach, facing away from the water
- found: the granite boulevards, fountains and gaps under bridges keep their stone edge and wall; if F wants those open too, it is the same one-line rule in map_builder.gd _build_shore

## Decisions
- ADR-0022
