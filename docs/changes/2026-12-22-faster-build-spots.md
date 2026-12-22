- The game loads a little faster again: finding the footpaths, the tram stops and the rescue roofs, and drawing the shop signs, takes less than half the time.

## Backlog
- fixed: the launch tested every footpath against every point of the river, every tram stop line against every piece of track, and the ground's height under every roof cell. Each now asks the cheap question first (a box round the water or the track; the roof before the ground), and the shop signs' glow is written into the picture's bytes (pedestrians.gd, trams.gd `_find_halts`, rescue_places.gd `flat_roof`, storefronts.gd `_draw_line`)
- fixed: a footpath near (-1597, -1262) had no walkers: the engine's `Geometry2D.is_point_in_polygon` put its middle inside a pond 2.5 km away. The box answers first now
- found: `Geometry2D.is_point_in_polygon` can be wrong for a point far from the shape, so a caller should test the shape's box first; about 100 calls in game/scripts have not been looked at for this
- found: what is left in a headless build is a long tail of 0.15 to 0.35 s parts (the minimap's mesh, Patelnia, the park details, the trains, the police, the easter eggs, the job stands); fewer shader pipelines (TD-48) comes before them

## Evidence
- Cloud, headless, prebuilt city, 4 cores, one run each on the same head: city built in 12.4 s before and 9.8 s after; footpaths 1,110 to 324 ms, tram stops 667 to 25 ms, mission roofs 785 to 354 ms, shop signs 377 to 310 ms. Phones not measured.
- The stops, the 239 roofs and the sign picture are the same as before, compared by hash; the footpaths differ by the one above.
- Guards: `check_water.gd` (every dry footpath is walked, by a plain count), `check_tram_fleet.gd` (every platform and road stop line by a track is a stop), `check_parodies.gd` (a sign line's bytes against the plain drawing). The roofs' tests only changed order, so they got no new guard.
