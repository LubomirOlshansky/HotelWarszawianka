- Apteka Ujazdowska on Aleje Ujazdowskie 47 now has its real front: six stone arches, a red-brown door on granite steps, glowing white pharmacy windows and a green cross hung out over the pavement, all lit through the night.

## Backlog
- found: the bus shelter in front of the pharmacy is not modelled (real glass shelter on the pavement, green pharmacy ad panel at its left end)
- found: the pharmacy's night look comes from the daytime panorama only; a night photo would let the lit arches be checked

## Roadmap
- ticked: "Night-drive reel places: Apteka Ujazdowska"

## Pod Gigantami atlantes (same branch, 19 Dec)

- Player line: the two stone giants at the Pod Gigantami gate are now pale marble figures with raised arms holding the balcony block, and at night a warm uplight from the pavement washes them, the gate and the balcony.
- Budget: gigantami grows from 3,598 to 4,230 triangles; its budget in `check_mesh_quality.gd` goes 4000 to 4400 (figures are about 260 triangles each, existing materials only, no new lights or nodes).
- Note: the earlier line in this note that the bus shelter in front of No. 47 is not modelled was wrong; it exists already.

## Plac Trzech Krzyży boxes (same branch, 19 Dec)

- Player line: the two odd П-shaped stone boxes on the square south of St Alexander's are gone.
- Cause: two mapped U-shaped wall lines (stable ids `barrier:wall:-96:572` and `barrier:wall:-110:576`, 2 m stone) drawn as boxes; the real terrace has low stair cheeks and a grate (Street View). They are now REMOVE verdicts in `road_objects.json`; `check_object_overrides` fails if an id goes stale.
