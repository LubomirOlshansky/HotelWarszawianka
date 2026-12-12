# Punkt widokowy: the stepped viewing plaza south-east of the Pawilon Tańca (site `punkt_widokowy`)

Written 2026-12-11 for F's reel frame (`--cam=175.3,-14.1,-972.8 --yaw=165.6 --pitch=-14.1
--size=160.7`). Sources: the Google 3D Tiles top view and eight orbits of the pavilion scene
(refs/pawilon_scene/area, reference only, never shipped), 12 street photos
(refs/punkt_widokowy/street: eight Mapillary panoramas from 2025-12-17 and 2026-08-26, four
Panoramax from 2024-08-08), OSM (`steps`, the small `park` squares, a `wall_stone` on the south-east
flight) and the 10 m grid of `terrain.json`. Before this, the bake drew the plaza as the grid's smooth
slope with OSM's narrow flights as ladders, and five kiosks stood on it.

## 1. Identity

A wide stepped plaza on the Vistula boulevard, south-east of the Pawilon Tańca. Long grey concrete
seat flights run down from the upper terrace (-14 m) to a lower plaza (-16.8 m) at the water, with a
narrow walking stair cut into them. A raised landing (-15.4 m) sits between the two levels, with a
dark railing on its plaza side and a short stair to the north-west. The whole floor is laid in
slanting stripes of dark, light and mid granite. Three tall timber ship masts with yards and rigging
stand by the river edge. White sail-shaped lamps, rust lamp poles behind the flights' tops, clusters
of granite boulders, a checker garden of concrete planter blocks by the pavilion, and small yellow
LED dots set in the paving complete it. People sit on the flights at dusk.

North-west of the plaza, along the river past the kiosk row to the Bella Wiślana (Messa) deck, run the
Patton quay steps (Bulwar gen. George'a Smitha Pattona, added 2026-12-11 from F's Google oblique): about
65 m of long concrete seat rows from the kiosk promenade (-17.1 m) down to a narrow quay at the water
(-21.9 m), six rows, a narrow walkway with a railing on its north-west half, three more rows, with a
walking stair along the plaza's north-west wall and a second one by the moored barge.

## 2. Massing

3D check: refs/pawilon_scene/area/pawilon_scene_top.png 2026-12-10

The site's frame: O (270, -1000), u along the river to the south-east (0.741, 0.671), v towards the
water (0.671, -0.741). The ground is nine SUNKEN rings in map_builder.gd (`pw_*`) plus twelve GRID_HOLD
nodes that hold the upper terrace at -13.8 to -14.4 m (the grid sagged into the plaza) and the kiosk
promenade at -17.13 / -17.15 m by the quay steps' top edge (two nodes at -17.42 and -17.61 sagged it by up
to 0.4 m from u -95 to -70). The rings were
planned against the 3D Tiles top view (overlay shots/punkt_work/rings_overlay.png, gitignored). The quay
steps were measured on the same top view, projected at each part's height (the rows' tops at -17, the
foot at -21.9: shots/quay_work/top_rings.png, gitignored), with F's Google oblique
(refs/pawilon_scene/stairs/f_google_earth_quay_steps.png) for the row count and the stairs.
Outside the rings the ground moves by at most 0.26 m (at the main flight's north-west end). The
boulevard's living street changes by at most 0.03 m where it crosses the plaza.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| main seat flight | OSM flight (252.5, -1007.0) as a ladder on the grid's slope | six wide rows from the upper terrace down to the lower plaza, ~40 m along the river | fixed: `pw_steps`, 6 rows, -14 to -16.8 m, seats style |
| kinked flight | none (grid slope) | three rows turning south of the main flight's top, down to the landing | fixed: `pw_steps_k`, 3 rows to -15.4 m |
| landing flight | none (grid slope) | three rows from the terrace down to the landing, east of the kink | fixed: `pw_steps_e`, 3 rows to -15.4 m |
| south-east flight | OSM flight (265.1, -989.9) and a `wall_stone` on it | six rows down to the plaza, a concrete wall along its top | fixed: `pw_steps_se`, 6 rows; the OSM wall is kept as the planter wall |
| raised landing | none (grid slope) | a flat box between the levels, a railing on its plaza side | fixed: `pw_box` floor at -15.4 m, block and railing in the site |
| landing stair | none | a short stair at the landing's north-west end | fixed: `pw_box_nw`, stair style from -15.4 to -16.8 m |
| lower plaza | grid slope -15.5 to -17.5 m | one flat paved floor to the river edge | fixed: `pw_plaza` floor at -16.8 m (the grid's level at the living street) |
| ship masts | none | three tall thin masts with yards by the river edge | fixed: three masts 11 to 12.5 m in the site |
| planter garden | OSM's small `park` squares | a checker of concrete blocks and planted boxes by the pavilion's end | fixed: an 11 x 4 checker in the site |
| kiosk row | five extra kiosks of `bulwary_bary` on the plaza | no kiosk on the plaza | fixed: the row stops at u -31.5 (GOFRY stays north-west of it) |
| quay steps, upper rows | grid slope -17.1 to -20.0 m from the promenade's edge; OSM flight 674 (u -41) as a ladder | six long rows from the kiosk promenade's edge (v ~11.6) to a walkway, from the plaza's north-west wall (u -31.5 here; the top view's rows end at u ~-24, inside the plaza's ring) to the Bella deck (u -97.1) | fixed: `pw_quay_steps`, u -95.5..-31.5, top edge v 11.6 (-17.1, the grid at `a`), six 1.1 m treads, 0.53 m risers to -20.3 m, coping and three lamps on the top edge |
| quay walkway | OSM footway 6098 (v 19.4-20.5) and the waterfront railing (fence 1494, u -95 to -72.5, v 20.5) | a narrow light band between the six upper and three lower rows | fixed: `pw_quay_steps`' quay past its foot, v 18.2..19.5 at -20.3 m (2.4 m wide with the lower band's flush first tread); the OSM railing stands on its edge |
| quay steps, lower rows | grid slope -20.0 to -21.9 m; OSM flight 677 (u -71) | three rows down to a narrow quay strip at the water | fixed: `pw_quay_low`, v 19.5..23.25, three 1.25 m treads to -21.9 m, no coping (`coping`: false) |
| quay | OSM footway 6104 on the grid's -21.0 to -21.9 m; the shore line at v 26.0-27.1 | a light strip ~2 m wide at the water, the bottom tread, standing straight in the river (the top view's water edge lies ~2.5 m inland of the map's shore) | fixed: `pw_quay_low`'s quay past its foot to 0.4 m inside OSM's shore line (as `schodki_wisla`), -21.9 m, 1.2 m over the river (-23.1); v7 (F, 2026-12-11): the river meets its edge in a straight line (tools/quay_water.py brings OSM's water to it, SUNKEN `quay_water_0..1` lay the ground under the water at the river's level, its slab's face goes down into the water), footway 6104 laid 1.2 m inside its edge |
| quay walking stairs | OSM 674 (u -41, promenade to v 17.4, the Marina gangway) and 677 (u -71, walkway to quay) | a narrow stair along the plaza's north-west wall, full height; one by the moored barge through the lower rows | fixed: SCHODKI_FLIGHTS at u -32.7 (full height) and u -71.15 (lower rows); differs: OSM 674 at u -41 is not drawn (the 2026 oblique and the top view show continuous rows there) |
| quay end walls | none (the grid) | the plaza's tall north-west wall at the south-east end; the Bella deck's terrace at the north-west end | fixed: `_pw_cheeks`, a concrete wall from the floor to the ground beyond (+0.12 m; the plaza's paving), capped 1.5 m outwards, at both ends of both bands |
| Bella Wiślana deck | `bella_italia` sand deck u -157.5..-97.1, OSM sand to u -96.8 | the restaurant's sand terrace at promenade level | not ours: the rings stop at u -95.5, the north-west end wall's cap reaches u -97.0, the deck and sand keep their ground |
| moored barge, Marina Warszawa | OSM boat u -51..-11, v 30-41; barge site (231, -1089) | a small barge moored by the lower stair, no Marina boat in the 2026 views | not ours: both lie in the river past the shore line, outside the rings |

## 3. Facade

The plaza has no walls; its sides are the faces the boulevard and the reel camera see. Panoramas are
360°, so the view is the side's own direction.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| seat flights | NE, to the lower plaza and the river | 135 | refs/punkt_widokowy/street/map_1106424741819880.jpg | yes | the long grey seat rows rising to the terrace, the walking stair cut into them, the pavilion's white box behind |
| landing and railing | NE, to the lower plaza | 135 | refs/punkt_widokowy/street/map_25279924028334687.jpg | yes | the raised landing's grey front, its dark railing, three rows down to it, the slanting paving stripes in front |
| river edge | SW, seen from the water side looking back | 315 | refs/punkt_widokowy/street/map_1751818525485119.jpg | no | the sail lamps on slim poles, the yellow LED dots in the paving, the flights and the landing behind |
| upper terrace | SE, along the terrace towards the bridge | 45 | refs/punkt_widokowy/street/pan_cdfd807e-9fde-41be-b9d2-74a8fea7813d.jpg | no | rust lamp poles with twin heads, a sail lamp, a concrete planter block, square granite paving, the willow shrubs |
| quay steps | NE, down to the river along the boulevard | 135 | refs/pw_quay_steps/street/map_4213629232031327.jpg | yes | from the kiosk promenade looking north-west: the long grey rows stepping down to the river, timber seat boards on the rows, a dark railing on the lower rows, the Bella deck's sand at the far end |
| quay steps from the promenade | NW, along the promenade past the kiosks | 315 | refs/pw_quay_steps/street/map_192256649411110.jpg | no | the pale square-slab promenade, the glass kiosks, lamp posts and young trees beside it, the rows beginning to its right at the water (2020, before the plaza) |

- Seat rows: concrete `#a29f98` risers, `#b9b6ae` treads, a `#cdcac2` nosing and timber seat boards, as
  on Schodki nad Wisłą (`_schodki_band`), with a coping and 3.5 m lamps along the top edges.
- Landing: a concrete block `#bab7af` from 1.8 m under the terrace to the paving; on its plaza edge a
  railing of dark steel `#3b4046` (posts, a top rail and a mid rail). The north-west stair has ~0.17 m
  treads.
- Walking stairs: OSM's main flight squared to the band, and a second cut in the south-east flight
  (SCHODKI_FLIGHTS in shared.gd); on the quay steps one along the plaza's north-west wall and one by the
  barge.
- Quay steps: the same rows, nosings and boards as the flights; their end walls in the landing's concrete
  `#bab7af` (a shade darker on the faces), capped in the coping's `#c4c1b9`.

## 4. Roof

None (an open plaza). Over it stand the masts' yards and cables and the sails of the sail lamps.

## 5. Colour and material

Paving bands at one slant (direction (0.419, 0.908) in the frame, period 8.4 m): dark granite
`#8e9196`, light `#cfcdc6` and mid `#b0afa9`, from the 3D Tiles and the panoramas. Concrete `#bab7af`,
railing and poles `#3b4046` / `#4a4e53`, timber masts `#6e4a30`, rust poles `#8a4b26`, sails `#f4f2ea`,
boulders `#7f7c77`, planting `#5d7d3f` / `#6b8a46` / `#56743a`, LED dots `#ffd890`. Everything is in
M_STONE and M_LAMP, the city's one building surface: no new material.

## 6. Ground

The nine `pw_*` SUNKEN rings set the floor (`sunk_floor` wins only where it is lower than the grid).
The twelve GRID_HOLD nodes keep the upper terrace and the kiosk promenade up. The quay steps' two rings
(`pw_quay_steps`, `pw_quay_low`) share the walkway's edge at v 19.5 and -20.3 m; their ends are given to
1 cm so both bands' end walls run in one line. The drawn ground takes a ring's floor one sub-cell's
diagonal (1.42 m) past it, so each quay band's end has a wall capped 1.5 m outwards (`_pw_cheeks`): over
the plaza's corner (0.12 m over its paving) and the Bella deck; where the end faces the river (the bottom tread's north-west end past the deck's
corner) there is no cap, the tread's own slab closes it down into the water. In front of the bottom tread the
river floor (`quay_water_0..1`, -23.13, the median of the grid's river nodes, out to where the grid is at it)
holds the drawn ground and the water flat to the tread; the Bella Wiślana deck's wall north-west of the steps
drops straight into the river the same way (no lower quay under it since v7). OSM's flights inside the rings are no longer drawn
(`_stair_skipped`). The paving sits 0.16 m over the floor, above the ground layers' depth bias (areas,
paths) and under the roads' (the living street keeps its own surface). Car collision: the landing's
drop edge to the plaza is a `map._solid`, and the flights are the steps' band (walkers use the sloped
plane, as on the schodki). Crowds: the seat flights `pw_steps`, `pw_steps_se` and `pw_steps_k` and the
quay steps `pw_quay_steps` and `pw_quay_low` are in crowds.gd STEPS_KEYS, so people sit on them in groups
(standing groups on the walkway and the quay); each band has its own group ids.

## 7. Night and hours

Night check: refs/punkt_widokowy/street/map_963439043439979.jpg 2026-12-11 (Mapillary 2026-08-26 at dusk: the yellow LED dots lit in the paving, the sail lamps lit white from below, the flights dark)

Family: bridge and river

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | the LED dots in the paving bands and the lamps on the flights' and the quay steps' copings | warm yellow | dusk to dawn | M_LAMP dots and lamp heads (`_schodki_top`) |
| flood | the sail lamps and the rust poles' heads over the plaza | white | dusk to dawn | M_LAMP sails (`_bbc_tri`) and pole heads |

No new light: only M_LAMP surfaces glow.

By day and in rain: in the low sun the light bands and the white sails are the brightest things on the boulevard and the seat rows cast long stepped shadows; in rain the dark granite bands darken further and the stripes read stronger.

## 8. Detail level and budget

L2, triangle budget 4390 for the site `punkt_widokowy`, an exception to L2's 3000: a whole plaza
about 100 x 50 m (paving bands in 4 m terrain-following chunks, the landing, the stair, three
rigged masts, 44 garden cells, up to 36 LED dots) and the 65 m quay steps north-west of it. It measured
3058 triangles before the quay steps and 3657 with them (`check_mesh_quality.gd`), and the budget is
that plus 20 %. The seat flights' rows, coping and lamps are part of the site's
mesh. No new material and no MultiMesh: +0 draw calls beyond the site's mesh per sector. Crowds
stay in the one steps MultiMesh (STEPS_MAX 180, now shared with Kopernik's band).
Shots: the work frame and F's reel frame at 20:10 in summer, shots/punkt and shots/punkt_frame; the quay
steps in the reel frame and closer, shots/quay_steps and shots/quay_steps_close.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| flights | the band builder's rows, nosing, boards, coping, lamps | 3 to 6 rows, ~0.47 m rise | `pw_steps`, `_k`, `_e`, `_se` rings | M_STONE concrete, M_LAMP heads | the seat flights |
| cuts | small steps | 2.4 m wide | two SCHODKI_FLIGHTS lines | M_STONE | the walking stairs |
| landing | block + band caps + railing | ~1.4 m over the plaza | `pw_box` | M_STONE concrete, dark steel | the raised landing |
| stair | treads ~0.17 m | ~8 steps | `pw_box_nw` | M_STONE | the landing's stair |
| paving | band pieces in 4 m chunks + edge faces | bands 1.0 to 2.8 m, period 8.4 m | the plaza ring and PW_UPPER | M_STONE granite | the slanting stripes |
| masts | leaning timber pole on a stone foot + two yards + three cables | 11 to 12.5 m | PW_MASTS by the river edge | M_STONE timber | the ship-mast sculptures |
| sails | slim pole + white triangle | 9 m pole, sail 5.6 to 8.8 m up | PW_SAILS | M_STONE pole, M_LAMP sail | the sail lamps |
| poles | rust pole + band + lamp head | 7 m | PW_POLES behind the flights' tops | M_STONE rust, M_LAMP heads | the rust lamp poles |
| boulders | low seven-sided prisms in clusters of 3 to 5 | 0.7 to 1.1 m across, 0.35 to 0.55 m tall | PW_STONES on the lower plaza | M_STONE granite | the boulders |
| garden | checker of blocks and planted boxes | 11 x 4 cells of 2.4 m | PW_GARDEN_AT by the pavilion | M_STONE concrete, greens | the planter garden |
| leds | small flat strips (up to 36) | 0.6 x 0.14 m | in the paving bands, lift + 0.04 | M_LAMP | the LED dots |
| quay_rows | the band builder's rows, nosing, boards, coping, three lamps | 6 rows of 1.1 m, 0.53 m rise | `pw_quay_steps`, u -95.5..-31.5, v 11.6..18.2 | M_STONE concrete, M_LAMP heads | the upper quay rows |
| quay_walk | the band's quay slab | 64 x 1.3 m (2.4 m with the flush tread) | `pw_quay_steps` past its foot, v 18.2..19.5, -20.3 m | M_STONE concrete | the walkway |
| quay_low | the band builder's rows, nosing, boards and quay slab, no coping | 3 rows of 1.25 m, 0.53 m rise; quay 2.7-3.5 m | `pw_quay_low`, v 19.5..shore - 0.4 m | M_STONE concrete | the lower rows and the quay |
| quay_cuts | small steps | 2.4 m wide | SCHODKI_FLIGHTS u -32.7 and u -71.15 | M_STONE | the quay steps' walking stairs |
| quay_ends | wall + cap per 1 m piece | up to 2.6 m tall, cap 1.5 m out | each quay band's end edges (u -31.5, u -95.5) | M_STONE concrete, coping | the end walls |
