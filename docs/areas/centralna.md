# Warszawa Centralna: area truth map (the pilot)

Claim: the whole ring round the station hall, centre (-1440, 580), radius ~150 m: the north bus
terminus and taxi rank by Złote Tarasy, the west car park, the south forecourt car park and its
granite frontage on Aleje Jerozolimskie, the east side to Emilii Plater. Thread: "Centralna area
rebuild" (F, 2026-12-03 09:25: make it nice, waiting taxi drivers, the whole 360°). Evidence (local
only): 3D Tiles top and orbits (Cesium ion), Street View panoramas along the forecourts (2020-09,
2024-08), the Google aerial F posted on 2026-12-03 16:49. Cameras: the after sheet
`/mnt/project-files/centralna-north/shots/centralna_after_4dec.jpg` used
`--cams="north:-1440,,530,0,40,110+east:-1400,,580,90,40,110"`.

## What the game drew, and why it read wrong
- South forecourt: one 154 m, 2 m hard wall (line 329, `barrier:wall:-1410:628`) round the car park,
  three narrow exits and a dead-end notch: F's car was trapped there (A3).
- North: the bus terminus' edges drawn as 1.5 m chain link (lines 417-420, 516); no taxis, nobody
  waiting.
- Ground: the station land drawn as ballast; car parks pure black asphalt next to near-white
  paving (~215 brightness levels apart; the real place ~35); generated billboards standing in the
  car parks and stacked inside each other.

## Truth by layer (short)
**(a) Levels.** The forecourts are at street level; the underpass stairs on the south frontage
(steps 665, 1667 at x -1441..-1415 and 1665 at -1375) go down to the tunnel under the Aleje,
inside 1 m balustrades (lines 434, 499): real, solid.
**(b) Edges.** South car park edge: planters and bollards at street level, a low granite kerb
(REPLACE line 329 with `island_edge`, places row `centralna-ring`). North terminus: low grey street
railings (`rail_street` by id, object_types VERSION 5).
**(c) Surfaces.** The hall's land is paving `#b0aeac`; car parks `#8a8783`, their aisles `#7f7c79`;
foot paths in the lots or on the station land toned with them; `lotkerb` lines (0.15 m,
`#aaa39e`) at the lot edges, open at driveways; bays along the whole frontage, none in taxi boxes;
13 masts on the granite frontage (tools/centralna_ground.py, stamp 3).
**(d-e) Structures and furniture.** North canopies and the taxi rank (centralna_north.gd).
**(f) Life.** Taxis waiting at the rank with drivers standing by (centralna_taxis.gd,
check_centralna_taxis.gd). The south car park keeps its parked row (16 cars); it leaves one car-wide
gap to the frontage at (-1406, 624), the rest of the frontage is reached by the driveways.
**(g) Night.** The masts' light pools on the frontage.

## Done
- #1276 edges (wall 329 rolls over, north fences become railings), #1281 taxis and north side,
  #1310 ground (stamp 3, the consilium fixes: tones, lot kerbs, boards out of the car parks via
  the index `lots` key), #1353 drive tests (check_stuck_spots: out through the parked row's gap
  over the old wall line, both fail with the wall put back; the long aisle east).
- Benches: south 135 → 131, east 107 → 105 draw calls.
- `tools/area_pass.py --at=-1420,610 --r=70 --check` after the pass: line 329 no longer flagged;
  left as leads: the tram stop railings on the Aleje (hard by hand, a known trap), wall 330 by the
  west car park, the A4 short lot edge by the stairs, platform 4884's missing type.
- Owed: phone check 15zzcentralna1 (look and night bench); a re-bake before the next store build.
- F: "okay" on the consilium ground (2026-12-03 20:00).
