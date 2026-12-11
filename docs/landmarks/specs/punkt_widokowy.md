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

## 2. Massing

3D check: refs/pawilon_scene/area/pawilon_scene_top.png 2026-12-10

The site's frame: O (270, -1000), u along the river to the south-east (0.741, 0.671), v towards the
water (0.671, -0.741). The ground is seven SUNKEN rings in map_builder.gd (`pw_*`) plus ten GRID_HOLD
nodes that hold the upper terrace at -13.8 to -14.4 m (the grid sagged into the plaza). The rings were
planned against the 3D Tiles top view (overlay shots/punkt_work/rings_overlay.png, gitignored).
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

## 3. Facade

The plaza has no walls; its sides are the faces the boulevard and the reel camera see. Panoramas are
360°, so the view is the side's own direction.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| seat flights | NE, to the lower plaza and the river | 135 | refs/punkt_widokowy/street/map_1106424741819880.jpg | yes | the long grey seat rows rising to the terrace, the walking stair cut into them, the pavilion's white box behind |
| landing and railing | NE, to the lower plaza | 135 | refs/punkt_widokowy/street/map_25279924028334687.jpg | yes | the raised landing's grey front, its dark railing, three rows down to it, the slanting paving stripes in front |
| river edge | SW, seen from the water side looking back | 315 | refs/punkt_widokowy/street/map_1751818525485119.jpg | no | the sail lamps on slim poles, the yellow LED dots in the paving, the flights and the landing behind |
| upper terrace | SE, along the terrace towards the bridge | 45 | refs/punkt_widokowy/street/pan_cdfd807e-9fde-41be-b9d2-74a8fea7813d.jpg | no | rust lamp poles with twin heads, a sail lamp, a concrete planter block, square granite paving, the willow shrubs |

- Seat rows: concrete `#a29f98` risers, `#b9b6ae` treads, a `#cdcac2` nosing and timber seat boards, as
  on Schodki nad Wisłą (`_schodki_band`), with a coping and 3.5 m lamps along the top edges.
- Landing: a concrete block `#bab7af` from 1.8 m under the terrace to the paving; on its plaza edge a
  railing of dark steel `#3b4046` (posts, a top rail and a mid rail). The north-west stair has ~0.17 m
  treads.
- Walking stairs: OSM's main flight squared to the band, and a second cut in the south-east flight
  (SCHODKI_FLIGHTS in shared.gd).

## 4. Roof

None (an open plaza). Over it stand the masts' yards and cables and the sails of the sail lamps.

## 5. Colour and material

Paving bands at one slant (direction (0.419, 0.908) in the frame, period 8.4 m): dark granite
`#8e9196`, light `#cfcdc6` and mid `#b0afa9`, from the 3D Tiles and the panoramas. Concrete `#bab7af`,
railing and poles `#3b4046` / `#4a4e53`, timber masts `#6e4a30`, rust poles `#8a4b26`, sails `#f4f2ea`,
boulders `#7f7c77`, planting `#5d7d3f` / `#6b8a46` / `#56743a`, LED dots `#ffd890`. Everything is in
M_STONE and M_LAMP, the city's one building surface: no new material.

## 6. Ground

The seven `pw_*` SUNKEN rings set the floor (`sunk_floor` wins only where it is lower than the grid).
The ten GRID_HOLD nodes keep the upper terrace up. OSM's flights inside the rings are no longer drawn
(`_stair_skipped`). The paving sits 0.16 m over the floor, above the ground layers' depth bias (areas,
paths) and under the roads' (the living street keeps its own surface). Car collision: the landing's
drop edge to the plaza is a `map._solid`, and the flights are the steps' band (walkers use the sloped
plane, as on the schodki). Crowds: the seat flights `pw_steps`, `pw_steps_se` and `pw_steps_k` are in
crowds.gd STEPS_KEYS, so people sit on them in groups.

## 7. Night and hours

Night check: refs/punkt_widokowy/street/map_963439043439979.jpg 2026-12-11 (Mapillary 2026-08-26 at dusk: the yellow LED dots lit in the paving, the sail lamps lit white from below, the flights dark)

Family: bridge and river

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | the LED dots in the paving bands and the lamps on the flights' copings | warm yellow | dusk to dawn | M_LAMP dots and lamp heads (`_schodki_top`) |
| flood | the sail lamps and the rust poles' heads over the plaza | white | dusk to dawn | M_LAMP sails (`_bbc_tri`) and pole heads |

No new light: only M_LAMP surfaces glow.

By day and in rain: in the low sun the light bands and the white sails are the brightest things on the boulevard and the seat rows cast long stepped shadows; in rain the dark granite bands darken further and the stripes read stronger.

## 8. Detail level and budget

L2, triangle budget 3670 for the site `punkt_widokowy`, an exception to L2's 3000: a whole plaza
about 100 x 50 m (paving bands in 4 m terrain-following chunks, the landing, the stair, three
rigged masts, 44 garden cells, up to 36 LED dots). It measured 3058 triangles (`check_mesh_quality.gd`),
and the budget is that plus 20 %. The seat flights' rows, coping and lamps are part of the site's
mesh. No new material and no MultiMesh: +0 draw calls beyond the site's mesh per sector. Crowds
stay in the one steps MultiMesh (STEPS_MAX 180, now shared with Kopernik's band).
Shots: the work frame and F's reel frame at 20:10 in summer, shots/punkt and shots/punkt_frame.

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
