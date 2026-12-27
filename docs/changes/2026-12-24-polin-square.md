- The POLIN museum has its real roof now: a smooth rise behind the big window, the winding cut across it and a glass edge all round. The Ghetto Heroes Monument stands on its black platform.
- Thirty houses round the museum in Muranów got their real colours, windows, loggias and chimneys.

## Backlog
- fixed: a plain house repainted by plan (shared.gd PAINT_ZONES) lost its wall colour again to the house types; its walls now keep it
- found: the square's ground (pale setts, parked cars, wider trees) follows with the shared map batch, tools/polin_ground.py
- added: summer and winter casts for a still-shot reel of the museum square (`game/data/still_reels/polin.json`, `polin_winter.json`, videos only), its street card, and new things in the reel's rig: `kite_sun`, the museum's summer stage and deckchairs, daffodils, a roof being cleared of snow
- found: the thirty houses add 0.8 MB to map sector s_-5_-4 and 0.6 MB to s_-4_-4 (recorded in tools/sector_weight.json); draw calls beside the museum 114 to 116
