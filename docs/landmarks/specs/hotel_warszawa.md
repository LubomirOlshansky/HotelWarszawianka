# Hotel Warszawa (the 1933 Prudential): spec

Site key `hotel_warszawa` in `game/scripts/landmarks/powstancow.gd` (`_find_hotel_warszawa`,
`_build_hotel_warszawa`). Written 2026-11-02 from the Mac's reference set `refs/hotel_warszawa/`
(Wikimedia Commons, 12 photos, of which 1, 2, 7 and 8 are after the 2018 restoration, plus the GUGiK
orthophoto; SOURCES.md and REPORT.md there, not in git) and the GUGiK LoD2 heights in the map pack.

## 1. Identity

Marcin Weinfeld's Prudential (1931-33), Warsaw's first skyscraper, a hotel again since 2018:

1. A **stepped stone tower**: a wide shaft, one heavy projecting cornice, then a narrower
   **two-storey crown box** with a second cornice and masts and a flag on the roof.
2. **Eight full-height pilasters** on the front with **seven columns of small deep windows**
   between them: the shaft reads as vertical stripes, no horizontal bands but the two cornices.
3. Pale **sandstone cladding** (warm cream).
4. A **low two-storey base** with a **three-opening portal** under the cut word **WARSZAWA**, a
   **copper-red door** either side.
5. **Two six-storey wings** flush with the front either side of the shaft.

## 2. Massing

3D check: refs/hotel_pack/3dtiles/hotel_pack_top.png 2026-12-22 (Google's view is from about 2017: the
tower is in scaffolding below, its shape and the back block are right)

Frame: u along the front from south to north (towards Świętokrzyska), +v out of the front (east,
onto Plac Powstańców Warszawy); origin (-770.5, -190.0), u = (-0.330, -0.944). The OSM parts give
the rectangles, LoD2 the heights (ground ~13 m), the 3D view the roofs and the walls without windows.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Shaft (OSM 3482), u -10.5..11.2, v -15.6..0 | 68 m roof over 13 m ground | One shaft to a heavy cornice, 12 storeys over the base | match: 54.2 m, cornice to 55.8 m |
| Crown (OSM 3483), u -8..9.2, v -14.4..-1.4 | 80 to 81 m | Set-back two-storey box with its own cornice | match: 66.2 m, cornice to 67.4 m |
| Front wings (11860, 11865) | 38 m | Two narrow wings flush with the front | match: 25 m |
| Back block (11855/6/8/9), u -16.1..18.8, v -54.5..-5 | 38 to 40 m | A closed block. South and west walls are blank grey fire walls | fixed: the windows on both walls are gone |
| Court (11857), u -8.6..3.2, v -47.4..-15.6 | 20 m hall | A glass roof on a diagonal grid about 4 m under the wings' roofs, a round recess at its end | fixed: glass at 21 m (was a stone-gabled ridge at 7.5 m) |
| North wing's roof, u 5.4..13.2 | flat | A curved glass roof along the wing, plant in rows by the fire wall | fixed: barrel glass roof, two rows of units |
| Portal porch, u -4.3..5.1, v 0..1.1 | none | Hidden by the 2017 building site; photos 2 and 8 | match: 5.2 m |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Plac Powstańców Warszawy | 270 | refs/hotel_warszawa/2.jpg | yes | eight pilasters, seven window columns, portal, copper doors |
| South | Warecka and the TVP house | 0 | refs/hotel_warszawa/7.jpg | yes | close stone fins and slabs of mixed cream, no window |
| North | Świętokrzyska | 180 | refs/hotel_warszawa/8.jpg | yes | close stone fins, one window column |
| West | Jasna's courts | 90 | none (no street sees it; 3D view h090) | no | the shaft over the blank back block |

- Front (east): 8 pilasters 0.6 m wide, 0.3 m proud, pitch 3.1 m, from 5 m to the cornice; 7 window
  columns x 12 rows, windows 1.4 x 1.8 m, plus the base storey's row of 1.3 x 1.6 m at 5.7 m.
- South and north: full-height stone fins with slabs of four creams between them; the north has one
  window column. Until 2026-12-22 both had six columns of windows that the tower does not have.
- String course at 8.6 m (the shaft grown 0.32 m); heavy cornice 1.6 m tall, 1.5 m out.
- Crown: 6 pilasters on the front, 5 bays x 2 rows on front and back; the sides carry the fins on.
- Front wings: one column of tall narrow windows (1.1 x 2.6 m, five stacked) 1.6 m in from the outer
  edge.
- Back block: small windows only on Świętokrzyska's side and into the court; blank to the south and west.
- Ground floor (rebuilt 2026-12-27 for a camera that comes close; Street View of April 2026 and
  Mapillary of March 2021, both in `refs/hotel_gf` and `refs/hotel_tvp`): the stone stands 0.6 m
  before the shaft, so every opening is a real recess. The porch is 9.4 m wide and 2.2 m deep, four
  stone piers, three openings (2.9 m in the middle, 2.45 m at the sides), the middle door open on the
  lit lobby, a small bronze window over each side bay. A copper niche 2.3 x 4.6 m with a glass door
  either side (u -8.4 and 9.1), plain ashlar between; until then these were windows the hotel
  doesn't have. The south wing has the copper garage gate (3.6 x 2.75 m) at the foot of the ramp,
  both wings a small square window over it, the north one a cellar window and a bronze plate.

## 4. Roof

The tower's flat roof with a lift head (4.4 x 3.6 m, 2.6 m tall), two white masts (8 m) and a
flagpole (6.5 m) with the white-and-red flag. The back block's pale membrane (#cfcbc4) behind
0.45-0.5 m parapets, the court's glass on a diagonal grid (#7f9faf, M_GLASS_ROOF), the barrel glass
roof, two rows of units with round fans along the fire wall and larger plant boxes in the west.

## 5. Colour and material

Tower stone #b9a27b (sandy in the Street View of May 2026), base and wings #dccaa6 (the photos' #e3d6bc sunlit, calmed), pilasters #ebdfc4, spandrel/course shade
#cdbd9e, all M_STONE; windows #5f7079 (M_GLASS); portal dark #3c3733; copper #a5583f; roof #55504a;
membrane #cfcbc4. Lettering WARSZAWA in warm grey (0.45, 0.43, 0.40), built strokes 0.6 m tall.

## 6. Ground

Two granite steps before the porch (the square rises half a metre from the garage to the door), a red
runner inside it, six box trees in copper tubs; three flagpoles (9 m) with white-and-red flags on the
square north of it. Car collision on the OSM outline. The red carpet, the long car and the window
cleaners' cradle are the square's place script (`game/scripts/plac_powstancow.gd`).

## Night and hours

Night check: refs/hotel_warszawa/1.jpg 2026-12-23
Family: floodlit stone
Profile: skin

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | every pilaster and side fin, shaft and crown | warm gold | all night | M_LAMP strips, 0.3 m, 0.46 m on the sides, near white at the foot, amber above, drawn only at night |
| flood | the shaft's and crown's stone | warm gold | all night | kit_flood(FLOOD_WARM) |
| crown | both cornices' lit edges | warm white | all night | M_LAMP strips |
| lobby | the porch's open door and lanterns, the two niches' glass doors | warm white | all night | M_PAVILION lit glass |

About a third of the rooms stay lit all night (`hotel_late`).

By day and in rain: the low sun turns the mixed slabs of the south side gold; the wet granite in front
of the portal mirrors the floodlit pilasters.

## 7. Detail level and budget

L3 (the start area's south, a skyline tower), 4927 triangles, budget 5200 (2026-12-27: the ground floor, +1,217 in the same mesh; 2026-12-23: the light fading up every rib; 2026-12-22: the back block's glass roofs and plant) (check_mesh_quality
BUDGET "hotel_warszawa"). No new material, node or draw call. Shots: the front from the square
(`--at=-740,-170 --yaw=125 --lift=30`), the crown (`--at=-765,-188 --yaw=140 --lift=55`), night, solo.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | prism | 21.7 x 15.6 x 54.8 m | u -10.5..11.2, v -15.6..0 | M_STONE #b9a27b | 1 stepped tower |
| pilasters | boxes | 0.6 x 0.3 x 49.2 m, 8 | front, pitch 3.1 m | M_STONE #ebdfc4 | 2 vertical stripes |
| side_fins | boxes and quads | full height, close pitch | north and south faces | M_STONE, four creams | 2 vertical stripes |
| windows | quads | 1.4 x 1.8 m | 7 x 12 front, one column north | M_GLASS #5f7079 | 2 small deep windows |
| glow_strips | quads | 0.3 m wide, 0.46 m on the sides | every pilaster and side fin | M_LAMP #ffe6bd to #c9813a | night floodlight |
| course | prism | shaft + 0.32 m, 0.45 m tall | 8.6 m | M_STONE #cdbd9e | 4 low base |
| cornice | prism | shaft + 1 m, 1.6 m tall | 54.2 m | M_STONE #ebdfc4 | 1 heavy cornice |
| crown | prism | 17.2 x 13 x 10.4 m | u -8..9.2, v -14.4..-1.4 | M_STONE #b9a27b | 1 crown box |
| crown_cornice | prism | crown + 0.8 m, 1.2 m tall | 66.2 m | M_STONE #ebdfc4, top #55504a | 1 second cornice |
| masts | beams | 0.22 m, 8 m; flagpole 0.12 m, 6.5 m | roof | M_STONE #e6e6e2 | 1 masts and flag |
| lift_head | box | 4.4 x 3.6 x 2.6 m | u 2.5, v -9 | M_STONE #cdbd9e | roof |
| wings | prisms | 6.1 x 6.4 and 6 x 5.6 m, 24 m | either side of the shaft | M_STONE #dccaa6 | 5 flush wings |
| portal | boxes + quads | 9.4 x 2.2 x 5.7 m, 3 openings, open door | u -4.35..5.05, v 0..2.2 | M_STONE #ebdfc4, lobby M_LAMP #f0b45e | 4 portal |
| letters | beams | WARSZAWA, 0.6 m | on the lintel, 4.58 m | M_STONE, warm grey | 4 lettering |
| niches | boxes + quads | 2.3 x 4.6 m, 0.6 m deep, glass door | u -8.4, 9.1 | M_STONE #a5583f, M_PAVILION | 4 copper doors |
| ashlar | quads | courses of 0.68 m, five creams | wings, between the niches, low storey | M_STONE | 4 low base |
| garage_gate | quads | 3.6 x 2.75 m | u -15.6..-12, south wing | M_STONE #a5583f, M_LAMP | 5 wings |
| tubs | boxes + frustums | 0.72 m tubs, 0.9 m box trees, 6 | steps and niches | M_STONE | ground |
| back_u | prism | 25 m, a U round the hall | u -16.1..18.8, v -54.5..-5 | M_STONE #dccaa6, roof #cfcbc4 | 2 massing |
| court_roof | quads + bars | 11.8 x 31.8 m at 21 m, barrel 7.8 x 27.2 m | the court, the north wing | M_GLASS_ROOF #7f9faf | roof |
| roof_plant | boxes | two rows of units, larger boxes | along the fire wall | M_STONE | roof |
| flagpoles | beams + quads | 9 m, flags 1.25 m | u 12.5-15.7, v 4 | M_STONE #e6e6e2 | ground |

F's look check (2026-11-03): front east confirmed, the tower reads as the hotel. Applied: one granite plinth, stone ground-floor face and string course across wings and shaft; wings to 25 m (the back U's height) under turned cornices; portal reveals and cornice slab; main and crown cornices 1.5 / 1.1 m proud over a shadow line.
