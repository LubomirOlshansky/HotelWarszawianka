# Rondo Radosława and Arkadia: area truth map

Claim: the roundabout (centre about (-2850, -2295)), its corners, and the plaza before Arkadia. F asked
2026-12-22 (a reel frame of the place: identify every house, make it alive, then one before/after picture).
Evidence (local only, never committed): refs/radoslawa, refs/rd_* (3D Tiles), refs/mly (Mapillary, 2020 and 2026).
The 3D Tiles are older than Forest and the Burakowska flats: those two come from street photos.

Cameras, both with `--camview=0 --nohud --prebuilt --game-clock --clock=14:12 --date=20261219 --weather=clear`:
- F's frame: `--cam=-2820.07,6.09,-2262.00 --yaw=223.11 --pitch=-42.75 --size=411.61`
- Arkadia as the hero: `--at=-2760,-2430 --yaw=0 --pitch=-32 --size=170`

## What the game drew, and why it read wrong
- The red-towered estate, the Burakowska flats, the hotel and the old house were plain blocks at one height.
- A handful of trees where the roundabout stands in a wood; a black garage drive 15 m wide under Babka.
- A bare pole for the flag mast; Arkadia's roof was a dark deck of parked cars to its very edge.

## Truth by layer
**(b) Edges.** Posts along the kerbs and round Arkadia's plaza; no hoarding on the lawn any more.
**(c) Surfaces.** The plaza is pale slabs with diagonal bands; its service way runs on the same paving.
**(d) Structures.** docs/landmarks/specs/ radoslawa_osiedle, burakowska_16, klopot_hotel, burakowska_yard.
In `landmarks/skyline.gd`: the flag mast is a white braced pole on a V base; Babka has gravel roofs with plant,
and its balcony row on the avenue; Arkadia's entrance hall has a pale fan roof with dark glass gables, a round
glass dome and plant boxes, and its parked cars start behind them.
Dzika 6 left the Dekalog estate, which it was built as before: that estate is five slabs.
**(e) Furniture.** The memorial court of the insurgents, plain and quiet; scooters by the crossings.
**(f) Life.** People at the stops, crossings and on the plaza; a garden bar's white tent; rows of parked cars.
**(g) Night.** Flats' windows, the hotel's floodlit walls and its blue name.

## Build
- Ground: `tools/radoslawa_ground.py`, a stamped map pass. Owner: the map bake.
- Posts, court, plaza, people: `game/scripts/radoslawa_square.gd`, a row of `Places.TABLE`.
- Houses: `game/scripts/landmarks/radoslawa.gd`.

## Done
Built 2026-12-23. F's words on the picture: pending.
