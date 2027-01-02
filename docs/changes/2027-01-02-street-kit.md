- The streets of the first drive have what real ones have: 124 poles with road signs where they really stand, 35 café terraces, bikes on the racks, parcel lockers and air conditioners on the houses.

## Evidence

- Places come from data, not from dice: signs from dated Mapillary detections (since 2018) moved to the nearest legal kerb and faced to the traffic, terraces and lockers from the map's shops, bikes from its racks, wall pieces from a survey of the built walls.
- 294 items, 21,850 triangles, at most 3,983 in one 256 m cell, 1.43 MB of mesh. They are poured into the 16 street-detail meshes that exist already: 110 draws before and after. No colliders: a car drives through them.
- Kept empty: the pavement and walls of Junior, Sawa and Wars, Marszałkowska 140, both Warszawa Śródmieście pavilions, Krucza from Hoża to the Mercure. No air conditioners on Nowy Świat, a listed street.
- Medium and up only. At Low it cost the Nothing Phone 1.4 to 1.7 ms at p95 behind the car (+0.08 without it), so Low and Blocks leave it out (`tiers.gd` `street_kit`). It is poured into the street's meshes at launch: a level changed in Settings counts from the next start. Switch: `--gfx=street_kit=0`, and `=1` brings it back at Low. Guard: verify step `streetkit` (clear walk of 1.5 m, carriageway, crossings, doors, signs that agree with one-way streets, the empty places, budgets).

## Backlog
- found: almost no downpipes (1) and house numbers (2) passed the wall survey, because windows drawn on ordinary walls come right up to the party lines; they belong into the facade shader or the front kit.
- fixed: the game's credits and CREDITS.md name Mapillary (CC BY-SA 4.0), whose detections place signs here and bins and small houses before.
- found (fresh look at the same five streets, all there before this change): the PALMA board's posts stand in the roadway and on the zebra at Rondo de Gaulle'a (-199, 220); a tab of kerb juts into Marszałkowska at (-679, 843); lane dashes run through the zebra on Aleje Jerozolimskie by (-564, 381); square parasols of one café there run into one white slab and glow at night; the corner house on Królewska glares white at night (-574, -857).
