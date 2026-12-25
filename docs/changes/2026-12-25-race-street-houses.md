- The streets of the first race look like the real ones: 38 houses on Bracka, Nowogrodzka and the Krucza corners now have their own colours, windows, balconies, gables, roofs and courtyards.

## Backlog
- fixed: the KOLORKI wall stood in front of the dark tenement at Nowogrodzka 25; it is half of the car park's own face
- fixed: eight old LoD2 houses stayed drawn inside the new ones (their box centre lay in a court); `front_set.py old` finds and names them
- fixed: houses 434 (Krucza) and 436 (Bracka) were built twice once this met #2085; `aleje11_19` keeps the avenue block and the street set its two wings
- found: `offerpairs-runs` failed once in CI on dd149ff0 and passed on the re-run and in 3 local runs of the same commit; which pair failed and why is not known
- found: nine more such old houses in other street sets (dobra 1345, 2351, 9819; mirowska 3171, 7409, 7418; muranow_polin 1313; powstancow 3199, 5747): `front_set.py old --write`, then a look
- found: the two long blocks by Marszałkowska at Nowogrodzka have no balconies on their yard sides
- found: small yard sheds behind Nowy Świat 4 to 12 are still plain houses
- found: the bank block between Bracka and Aleje Jerozolimskie has a coarser window grid than the real one
- found: the block at Krucza 38/42 with the green glass corner is drawn in dark blue glass

## Evidence
`check_fronts.gd` on the set: 38 houses, 0 problems. Before and after: docs/landmarks/race_streets/before_after.jpg.
