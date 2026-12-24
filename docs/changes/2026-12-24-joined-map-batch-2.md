- Twelve more places look like themselves: Plac Krasińskich, Plac Trzech Krzyży, Rondo Radosława by Arkadia, the club at Młotek, Plac Zbawiciela, and the ground round Stadion Leguminy, the POLIN museum, Plac Zamkowy, Hala Mirowska and Zamek Ujazdowski, with their real paving, trees and full car parks.
- The big car park south of Varso is a pale old concrete slab full of cars, and the Praga bank under the Abakanowicz footbridge is a wood again.

## Backlog
- fixed: the parked rows at POLIN and on Świętokrzyska skip places beside a junction (`parked_thin`'s rule), one new tree at Torwar no longer reaches into the bridge and one at Zamek Ujazdowski no longer reaches into the footbridge
- fixed: two parked cars at Hala Mirowska stood in cars already there, three trees at Torwar stood on the car park's lanes, and four cars on Świętokrzyska stood in the lane; the plant on Arkadia's hall roof moved with the order in which the map's squares were built (`_hash01` adds the last front's corner), it is now pinned to the dome (`check_sector_order`)
- found: a stray patch of asphalt about 7 by 4 m behind the kerb of Marszałkowska at about (-985, 14), north of the Sienkiewicza crossing, beside the join of roads 960 and 7802; not traced

## Evidence
One bake and one check run for #1946, #1937, #1943, #1884, the ground passes `legia_ground.py`, `polin_ground.py`, `plac_zamkowy_ground.py`, `zbawiciela_ground.py`, `hala_mirowska_ground.py`, `ujazdowski_ground.py` and `kladka_ground.py`, `varso_lot.py` version 6 and the parked cars of `road_objects.json` `swietokrzyska_bays`; #1946, #1937, #1943, #1884 and the footbridge have their own notes.
