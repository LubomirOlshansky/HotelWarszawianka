# Warszawa Centralna, north bus terminus (place `centralna_north`)

Area pass pilot, Centralna ring (proposal https://claude.ai/artifact/51ZgeLaak4hSjF86XNzxWP,
F's go 2026-12-03). Not a building: the dressing of the ZTM bus terminus "Dworzec Centralny"
between the station hall (south) and Złote Tarasy (north). A place script (`place.gd`, one row
in `Places.TABLE`), poured into the sector's one merged mesh. The ground, the islands and their
railings are the map's (islands `platforms` 132 and 133, h 0.25; railings 417-420 and 516 are
`tram_railing` by place REPLACE since PR #1276); this spec only adds what stands on them.

## 1. Identity

Two long bus islands parallel to the hall's north face, under a run of orange-painted steel
canopies with glass roofs; city buses wait nose to tail at the bays, people with suitcases cross
the zebras from the station's north stair. What makes it read as Centralna from the driving
camera: the two orange stripes of canopy between the grey hall slab and the blue-glass Tarasy,
the buses under them, the yellow-red ZTM stop sign at each island's head.
[ZTM stop Dworzec Centralny](https://www.wtp.waw.pl/przystanki/dworzec-centralny/)

## 2. Massing

3D check: refs/centralna_north/3dtiles/centralna_north_top.png 2026-12-03

Map survey (game metres, +x east, +z south): island 132 is 136 m long, 4.2 m wide; island 133
is 141 m long, 5.4 m wide; both run at 161.6° (WNW-ESE), from x ≈ -1490 to x ≈ -1355, z 500-555.
Street View 2024-08 (refs/centralna_north/streetview, pano mgNh8MlxPRUkekmgVNS8Jg and
crYjqHy6QoOhn-3Qug46Ag) for the canopy's section.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Canopy run, island 132 | platform 132, 136 × 4.2 m, h 0.25 | dark continuous roof strip over most of the island, buses along it at the east end | fixed: one canopy run from 12 m inside the west tip to 10 m inside the east tip, roof 4.6 m wide, top 3.6 m over the island |
| Canopy run, island 133 | platform 133, 141 × 5.4 m, h 0.25 | the same strip over the southern island, a little longer | fixed: as 132, roof 5.6 m wide |
| Island railings | lines 417-420, 516 (tram_railing) | thin rails on the island edges | match: the map's, not this place's |
| Station hall slab | landmark `dworzec_centralny` (railway.gd) | the big grey-blue roof south of the islands | not ours: the landmark |
| Złote Tarasy and its plaza | landmark and `tarasy_plaza` place | the glass dome and the sunken plaza north of the road | not ours: their own sites |
| Buses at the bays | traffic (`buses.gd`) | 3-4 red-yellow buses at the east ends | not ours: traffic, not static models |

## 3. Facade

The canopy, island 132 and island 133 alike: a row of single centre posts every 6.5 m (round
steel tube, 0.25 m, orange #d4782a) carrying a shallow V of two orange box beams (0.2 × 0.3 m)
across the island; a long orange edge beam on each side; a flat glass roof between them
(pale blue-grey #b9c7cc, 70 % opaque in the actors' material, i.e. a light solid colour, not
transparent). Under the roof at every second post: a timetable panel (0.6 × 1.2 m, dark grey with
a white face). At each island's west head: the stop pole (2.6 m, yellow-red top plate with a
white "A"-style bus sign as a plain shape and the words "Dworzec Centralny" — a real place name,
fine). No brand logos, no ad panels.

## 4. Roof

Flat glass, 1 % fall to the road side; the orange edge beams show at the driving camera; the
glass reads pale from the helicopter.

## 5. Colour and material

Orange steel #d4782a (posts, beams, edge), glass #b9c7cc, timetable dark grey #2d3236 with
white #e8eaeb, bench seats wood #8a6a48 on steel, bins dark grey #3a3e42, stop pole yellow
#f1c40f over red #c0392b. All in `Models.material()` (vertex colour), poured.

## 6. Ground

The islands are the map's (h 0.25 kerbed platforms). On them: 3 benches per island under the
roof (back to the centre posts), 2 bins per island, one ticket machine on island 133 by the
west head (1.6 m dark grey box, yellow strip). Nothing on the carriageway. Nothing within 0.6 m
of an island edge (the railing stands there). Stand-points for waiting people (life PR, not
this one): 6 per island under the roof, as a list `WAIT_POINTS` the life script reads.

## 7. Night and hours

Night check: no night photo (Street View has none; the 2024 day panoramas show strip lights under the roof beams), family default

Family: screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | under each canopy's two edge beams, one strip the length of the run | cool white #e6f0ff | dusk to dawn | night_lights group strip (docs/architecture/night.md) |
| screen | the timetable panels' faces | pale white | dusk to dawn | night_lights group emissive quad |

By day and in rain: Low sun from the west runs along the orange beams and the glass throws a
pale strip of shade on the islands; on wet asphalt the orange canopies and the white strips
mirror in long streaks between the buses.

## 8. Detail level and budget

L2, 7000 triangles (exception: two runs of canopy 130-140 m long over the islands, a street place, not one building): two canopy runs ~2 × 2200 (21 + 22 posts, beams, glass, strips), benches,
bins, timetables, poles, ticket machine ~2000, reserve 600. Poured: +0 draw calls (the sector's
merged mesh). Night strips in the night_lights group: +0 when that group already draws in the
sector, else +1, said in the PR. Collision: none on the roof; posts are soft or have no collider
(comfort rule: only buildings, heavy walls, bridge edges and water stop the car). Bench at
`--at=-1420,525` day and night, runtime and `--prebuilt`, before and after.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| post | cylinder 8 sides | 0.25 × 3.4 m | island centreline every 6.5 m | orange steel | carries the V beams |
| vbeam | box pair | 0.2 × 0.3 × half the roof width, 8° up to the edge | top of each post | orange steel | the V section |
| edge | box | 0.2 × 0.35 m × run length | both roof edges, 3.5 m up | orange steel | the line that reads from the camera |
| glass | quad pair | roof width × run length | 3.6 m | glass colour | top and underside |
| strip | quad | 0.15 m × run length | under each edge beam | night strip | night only |
| timetable | box | 0.6 × 0.08 × 1.2 m on a 0.1 m post | every second post, facing the road | dark grey, white face | lit face at night |
| bench | Props bench | 1.8 m | 3 per island, under the roof | wood on steel | back to the posts |
| bin | box | 0.4 × 0.4 × 0.8 m | 2 per island | dark grey | lid slot |
| stop_pole | cylinder + plate | 2.6 m, plate 0.5 × 0.4 m | each island's west head | yellow over red | "Dworzec Centralny" |
| ticket | box | 0.6 × 0.4 × 1.6 m | island 133 west head | dark grey, yellow strip | a lit screen at night |
