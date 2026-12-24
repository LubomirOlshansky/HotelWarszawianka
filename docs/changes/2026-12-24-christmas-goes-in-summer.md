- The Christmas trees, the ice rink, the markets and the festive lights now leave the city after 14 February, like the real ones. Switch the season to Winter and they come back.

## Backlog
- fixed: the Christmas set (Plac Zamkowy's tree, light basilisk and light figures, the Rynek's rink, stalls, canopy, market crowd and horse cab, the market on Plac Defilad, Pasaż Wiecha's lights, Krakowskie's garlands and chandeliers, the garland over the doors of the EMPIRYK pavilion) stood all year, in summer reels too, with its colliders and its people
- found: Plac Defilad's car park is empty in summer: the map clears its parked cars, trees and lamps for the market
- found: the Rynek is bare in summer: the eight white octagon parasols and the white tents are not built (docs/areas/rynek.md)
- found: still festive in summer: the Christmas window among the Domy Towarowe screen's loops, the JARMARK board by the TR site, the bare winter oak on Plac Zamkowy
- found: the far city's low-detail blocks (proxies) are baked with the Christmas tree and the stalls, so from far away a few grey boxes can show there before the near city loads
- found: check_stream_race.gd run with a renderer (the cloud's software Vulkan, not the usual headless run) hung for good in one of five runs: the main thread waited in `_join_worker` for the worker's load of s_3_-2 while the check made and freed meshes; cause not looked for

## Evidence
- Prebuilt city, 24 December, same camera before and after: 0 pixels differ on the Rynek, Plac Defilad, Pasaż Wiecha and Krakowskie by day, 61 on Plac Zamkowy (the clock's hands).
- check_solids S7: the set's solid and drawn faces stand at Christmas, are gone after it and come back, runtime and prebuilt.
- check_stream_race: the season switched far away and while the sectors load on the prebuilt city; the set is wholly there or wholly gone (a ray at car height, the roof grid, every node).
- Bench on the Rynek at Christmas, main pass 54 -> 55 draws, shadow pass 29 -> 30; in summer 53 and 29.
- Played: drove over the tree's spot on Lato, flipped the map's snowflake to Zima and back, 0 engine errors.
- check_streaming identity (local only, long red on main, see the BACKLOG): 1071 differences here, 1074 on main before this change; every one here is on main too, with the same numbers.
