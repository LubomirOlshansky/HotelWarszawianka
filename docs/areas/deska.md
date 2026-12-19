# WTS DESKA (Zaruskiego 8): area truth map

Claim: the tennis club's garden and car park by Port Czerniakowski, centre (1650, 1265), radius
~110 m, the hall frame of `landmarks/ujazdow.gd` (origin (1613.4, 1229.1), u along the hall's
long wall to the north-east, v out of it to the south-east). F asked 2026-12-18 ("it looks dull:
the deckchairs, trees, roads, lawn, the court"); plan by Astra 6.3 (gpt-6.3-astra, read-only, from
the evidence below described in words), build by Opus. Evidence (local only, never committed):
refs/deska_area and refs/deska_close (Cesium 3D Tiles orbits, 115 m and 55 m), refs/deska_sv
(Street View 2026-06 at the gate and the west lane), F's 8 photos of 2026-12-18 (the cage, the
deckchairs, the lawn and hedge, the clubhouse entrance). Cameras (runtime and `--prebuilt`):
`--cams="n:1655,,1262,0,45,110+side:1650,,1300,90,12,70+s:1655,,1262,180,45,110+court:1662,,1263,200,35,45+club:1617,,1259,20,30,45+chairs:1664,,1268,330,25,22"`.

## What the game drew, and why it read wrong
- No area at all between the hall and the car park: the bare ground's grey ran from the hall wall
  to the yard; the landmark drew its own grey apron with 16 painted bays over the yard.
- The cage was solid pale-blue walls with missing sides; four straight sticks with square heads.
- The scan's young trees (5-8 m) stood in a row along the hall and on the yard as toys.
- `tools/area_pass.py --check`: no A1-A5 flags (the missing garden is outside what it detects).

## Truth by layer
**(a) Levels.** The yard is ~1.5 m under Zaruskiego (Street View: a grass bank, steps); the lawn
is level with the hall's foot; the court is levelled on the lawn's highest point (unchanged).
**(b) Edges.** | edge | today | truth | verdict |
| --- | --- | --- | --- |
| lawn / yard | none | tall dark thuja hedge, ~2.5-3 m, a gap for the walk (3D view, F's photos) | ADD `hedge_tall` v 65, gap u 11.8-14.6 |
| lawn, north-east end | none | trees and hedge to the riverside wood | ADD `hedge_tall` u 73.5 |
| Zaruskiego fence | mapped lines | green mesh panels (Street View) | KEEP |
**(c) Surfaces.** | surface | truth | colours |
| --- | --- | --- |
| lawn u 1.5-73.5, v 40.6-64.6 | bright mown grass in stripes | `grass` #7aab45 / #8ebc55 |
| walk v 61-62.8 + link through the hedge | grey concrete slabs (F's photo) | `paving` #aaa9a1 |
| clubhouse forecourt | grey pavers (F's photo) | `paving` #a5a29c |
| yard (OSM way/854697556, cut back to the hedge) | pale weathered asphalt, trees in it | `parking` #8e908b, 3 grass islands |
| woodland floor east of the yard | grass under the trees | `grass` #6f9845 |
**(d) Structures.** Hall and dome KEEP. Clubhouse: dark timber over a grey rendered ground floor,
the black outside stair beside the hall wall (F's photo) - TYPE. Cage: frameless glass ends and
side returns read from rails, joints and glints, black mesh above and along the sides, the door's
white padded frame by the net - TYPE. Floodlights: four black swan-neck poles - TYPE.
**(e) Furniture.** Six cream sling deckchairs on black frames by the cage (DESKA band, F's
photos), a bag, a bench on the walk, a small white football goal on the open lawn - ADD.
**(f) Life.** Four players (KEEP), two people in deckchairs, one by the cage door, eleven more
cars in the yard's nose-in rows.
**(g) Night.** Unchanged: the cyan DESKA letters, the warm lobby, the four lamp heads (M_LAMP).

## Build (one PR)
- Ground: `tools/deska_ground.py` (stamped pass in bake_osm before barrier_gates; owner: the map
  bake, docs/architecture/extending.md "ground"), `areas` honour `tone` in map_builder.
- Trees: the landmark's `tree_set` / `tree_free` (6 poplars, 4 grown yard trees, 5 cleared) and 8
  thujas appended by the pass.
- Landmark (`deski`, landmarks/ujazdow.gd): apron and bays gone, cage, floodlights, clubhouse
  front and stair.
- Dressing: `deska_garden.gd` (Places, poured, 0 own draw items).
- ao.bin: re-baked inside the box only (the cloud's LoD2 differs elsewhere; inside the box the
  cloud bake of the old map matched the committed file byte for byte).

## Done
See the PR. Owed: the phone look at the driving zoom (A56 / iPhone), F's word on the result.
