- The streets of the first drive have what real ones have: 124 poles with road signs where they really stand, 35 café terraces, bikes on the racks, parcel lockers and air conditioners on the houses.

## Evidence

- Places come from data, not from dice: signs from dated Mapillary detections (since 2018) moved to the nearest legal kerb and faced to the traffic, terraces and lockers from the map's shops, bikes from its racks, wall pieces from a survey of the built walls.
- 294 items, 21,850 triangles, at most 3,983 in one 256 m cell, 1.43 MB of mesh. They are poured into the 16 street-detail meshes that exist already: 110 draws before and after. No colliders: a car drives through them.
- Kept empty: the pavement and walls of Junior, Sawa and Wars, Marszałkowska 140, both Warszawa Śródmieście pavilions, Krucza from Hoża to the Mercure. No air conditioners on Nowy Świat, a listed street.
- Drawn at every quality level, Low too, on purpose: it adds triangles, no draws, and twelve runs on the Nothing Phone at Low found no cost (p95 25.11 ms with it, 25.51 without, same GPU time). Switch: `--gfx=street_kit=0`. Guard: verify step `streetkit` (clear walk of 1.5 m, carriageway, crossings, doors, signs that agree with one-way streets, the empty places, budgets).

- Places are measured against the city as it is drawn. The baker reads `lots.json` (it moves and drops trees after `centrum.json`) and the street lamps in `lights.bin`; before that a sign stood in a tree trunk on Marszałkowska (-719, 734) and three poles touched a lamp post. Eight pieces moved by up to 6 m. `check_street_kit` now reads the trunks and posts of the built sectors and wants 0.2 m of air round every piece on the pavement: 251 pieces, 4,741 trunks and posts, nearest 0.61 m. With the old places it fails on those four.

## Backlog
- found: almost no downpipes (1) and house numbers (2) passed the wall survey, because windows drawn on ordinary walls come right up to the party lines; they belong into the facade shader or the front kit.
- fixed: the game's credits and CREDITS.md name Mapillary (CC BY-SA 4.0), whose detections place signs here and bins and small houses before.
- found (fresh look at the same five streets, all there before this change): the PALMA board's posts stand in the roadway and on the zebra at Rondo de Gaulle'a (-199, 220); a tab of kerb juts into Marszałkowska at (-679, 843); lane dashes run through the zebra on Aleje Jerozolimskie by (-564, 381); square parasols of one café there run into one white slab and glow at night; the corner house on Królewska glares white at night (-574, -857).
- found (fresh look at the moved pieces' streets, not theirs): a parked car stands in a tree trunk and the row behind it is packed tight on Aleje Jerozolimskie, seen from (-578, 357) to the east; the kerb is broken with a grey slab through the asphalt on Marszałkowska, left of (-764, 620); the museum's front and pylon are blown out white at night.
