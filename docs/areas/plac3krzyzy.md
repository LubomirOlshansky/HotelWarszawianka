# Plac Trzech Krzyży: area truth map

Claim: the square round St Alexander's church, centre (-110, 560), from Książęca to Hoża and Wiejska.
F asked 2026-12-22 (a reel frame of the square: identify every house, make it alive, then one
before/after picture). Evidence (local only, never committed): refs/trzech_krzyzy, refs/tk_street
(Mapillary panoramas of 2025 and 2026), refs/tk_hoza, tk_south, tk_mok64, tk_pl16, tk_north (3D Tiles).
The 3D Tiles are older than the square's rebuild of 2023-25: shapes of houses come from them, the
ground does not. Camera: `--cam=-110.42,8.67,524.89 --yaw=1.28 --pitch=-20.50 --size=158.93
--camview=0 --season=summer --clock=13:27 --date=20260620 --nohud --no-circles`.

## What the game drew, and why it read wrong
- Lawns where the rebuilt square has flower beds; one tree in the park; tall fences; a red cycle path.
- Ordinary street lamps; nobody in front of the church.
- Ten houses as plain blocks at one height (24.1 m), several with the wrong roof.

## Truth by layer
**(b) Edges.** The park has a knee rail 0.4 m high, the monument's island too; ball bollards stand along the kerbs.
**(c) Surfaces.** Walks are pale concrete slabs; the cycle path by the ministry is grey asphalt.
**(d) Structures.** Houses: docs/landmarks/specs/ hoza_1, mokotowska_64, 67, 69, 71, 73, plac3krzyzy_16,
nowy_swiat_2, nowy_swiat_4, ksiazeca_6. The church, the office block and the ministry are unchanged.
**(e) Furniture.** 35 crozier lamps, stone flower tubs, benches at the stop.
**(f) Life.** A wedding before the church with a white car, people at the stop and at the café tables (summer).
**(g) Night.** The lamps light; plac Trzech Krzyży 16 is washed with light; the green roof letters on Nowy Świat 2.

## Build
- Ground: `tools/krzyzy_ground.py`, a stamped map pass (33 limes, rails, cycle path, slabs, lamps through
  `road_objects.json`). Owner: the map bake.
- Beds, bollards, tubs, people, café, wedding: `game/scripts/krzyzy_square.gd`, a row of `Places.TABLE`.
- Houses: `game/scripts/landmarks/krzyzy_houses.gd`.

## Done
Built 2026-12-22/23. F's words on the picture: pending.
