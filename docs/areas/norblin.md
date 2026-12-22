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
**(b) Edges.** The gate: an arch with an oval NORBLIN shield between two houses, 5 m clear.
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

Different from the real place: canvases are shallow, so that the guests show from the camera; the
rolling hall stays lower than it is (its spec), so that the lane shows over it.

## Done
See the pull request and `docs/changes/2026-12-22-norblin-life.md`.
