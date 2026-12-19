- Asphalt car parks have painted bays in clean, closed rows that stop short of fences and trees, and a courtyard by Marii Konopnickiej has kerbed lawns, paths to the doors and driveways traced from the aerial photo. Car parks in the new north-east area get bays too, and car parks shine and hold puddles in the rain.
- Tree trunks have been cleared from footways, cycleways and zebra crossings across the city. Crowns can still shade the paths.

## Backlog

- fixed: 107 surface car parks, the north-east area's included, get whole 2.5 x 5 m bays in closed rows of at least four (2,816 bays, 167 rows), lined up with the parked cars; gravel and paver lots keep unpainted rows
- fixed: trees standing in the middle of a car park move to its edge (114) or go (37). Cars hitting a fence or trunk go (18)
- fixed: path clearance moved 4,369 trees and removed 309 across the city. The smoke check also covers traced courtyard walks
- fixed: the procedural courtyard lawn from grounds.bin is switched off (F: ragged and too bright); only traced, kerbed lawn beds are green
- fixed (Astra 6.3 review, 13 Dec): the lot bake used an outline without the north-east rectangle (0 lots there, now 7); the traced Konopnickiej box paved over a mapped pitch (kept now, also in far proxies); car parks had no rain puddles or reflections (bake_water now rasterises them). Each has a regression check (check_lots, check_ground)
- fixed: the first CI bake of #1343 failed because the cloud worktree baked lots against a stale LoD2 pack (3 Dec, not map pack 3). bake_lots.py and check_lots.py now refuse to run unless game/map matches tools/map_pack.json hash for hash
- found: OSM has no surface tag on many lots (Konopnickiej was gravel in 2019, stays asphalt)
- found: lawns need tracing per block from the orthophoto; only one block (x 44, z 585) is done

## Roadmap

- added: "Empty ground: trace kerbed lawns, paths and driveways block by block once F accepts the Konopnickiej proof"
