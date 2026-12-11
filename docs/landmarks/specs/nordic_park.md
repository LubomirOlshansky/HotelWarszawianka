# Nordic Park office, Kruczkowskiego 8 (site `nordic_park`)

Written 2026-12-10 for F's Powiśle reel: F pinned the building on the viewpoint sheet ("we need to
make from tiles this building"). Today it is the map's plain brown LoD2 block (powisle_houses.gd
plaster #8b6b59), with a round lump where the real one has a curved glass corner.

## 1. Identity

A late-1990s office block on the corner of Leona Kruczkowskiego and Al. 3 Maja, wedged between
the cross-city railway embankment (north-west) and the Poniatowski viaduct (south-east), 90 m
east of the Klubokawiarnia's saucer and next to the viaduct's gate towers. Polished red-brown
granite piers and panels, blue-green glass curtain walls, a tall granite stair tower by the rail
arch with a round window near its top, and a curved glass corner on Al. 3 Maja under a thin
cantilevered flat roof. The white tenement Al. 3 Maja 14 abuts it on the east (not part of the
site).

## 2. Massing

3D check: refs/nordic_park/3dtiles/nordic_park_top.png 2026-12-10 (and its 8 orbits at pitch -35;
Cesium ion, Google Photorealistic 3D Tiles, reference only); map side from
`tools/massing_parts.py --at=490,-50 --radius=50 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nordic Park at 482, -47 | h 24.1 m (LoD2), 41 corners, 79 x 53 m; LoD2 roof levels 25 m round 480, -63 and 30 m round 500, -47 / 504, -37 | an L of three masses: the north-west wing along the garden (6 floors), the central block (6 floors plus a set-back top floor) and the curved south-east corner on Al. 3 Maja (6 floors plus the set-back top under a thin cantilevered roof) | fixed: three masses on the OSM outline, the LoD2 roof levels kept |
| stair tower (north-west end, by the rail arch) | not mapped (inside the outline's west end, ~6 x 6 m) | a square granite shaft one floor taller than the wing (~28 m), a narrow full-height glass slot, a round window near the top | fixed: added a 6 x 6 m shaft, 3 m over the wing's roof |
| part at 533, -57 (Al. 3 Maja 14) | h 24.1 m (LoD2), 68 x 33 m | the white tenement next door | not ours: the next-door tenement stays the map's |

## 3. Facade, base to top

- Ground floor (both street fronts): set back behind a row of square granite columns, dark glass
  shop and lobby fronts, a pale grey stone band over it at first-floor level; the garage mouth on
  the Kruczkowskiego front.
- Floors 1 to 5: bays of blue-green glass curtain wall (thin silver mullions, horizontal spandrel
  bands) between full-height red-brown granite piers; on the end bays the granite is a solid wall
  with small punched square windows in a grid (4 across).
- The curved corner on Al. 3 Maja: horizontal bands of green glass round the curve, a granite
  panel with punched windows where it meets the straight Al. 3 Maja front.
- Top floor of the central block and the corner: set back, glazed, under a thin flat roof slab that
  cantilevers ~2 m past the facade like a wing (grey-white edge).
- Stair tower: granite on all faces, one narrow glass slot full height on the garden face, a round
  window near the top, a flat top.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west (the garden on Kruczkowskiego) | the north-west wing, the central block's garden front, the stair tower's garden face | 270 | refs/nordic_park/streetview/MN6O1qPFTzIXvE41rPXciQ_h035.jpg, refs/nordic_park/streetview/MN6O1qPFTzIXvE41rPXciQ_h355.jpg, refs/nordic_park/street/map_745119946173827.jpg | yes | granite piers with blue glass curtain bays, a granite end wall with punched windows, the stair tower by the rail arch with its glass slot and round window, the ground-floor colonnade, a pale stone band, the curved glass corner with the cantilevered roof at the far end |
| south (Al. 3 Maja, from the viaduct deck) | the curved corner and the straight Al. 3 Maja front | 0 | refs/nordic_park/streetview/G2lldzMu5b4V__YWh4NZkQ_h316.jpg, refs/nordic_park/streetview/G2lldzMu5b4V__YWh4NZkQ_h276.jpg | yes | curved bands of green glass, the thin flat roof cantilevered over the set-back top floor, a red-brown granite panel with punched windows, the white tenement next door |
| Kruczkowskiego entrance (south-west, at the street) | the garage mouth and lobby under the central block | 315 | refs/nordic_park/street/map_924491118397820.jpg, refs/nordic_park/street/map_3084347588518284.jpg | no | granite-clad piers, a grey stone base course, a dark garage mouth with a barrier, the NORDIC PARK stone sign, glazed lobby with a canopy |

## 4. Roof

Flat dark grey roofs (#5f6063) at the LoD2 levels, a few grey plant boxes; the thin white-grey
cantilevered slab (#d9dcdc, 0.3 m thick, 2 m overhang) over the set-back top floor of the corner
and the central block.

## 5. Colour and material

Granite red-brown #8a4c40 (shade #6e3a31), glass blue-green #5f8fa8 by day (M_GLASS or the kit's
curtain wall), mullions #c9ccd0, stone band and base #b9b6ad, columns #7c4238, garage and doors
#2a2c30. Building surface materials only (M_STONE, M_GLASS/M_PAVILION, M_LAMP): no new draw call.

## 6. Ground

The garden in front (lawn, pines, paved walk) and the streets are the map's. Car collision on the
whole outline (`_collide_span` or the kit's wall colliders).

## 7. Night and hours

Night check: refs/powisle_club/f_photos/night_aerial.png 2026-12-10 (F's night photo of the area:
office floors lit in rows behind the glass, the stair tower dark)
Family: office tower
Profile: office_rows (floors lit in rows behind the curtain wall, the granite dark)

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | the ground-floor lobby behind the colonnade | warm #ffe0a8 | dusk to late | `M_PAVILION` lobby glass |
| letters | the logo panel high on the granite pier of the garden front | white #f4f6ff | dusk to dawn | `M_LAMP` strip |

By day and in rain: the low south-west sun lights the garden front's granite warm and turns the
blue glass to sky; the corner's green glass reads darker under its roof slab.

The north face (to the railway embankment) is seen only from trains and the 3D Tiles: plain
granite and glass, the tower's back flush with the wing; no street photo, so it gets the same kit
without invented detail.

## 8. Detail level and budget

L2, budget 3000 triangles (`check_mesh_quality.gd`), one building surface.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wing | granite and curtain-wall box | the outline's north-west arm, 6 floors (25 m) | 480, -63 | M_STONE #8a4c40 / glass | punched-window end wall, glass bays between piers |
| block | granite and curtain-wall box | the central arm, 6 floors + set-back top (30 m) | 500, -47 | M_STONE / glass | ground-floor colonnade, stone band, logo panel |
| corner | curved glass bands | the south-east curve, 6 floors + set-back top (30 m) | 504, -37 | glass / M_STONE | curved green glass, granite panel |
| roof wing | thin slab | 0.3 m, 2 m overhang | over the corner's and block's top floor | M_STONE #d9dcdc | the cantilevered flat roof |
| tower | granite shaft | 6 x 6 m, 28 m | the outline's west end by the rail arch | M_STONE #8a4c40 | glass slot, round window |
