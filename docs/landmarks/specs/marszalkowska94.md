# Novotel Warszawa Centrum (the 1974 Forum hotel): spec

Site key `marszalkowska94` in `game/scripts/landmarks.gd` (TOWERS entry, flag `novotel`) and
`game/scripts/landmarks/skyline.gd` (`_build_novotel`, `_nv_rondo_front`, `_nv_slant_band`).
Written 2026-12-01 for PR #1264 from the code, which came from F's five photos of 2026-11-07 (by
day from the rondo, the entrance, three at night), the LoD2 heights noted in the code, and F's two
Street Views and the Google 3D view of 2026-12-01 (the podium's front and its leaning band).
Names are parodies: NOWOTEL, ACORN HOTELS.

## 1. Identity

The 1974 hotel on the corner of Marszałkowska and Rondo Dmowskiego (Al. Jerozolimskie). What makes
it read:

1. **A white tiled slab**, 55.8 x 15.6 m, its long faces in nine 6.2 m bays of paired small windows
   with a blank strip in the middle, its narrow ends blank round a projecting core bay.
2. **The name in blue neon** down each narrow end, letter over letter, and on two light boxes on the roof.
3. **A two-storey glazed podium** out to Marszałkowska with canopies, a lit fascia and a pale
   leaning band over the ground floor.
4. **The rondo entrance**: a glass vestibule under a white rounded canopy with the name on it.

## 2. Massing

| Volume | Plan | Heights above ground |
| --- | --- | --- |
| Podium | the mapped part, straightened (`NV_PODIUM_RING`) | -0.6 to 8.8 m |
| Shaft | the slab with a core bay on each narrow end (`NV_SHAFT`) | 8.8 to 92.2 m |
| Coping and roof boxes | the shaft; two light boxes, a plant room 12 x 4.4 m, a lift head | to 92.55 m; boxes to 100.6 m, plant to 96.8 m |
| Leaning band | along Marszałkowska and the rondo corner | 5.6 to 7.7 m, 0.8 m out at the top |

3D check: refs/marszalkowska94/3dtiles/marszalkowska94_top.png 2026-12-01 (the top and orbit views, F's Street Views and the Google 3D view were read on the Mac on 2026-12-01 per the build commits; this table is from tools/massing_parts.py and the code of PR #1264. game/map/lod2.bin was not present when it was written, so the LoD2 roof levels the code quotes (podium 8.8 m, shaft 92.2 m) are taken from its comments, not re-measured here).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| shaft | part at -724, 511: h 95.0 m (OSM tag only), 14 corners, 62 x 16 m, 941 m2 | a white slab with a core bay on each narrow end | differs: the map tags 95 m, the LoD2 roof is 92.2 m (31 floors of 2.95 m); built 92.2 m |
| podium | part at -736, 520: h 4.5 m (OSM tag only), 25 corners, 69 x 59 m, 3851 m2 | two glazed storeys, a pale fascia, the roof with plant boxes | differs: the map tags 4.5 m, the LoD2 roof is 8.8 m; built to 8.8 m on the straightened ring |
| podium side parts | parts at -715, 514 (h 4.5 m, 61 x 2 m), -713, 531 (h 4.5 m, 35 x 15 m), -759, 525 (h 4.5 m, 70 x 46 m), -741, 516 (h 5.5 m, 14 x 2 m), -749, 502 (h 6.5 m, 7 x 5 m) | canopies and the podium's low edges | fixed: canopies 1.3 m at 4.2 to 4.6 m and the long cream one down the east face; the rest follows the ring |
| entrance | not mapped | a vestibule under a white rounded canopy, a bowed two-step bay, the blue board and name | fixed: built from the photos (canopy 4.6 m out and 11 m wide, 3.6 to 4.25 m); heights not measured on the view |
| leaning band | not mapped | the podium's upper storey leans out along Marszałkowska and the rondo corner | fixed: three rows of pale cladding from 5.6 to 7.7 m, 0.8 m out (F's Google 3D view, 2026-12-01) |
| roof | not mapped | a plant room and two white light boxes with the name | fixed: plant 12 x 4.4 x 4.25 m, two boxes 13 m long up to 8 m over the roof |
| small parts to the north | parts at -731, 473 (h 4.5 m, 9 x 7 m), -737, 473 and -741, 474 (h 4.5 m, 3 x 1 and 5 x 1 m), -786, 488 (h 2.5 m, 3 x 1 m) | kiosks and low pieces round the rondo | not ours: neighbours' small parts and the rondo's furniture, no model here |

## 3. Facade, base to top

- **Podium**: dark glass #5b6a73 (M_GLASS) under a cream-grey fascia #d6d4cd with a lit strip; at the rondo front pale aluminium mullions #c9ced2 every 2.5 m, a transom, green-tinted shop glass #6f9a8c, backlit poster cases and an ATM; the leaning band over it in #c9cbc7 and #b9bcb8 stripes.
- **Shaft**: S_TILE white #d9dcdf, paired small windows in nine 6.2 m bays, a blank strip #dcdcdc in the middle of each long face, blank narrow ends; the top storey's blue glass band #3d6eae over the north end's three bays.
- **Entrance (east face, rondo side)**: stone pier, revolving door, cream canopy, blue board #1d3a80 with the name in white, two planters.

## 4. Roof

Flat, #6b6e70, pale coping #e9e9e6, a dark plant room #4e5357, a lift head, and one white light box over each long face with NOWOTEL (22 m wide) and ACORN HOTELS under it.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Shaft | #d9dcdf, blank #dcdcdc | M_SKIN + S_TILE / 16 |
| Podium glass | #5b6a73 | M_GLASS |
| Fascia, canopies | #d6d4cd, #e4dccb | M_STONE |
| Rondo front | #c9ced2 frames, #6f9a8c glass | M_STONE, M_PAVILION |
| Top band | #3d6eae | M_PAVILION + 0.5 |
| Names | VSIGN blue, white on the board, orange rule | neon atlas (LandmarkSigns) |

No new material: the city's building surface and the signs' MultiMesh (+0 draw calls).

## 6. Ground

The car stops at the simplified zone outline (`_collide`, 0.3 m).

## 7. Night and hours

Night check: refs/marszalkowska94/night/ (F's three night photos of 2026-11-07; file names not recorded here) 2026-11-07

Family: neon and letters, office tower

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | NOWOTEL down both narrow ends, on the two roof boxes and on the entrance board; the orange rule and ACORN HOTELS under it | blue (VSIGN_BLUE), orange rule | all night | neon atlas (`signs` in `_build_novotel`) |
| crown | the top storey's blue glass band over the north end | cool blue | all night | M_PAVILION + 0.5 lit glass |
| lobby | the podium's lit fascia strip, the entrance and the rondo shop front | warm (#f1e3c4), backlit posters | all night | M_LAMP strip, M_PAVILION |

By day and in rain: the white tile takes the low sun from the south-west; the glass podium and the
wet rondo mirror the blue name and the warm fascia.

## 8. Detail level and budget

L2, triangle budget 1050 (951 measured with the rondo front, 2026-12-01, `check_mesh_quality.gd` BUDGET).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | prism of `NV_SHAFT` | 55.8 x 15.6 m, 83.4 m tall | y 8.8..92.2 | M_SKIN S_TILE #d9dcdf | 1 slab |
| band | wall pieces | 18 m long, 1.3 m tall | north end, top - 2.85 | M_PAVILION + 0.5 #3d6eae | 2 name |
| coping | prism of the shaft grown 0.12 m | 0.65 m | roof | M_STONE #e9e9e6 | 1 slab |
| plant | boxes | 12 x 4.4 x 4.25 m and 2.6 x 2.2 x 2.85 m | roof | M_STONE #4e5357 | 2 name |
| roofbox | two boxes | 13 x 0.18 x 8.05 m | over each long face | M_STONE #eef0f1 | 2 name |
| podium | prism of `NV_PODIUM_RING` | 9.4 m tall | y -0.6..8.8 | M_GLASS #5b6a73 | 3 podium |
| fascia | prism of the ring grown 0.2 m | 1.6 m | y 7.7..9.3 | M_STONE #d6d4cd | 3 podium |
| canopies | three slabs and two side spans | 0.4 m | y 4.2..4.6 | M_STONE #e4dccb | 3 podium |
| lean | three rows of quads | 1.5 m rows, 0.8 m out | y 5.6..7.7 | M_STONE #c9cbc7 | 3 podium |
| entrance | door, two bays, canopy, board | canopy 11 m wide | east face, u 9.0 | M_STONE, M_PAVILION | 4 entrance |
| front | mullions, transom, posters | every 2.5 m | rondo face u -38.0 | M_STONE #c9ced2, M_PAVILION #6f9a8c | 3 podium |
| names | neon words | 22 m wide on the roof boxes, 6.4 m on the board | roof, ends, board | neon atlas | 2 name |
