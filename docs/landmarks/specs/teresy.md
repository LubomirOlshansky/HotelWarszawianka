# Kościół św. Teresy od Dzieciątka Jezus (Powiśle parish church, Tamka 4A): spec

Site key `teresy` in `game/scripts/landmarks/churches.gd` (`_find_teresy`, `_build_teresy`). First written
2026-11-01 with no photo, rebuilt 2026-11-13 from F's photos (a corner view from Tamka, a
visualisation of Flisac with the church beside it), **remeasured 2026-12-22** on the 3D view and the
GUGiK 2018 roofs for the still reel (F's frame 9818): it is a basilica with lower aisles, 6 m higher
than built, its roofs pale green copper, and it has an octagonal chapel but no tall spire. The
outline "Parafia Świętej Teresy od Dzieciątka Jezus" in `centrum.json` gives the footprint. Photos
are reference only, never in the repo. Still open *(photo check)*: the side door's place.

## 1. Identity

1. **A tall cream basilica**: a plain high nave between two lower aisles, all under pale green copper.
2. **An octagonal chapel** at the river end, a band of windows under its copper cap.
3. Tall round-headed windows along the aisles; a round window over a big arched porch on Tamka.

## 2. Massing

3D check: refs/bank/3dtiles/bank_top.png 2026-12-22

Frame: origin (369.93, -579.04) (the outline's centre), u along the nave (axis (0.643, 0.766)), +v
to the right, away from the river. Heights over the lowest ground under the building.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nave | one outline, h 14.0 | 14 m wide, eave 21 to 23 m, ridge 25 m (GUGiK) | fixed: 13.7 m wide, eave 21.4, ridge 25.2 m |
| Aisles | in the outline | lean-to roofs to 19 m (GUGiK) | fixed: eave 15.0, top 18.2 m |
| Chapel | an octagonal bump | an octagon, capped, with a finial | fixed: r 4.4 m, eave 12.8, cap 17.6, finial 20 m |
| Parish house | in the outline | a flat-roofed block, 17 m (GUGiK) | fixed: 16.0 m |
| Stair tower and spire | none | none | fixed: removed (the 2026-11-13 model's guess) |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Tamka front | south-east | 315 | refs/flis/street/map_184504610662065.jpg | yes | the gable over the arched porch, cream plaster |
| River side | north-east | 225 | refs/wk43/street/map_2157158424813984.jpg | yes | the aisle's tall round-headed windows |
| Choir | north-west | 135 | refs/flis/street/map_2157158424813984.jpg | no | seen only at an angle; its three tall arched windows are from the 3D view |
| Parish side | south-west | 45 | refs/flis/street/map_184504610662065.jpg | no | seen only at an angle; the aisle's windows beside the parish house are from the 3D view |

Plinth in a darker trim, cream plaster above. Aisle windows 1.9 x 8 m from 4.4 m up, in a pale frame,
dark lattice glass, a plain panel under each sill. Front: the porch (6.8 m wide, round head, a dark
recess with a brown door, three steps), a round window (r 1.65 m in a trim ring) at 17.4 m, corner
piers, a gilt cross on the gable. A small brown side door with a hood by the front corner.

## 4. Roof

Pale green copper `#8fb08c` on the nave, the aisles and the chapel, gutters `#7fa487`; the parish
house flat and grey.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Plaster | #e4dbb8, lower blocks #dfd5b6 | M_STONE, M_MONUMENT (house) |
| Trim, frames, piers, steps | #efe8cf | M_STONE |
| Roof | #8fb08c | M_STONE |
| Gutters, finial | #7fa487 | M_STONE |
| Window glass, porch recess, round window | #343a40 | M_PANE (lit by chance at night) |
| Door | #5b3626 | M_STONE |
| Crosses | #c9a24a | M_STONE |

No new material or draw call.

## 6. Ground

Car stopped by the church, the parish house and the chapel (three rings).

## 7. Night and hours

Night check: no night photo (none found with an open licence), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | no light of its own is known | none | none | none: no night photo, the panes are lit by chance |

By day and in rain: the copper is the brightest roof in the block; the cream walls darken in rain.

## 8. Detail level and budget

L2, triangle budget 1100 (measured 810)

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| aisles | box, plinth, gutter | 31.6 x 21.9 x 15 m | u 5.9, v 3.25 | M_STONE | 1 |
| aisle roofs | two seamed pitches | 3.2 m rise | either side of the nave | M_STONE | 1 |
| nave | box and gable | 31.7 x 13.7 m, 25.2 m | v 3.05 | M_STONE | 1 |
| chapel | octagon, cap, finial | r 4.4 m, 20 m | u -9.3, v -9 | M_STONE, M_PANE | 2 |
| aisle windows | 7 arched panes with frame and bars | 1.9 x 8 m | both aisles | M_PANE | 3 |
| choir windows | 3 arched panes | 1.7 x 10 m | u -9.95 | M_PANE | 3 |
| porch, round window, door | arches, discs, steps | 6.8 m wide | u 22, v 3.05 | M_PANE, M_STONE | 3 |
| parish house | box | 15.1 x 14.8 x 16 m | u -3.25, v 21.6 | M_MONUMENT | 1 |
