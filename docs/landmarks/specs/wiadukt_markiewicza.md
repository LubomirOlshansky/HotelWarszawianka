# Wiadukt Markiewicza (the curved viaduct of Karowa; sites `wiadukt_markiewicza` and `szaja`)

Site key `wiadukt_markiewicza` in `game/scripts/landmarks/karowa.gd` (found by `_find_markiewicz`
from the map's Karowa pieces round the loop), with the memorial to Krzysztof "Szaya" Szaykowski as
site `szaja`. Written 2026-11-20 from F's 3 photos (the aerial of the viaduct and the loop, the
arch from the lower road, the Syrena), 39 Mapillary street photos and the 2023 orthophoto
(refs/wiadukt_markiewicza, reference only, never shipped). Built 1902-1904 to Stefan Szyller's
design (engineer Karol Sommer), sculpture by Jan Woydyga; rebuilt after 1944.

Rebuilt 2026-12-22 (F: "more exact, remodelled, with tyre marks") from the 1:1 survey widths, 12 more
street photos and one night photo (refs/karowa_outer_face) and own 3D view renders.

## 1. Identity
1. **A curved stone viaduct**: Karowa comes down the escarpment from Krakowskie Przedmieście,
   turns on the viaduct and passes **under itself** through two low arches to the lower road.
2. **Warm ochre plaster and cream stone**, dark speckled stone in the arches' corners, rusticated
   pier feet, a cornice on a row of blocks.
3. **A third arched opening** between the two passages on the outer face: a glazed gallery front with
   a reddish portal, a sand-coloured terrace and a row of parked cars before it.
4. **A carved balustrade** with scroll-topped posts, and **six obelisk lamp posts**, each with two
   lanterns hanging from black iron arms.
5. **Woydyga's Syrena** (sword raised, shield) on a tall pedestal over the inner pier, and the
   allegorical group, a tall swirl of figures and cloth, over the gallery.
6. **One wide sheet of setts** on both levels, a double white line, tyre marks on the bend (the
   Barbórka rally's last stage).

## 2. Massing
3D check: refs/wiadukt_markiewicza/3dtiles/wiadukt_markiewicza_top.png 2026-12-22

A ring sector round one centre (-336, -939): the inner face at r 29.5 m over the pit in the loop,
the outer face at r 50.4 m over the lower road, from bearing 12° to 92°. The deck falls about 1 m
from west to east (-2.5 to -3.4 m); the lower road is at about -8 m, so the faces stand 4.5-5 m.
Two radial one-way passages at bearings 37.9° and 68.3°, 11.9 m wide, crown 0.85 m under the walk.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Ring of the deck | r 29.5 to 50.4 m, 12° to 92° | the same ring, faces on the same circles | match |
| Roadway on the deck | 5.9 m | 11.2 m, survey 11.20 m | fixed (r 34.1 to 45.3, tools/karowa_road.py) |
| Two passages | 11.9 m at 37.9° and 68.3° | the same spans and bearings | match |
| Gallery opening | none | a third arch, about 9.4 m wide | fixed (half width 4.7 m, glass 0.8 m deep) |
| Cones at the east end | none | stone-clad half cones at both faces | fixed (r 4.0 and 2.8 m) |
| Pier walk in the pit | grass | a rounded paved nose | fixed (2.9 m deep) |
| Forecourt | pavement and a 6 m lane | one sheet of setts out to the far kerb | fixed (tools/karowa_road.py) |

## 3. Facade, base to top
Plinth 0.55 m; plaster wall; at each passage a foot of four deep courses with cut joints, a pilaster,
its capital and a carved garland; impost band; dark spandrels; cream archivolt ring 0.08 m proud with
a keystone; fascia, blocks every 1.15 m and a 0.5 m corona; balustrade 1.1 m (plinth, pierced panels
with three carved wheels, double-pitched rail, scroll-topped posts about every 2.9 m). The inner pier
carries a relief in a round-headed frame. An iron wall lantern at each passage's edge.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South-east | the forecourt and the lower road | 45 | refs/karowa_outer_face/street/map_1521175582293279.jpg | yes | the outer face: gallery, two passages, group, lamp posts |
| East | the lower road's bend | 90 | refs/karowa_outer_face/street/map_159382432691721.jpg | yes | the west arch from below, rusticated foot, wall lantern, blocks |
| North-west | the pit inside the loop | 225 | refs/karowa_outer_face/street/map_216494163335177.jpg | yes | the inner face: Syrena, relief, both passages, hatched wedge |
| Top | the deck | 180 | refs/karowa_outer_face/street/map_170408941629760.jpg | yes | the roadway, double line, grey setts walks, balustrade, group |

## 4. Roof
The deck is the roof: the map's road ribbon in the middle, granite kerbs on its guard lines and the
walks of small grey setts out to the balustrades.

## 5. Colour and material
| Part | Colour | Material |
| --- | --- | --- |
| Faces | #dcc08c | M_STONE, floodlit |
| Archivolts, bands, cornice, balustrade, feet | #e8d2a4 | M_STONE, floodlit |
| Spandrels | #6e625c | M_STONE, floodlit |
| Plinth | #cdb181 | M_STONE, floodlit |
| Vaults | #dfcaa6, ribs in the trim's cream | M_STONE, floodlit |
| Walks / terrace | #99958e / #cbb793 | M_STONE |
| Figures | #c8b797 | M_STONE |
| Cones | #91867a | M_STONE |
| Gallery glass / portal | #5d727b / #8c4a3c | M_PAVILION / M_STONE |
| Lantern glass | #ffe2b0 | M_LAMP (glows at night) |

No new material: the viaduct lands in the site's existing buckets.

## 6. Ground
map_builder.gd and city_barriers.gd leave the ring to this model (`Landmarks.mk_covers`): the
bake's deck slab and parapets, the tunnel portals and side walls, the deck's railings and lamps.
The guard lines along the roadway keep their colliders (drawn as kerbs). The bake's four retaining
walls at the passages' mouths are left out too (`mk_approach`, F 2026-11-21: an easier drive under
the viaduct). Colliders: the faces and the passages' sides (struct_wall), the balustrades
(guard_deck), the cones (landmark).

Both roads' widths, kerbs, paint, the hatched wedge in the pit and the forecourt come from
`tools/karowa_road.py`, which also prints the setts' lines for the ground shader (KR_LINE) and checks
that the map, this model's kerbs and the shader agree. The seven parked cars are hand-kept in
`game/data/road_objects.json` (`karowa_forecourt`). The setts are in segmental arcs; a stone under
about two pixels fades to a calm mottle. Each lane's wheel tracks are a little darker, and three soft
paired arcs of rubber lie on the deck's bend (`kr_skid`): **no photo shows the marks**, F asked for
them, and the bend is the Rajd Barbórka stage where they would be. The Royal Route's cast-iron
lanterns stand instead of the modern street lamps (map_builder KAROWA_LANTERNS), and no kerb posts
(tamka.gd BOLLARD_NONE).

## 7. Night and hours
Night check: refs/karowa_outer_face/street/map_181361440403384.jpg 2026-12-22 (the bridge washed warm yellow, the wall lanterns and the lamp posts lit)
Family: floodlit stone
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| Flood | both faces, the vaults and the balustrade | warm yellow | dusk to dawn | kit_flood(FLOOD_WARM) |
| Lobby | the gallery's glass front | warm white | dusk to dawn | M_PAVILION |
| Edges | twelve hanging lanterns on the obelisks | #ffe2b0 | dusk to dawn | M_LAMP |

By day and in rain: the plaster goes gold in the low sun from the south-west, the gallery's glass
mirrors the sky; on a wet street the setts reflect the lit face.

## 8. Detail level and budget
L3, triangle budget 10000, a named exception to 8000: the balustrade's carved wheels and the blocks of
both 40-70 m faces are most of the extra (measured 9693; 6606 before 2026-12-22; bench in the PR). The
memorial L1, budget 60 (measured 36). Shots: turntable (`tools/turntable.sh wiadukt_markiewicza`), the
facade sheet, F's reel frame, the lower road, the loop and the deck.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| faces | ring strips every 2° | 4.5-5 m high | r 29.5 and r 50.4 | M_STONE | ochre plaster |
| arches | segmental soffits | 11.9 m span | bearings 37.9° and 68.3° | M_STONE | cream archivolt, keystone |
| gallery | arch, glass, posts, portal | 9.4 m span | outer face, 53.1° | M_PAVILION, M_STONE | the third opening |
| piers | four courses, pilaster, garland, lantern | 1.6 m wide | either side of each passage | M_STONE | rusticated feet |
| vaults | radial strips with four ribs | 21 m long | the two passages | M_STONE | walks either side |
| cornice | fascia, blocks, corona | 0.5 m proud | under the balustrade | M_STONE | blocks every 1.15 m |
| deck | ring strips | 21 m wide | between the faces | M_STONE | walks, kerbs |
| balustrade | plinth, panels, wheels, rail, posts | 1.1-1.5 m | both faces | M_STONE | posts every 2.9 m |
| obelisks | pedestal, drum, shaft, crown, two lanterns | 5.3 m | two inside, four outside | M_STONE, M_LAMP | lit at night |
| syrena | pedestal, tail, body, shield, sword | 4.7 m | inner face, 53.1° | M_STONE | facing the pit |
| group | pedestal, eleven carved masses, medallions | 5.2 m | outer face, 53.1° | M_STONE | figures and cloth |
| ground | nose, terrace, two cones | 2.2-4 m | the piers' feet, the east end | M_STONE | paving, stone cones |
| szaja | granite stone, bronze plaque | 1.2 m | the loop's island | M_STONE | facing the viaduct |
