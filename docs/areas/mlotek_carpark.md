# The car park beside Młotek: area truth map

Claim: the paid car park between Smolna, Aleje Jerozolimskie and Warszawa Powiśle, centre
(112, 94), radius ~50 m, up to its kerbs. Młotek and its yard, Smolna 10, the bridge's gate towers
(with the toilet kiosk) and the station are other pull requests of the same set. F asked
2026-12-22, for the light reel starring Młotek: the parked cars' headlights have to play. Evidence
(local only, never committed): refs/mlotek_parking (3D Tiles top and 8 orbits; Street View 2026-06
and 2022-06, 3 panoramas; 14 Mapillary photos, May to July 2026). Cameras (runtime and `--prebuilt`):
`--cams="top:112,,96,0,-89,72+south:112,,96,0,-45,62+frame_close:112,,94,61.25,-30,50+low:112,,98,-18,-28,28+west:112,,96,-100,-45,62"`.

## What the game drew, and why it read wrong
- An empty blot of asphalt with a stepped edge (the ground raster's yard), no bay, no car, two
  ordinary street lamps standing in the open; grey patches at Smolna; a white walk across it.

## Truth by layer
**(a) Levels.** Flat, level with Smolna. The kerbs are low.
**(b) Edges.** Smolna's kerb west, the park's wall and walk north, the station's slabs east, the
Aleje's stop south. No fence. Black ball-top bollards round the blocks' noses and by the zebra.
**(c) Surfaces and kerbs.** | surface | truth | colours |
| --- | --- | --- |
| aisles, 4.5 m | worn asphalt, patched | #70757c |
| under the cars | granite setts | `setts` #a19c92 |
| the two double rows' spines and round noses | old concrete slabs, a pale kerb | #c2b8a6 |
| two bays at row E's west end | painted blue, white crosses | #2d62a3 |
| from row E to the Aleje and the station | the same warm slabs | #bdb5a7 |
| markings | a dashed white line along each row's mouth, no lines between bays | `stripe` |
**(d) Structures.** None of its own; the toilet kiosk (142.4, 77.7) stands between two of the
east side's cars.
**(e) Furniture.** Five black double swan-neck lantern lamps on the spines, 14.6 m apart; blue P
signs on the west noses; parking meters; the shelter and the advertising column (already in the
map, KEEP). One tree in the north block's spine (KEEP); the bays beside it stay free, and `--check`
fails when any map tree stands in a car.
**(f) Life.** Full by day and in the evening (about 94 cars in the 3D view). 73 stand here: after
F's look (2026-12-22, "the cars could stand more interestingly") each is a little askew and in or
out of its bay (`LOOSE`), a dozen bays stand free, and four cars stand out of line (`EXTRA`).
**(g) Night.** The five lamps' warm pools join into one lit yard; each lantern bakes at half a street
lamp (`HEAD_POWER`), because at full power white cars under them burnt out on High; row E and the north kerb stay
in half shade. The cars' own lamps are off; the reel lights them by address.

## Addresses
Rows A to E run from Smolna eastwards (A and B the north block, C and D the middle one, E by the
Aleje), F is the east side, G the north kerb; lamps are L1 to L5.
`python3 -I tools/mlotek_carpark.py --addresses OUT.json` writes each car's place, nose, paint and
its head and tail lamps' points.

## Build (one PR)
- Ground: `tools/mlotek_carpark.py` (stamped pass, `check_post_passes`), new surface kind `setts`.
- Cars, lamps, posts, signs, meters: `road_objects.json` `point_fixes.mlotek_carpark`, written by
  the same script, so the ground and the objects are one layout.
- lights.bin: re-baked inside the box x 60..190, z 45..140 only.
- The toilet kiosk becomes the photographed concrete drum in the bridge towers pull request.
- Left out: the taxi strip on Smolna's west side; red cars (the parked paints have no red).

## Done
Pull request of 2026-12-22. Drive: three lines up the aisles in `check_stuck_spots.gd`, both city
paths. Draw calls beside the lot (1280x720, `--probe --at=101,93 --heading=70`, prebuilt): night
99 before, 100 after; day 122 before, 124 after. F saw it the same day: very good, loosen the
cars and free the tree (done).
