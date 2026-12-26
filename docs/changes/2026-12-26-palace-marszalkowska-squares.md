- The two granite obelisks by the Palace of Culture stand at their real height, 27 metres, on stepped pedestals with bronze garlands.
- The Christmas market on Plac Defilad says what everything is: wine, bar, photo booth and info stands carry signs and roofs you can read from above.
- Złote Tarasy, the InterContinental, the Palace, the museum and the long blocks behind Domy Centrum are rebuilt from the real view.
- Złota is a real street from Zgoda to Żelazna: 56 more houses with their own shops, balconies and rooflines, and the new Chmielna Duo.

## Backlog
- fixed: F's note of 26 December, an obelisk of the wrong height and nameless boxes by the Palace
- found: the ground of the square (trees on Emilii Plater, parked cars, yards) comes with the shared map batch, `tools/marszalkowska_ground.py`
- found: running `tools/bake_monuments.py` again adds 49 pieces in the north, because `monuments.json` is older than the bigger map

## Evidence
- Obelisks measured on the 3D view: 27.29 m at (-1165.4, 32.5) and 27.28 m at (-1038.0, 377.6); `check_mesh_quality.gd` holds height and place.
- Stray boxes: a bar tent by the south obelisk was drawn as a brown hut, two old car park booths were still drawn from the map, a 2.5 m hut stood where a low granite air shaft is, and market stalls had their words only on the side away from the camera.
- Złota west: the headless count falls from 25,450 to 13,393 triangles.
- Chmielna Duo (finished May 2025) is newer than every aerial view: its size is the map's, its bay positions are a guess.
