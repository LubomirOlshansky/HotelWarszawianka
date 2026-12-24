# Fabryka Norblina, the lane: area truth map

Claim: the works' lane from the gate on Żelazna to the west plaza by the food hall, centre
-2245,215, 150 m long. F, 2026-12-22: "it is modelled, but there is no life there at all, just houses
standing: find photos, add bars, people walking, tables, everything else". The buildings are
docs/landmarks/specs/norblin.md (its "Left:" list, the gate, the café tables and the stage, is this place now). Evidence (local only, never committed): 48 street panoramas of 2025
along the lane, F's night aerials, the orthophoto. Cameras, `--time=day` and `--time=night --clock=21:30`
(the `night` look alone is 01:30, after closing):
`--cams="ov:-2238,,222,45,-40,110+gate:-2192,,207,45,-40,40+sq:-2217,,214,45,-40,40+mid:-2255,,229,45,-40,44+plaza:-2300,,240,45,-40,50"`

Frame (`norblin_life.gd`): `u` metres west along the lane from the gate, `v` south across it.

## What the game drew before
White halls, trees and bare paving; one group of 30 people placed at a point inside a hall; dark blue at night.

## Truth by layer
**(b) Edges.** The gate: a white bridge with an oval NORBLIN shield between two houses, 5 m clear.
**(c) Surfaces.** Setts with rusted iron plates under the machines and narrow-gauge rails in the plaza.
**(e) Furniture**, gate to plaza (real tenants as parodies):

| u | side | what the photos show | in the game |
| --- | --- | --- | --- |
| 0-10 | north | bar with high tables, red-brown stools, flower barrels | WIŚNIA I KROPKA |
| 11-21 | north | pub, long yellow tables and benches, beige canvas | UWAGA PIANA |
| 22-33 | north | dark tables, chairs in red, teal, yellow, white | KAKTUS NA KACU |
| 34-46 | both | machine square: old machines on rail trolleys, iron plates, a stage | rolling mill, flywheel, press, stage |
| 46-68 | north | dark tables, teal pots with palms | BUZIA PEŁNA |
| 77-92 | north | rattan chairs, dark tables | HUMUS ZA ROGIEM |
| 93-106 | north | yellow and orange tables, grey chairs | OŚLI KAPEĆ |
| 0-11 | south | woven lounge under the plane tree | FOCH |
| 50-103 | south | high tables along the glass hall, a bakery | PIEKARNIA POD WALCEM |
| 104-108 | south | a small pale-blue old car full of flowers | the same |
| 118-149 | plaza | food hall: red round tables, white and red cubes with oleanders, red lamps, a silver trailer | FUD TAUN, NAPÓJ ZA NAPOJEM |

**(f) Life.** Guests from 11:00, full from 17:00, thinning after midnight, gone by 01:00 (the bars'
curve, `Crowds.bar_level`); strollers from 8:00; a duo on the stage while the bars are open.
**(g) Night.** Zigzag bulb strings under black pendants, table lights, the bars' lit names; a warm glow
on the setts and the white walls.

## Build
Place `norblin_lane.gd` (0 draw items of its own, poured into the sector's mesh), crowd sites of kind
`bar`, strollers in the guest slots, 35 pools in `game/data/garden_lights.json`. The way through, v -2.2 to
2.2, stays clear for a car. Tables and chairs are not solid, like every café garden in the city; machines,
stage, trailer, pots, gate piers and the flower car are.

The canvases reach 2.5 m out (v -5.2): from the driving camera the guests still show under them.

## The buildings (2026-12-23, `game/scripts/landmarks/norblin.gd`)
Measured by solving the camera of a daytime aerial on the crossing's markings (residuals 1 to 14 px),
then correcting the orthophoto's lean by it. OSM's outlines match the ground lines. This replaces the
massing in docs/landmarks/specs/norblin.md, which took the roof gardens for courts on the ground.

| Part | Plan (u, v) | Heights over Prosta |
| --- | --- | --- |
| Office blocks | Plater u -5..69, Galwan u 80..150, south face v -23 | base 8.5; copper 9.2 to 16.7; four floors to 31.6; set-back floor to 35.4; six finned roof blocks to 43.2 |
| Żelazna's base | u -8.8, v -20..-68 | white wall 8.7, tall dark openings at the north end |
| Roof gardens | u 20..43 and u 112..128 behind v -26 | on the 35.4 deck |
| Lane houses | u -9..33, 46..69, 76..108, v -20..-8 | eaves 7.5, ridges 10.5 to 11.3 |
| Machine hall | u 11..42, v 3..22 | eaves 7.1 and 8.6, ridge 11, lantern 13.6 |
| Rolling hall | u 51..103, v 6..20 | eaves 7.6, ridge 10.6 |
| Food hall | u 111..142, v -6..19 | two gables 10.5, terrace 7.6, glass cube 14 |
| Brick range | u 108..150, v -22..-16 | 5.7 up to 8.4 |
| Corner house | u -9..0, v 3..20 | eaves 8, gable 10.4 |

Prosta's tram bed is grass from Żelazna to Rondo Daszyńskiego (`map_builder.gd` GREEN_TRACKS).

Not measured, chosen to fit: the north faces on Łucka, the two northern roof blocks' exact plans, the
number of ground-floor openings. The mural is our own picture in the real one's colours.

## Done
See the pull request and `docs/changes/2026-12-22-norblin-life.md`.
