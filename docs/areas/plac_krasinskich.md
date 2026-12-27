# Plac Krasińskich: area truth map

Claim: the square before the Warsaw Uprising monument, centre (-1225, -1680), with Długa and Miodowa down to
Schillera. F asked 2026-12-22 (a reel frame: identify every house, make it alive, then one before/after
picture). Evidence (local only, never committed): 3D Tiles, the 2025 orthophoto, Mapillary photos of 2016 to
2026 (refs/kr_*). The 3D Tiles are older than the relaid square: shapes of houses come from them, the ground
comes from the orthophoto. Camera: `--cam=-1242.09,5.44,-1682.77 --yaw=9.53 --pitch=-31.00 --size=161.96
--camview=0 --season=summer --clock=12:47 --date=20260828 --weather=clear --nohud`.

Tone: this is a place of memory. No jokes, no joke signs near the monument.

## What the game drew, and why it read wrong
- Slabs too high and narrow, steps in the wrong direction, a plaster wall where the planted bed has a kerb.
- Red cycle strips the street does not have, white walks across the square, an empty square.
- A black car park behind the court where there is a sand lot under trees.
- Eight houses as plain blocks.

## Truth by layer
**(b) Edges.** A low granite kerb round the bed; ball bollards along the kerbs.
**(c) Surfaces.** The square is grey setts, pavements pale slabs, carriageways dark setts, the lot behind the court sand.
**(d) Structures.** docs/landmarks/specs/ pomnik_powstania, komora_celna, dluga_red_row, dluga_19, dluga_22,
schillera_4, miodowa_23, miodowa_26, swietojerska_9. The court and the IPN: sad_najwyzszy (its own pull request).
The palace and the Field Cathedral are outside the frame and unchanged.
**(e) Furniture.** Nine cast-iron lamps, 17 kerb posts, parked cars along Długa.
**(f) Life.** A school group with its guide, people with flowers at the steps, passers-by, pigeons.
**(g) Night.** Four warm up-lights before the bronze, candles, the street lamps.

## Build
- Ground: `tools/krasinskich_ground.py`, a stamped map pass. The sand lot: `SURFACE_FIXES` in `tools/bake_lots.py`.
- People: `game/scripts/krasinskich_square.gd`, a row of `Places.TABLE`.
- Monument and houses: `game/scripts/landmarks/plac_krasinskich.gd`.

## Done
Built 2026-12-23. F's words on the picture: pending.
