- Kino Muranów's doors are no longer buried: the square in front of the cinema lies flat at the doors, the grand stairs either side are real stone flights with a solid parapet, a wide flight climbs from the cinema roof to the columns' terrace, and the fountain stands on its own level ground.
- The tall grey slogan wall opposite the Muranów tram stop is the low kerb round the shrub bed it really is.

## Backlog
- fixed: Kino Muranów, the cinema doors buried two thirds deep by the terrain grid's ramp (F, 2026-12-20)
- fixed: Kino Muranów, the side stairs drawn four times over (the site's stacked boxes, the bake's flight on the slope, a painted strip and a white balustrade line); the site now owns its flights and nothing else draws there
- fixed: the 2.4 m precast "STOLICA GRA" walls round the shrub bed east of ul. Andersa (two `types` entries, low_wall)
- found: Q1, Kino Muranów's side flights: the 2025 photo (crop of commons_08) shows three steel tube rails per flight (wall side, middle, parapet side); built with the solid parapet only, as F asked; one flag (`rails`) adds them
- found: Kino Muranów's main flight: OSM (807) and the grid's rise give 10 risers over 1.55 m; F remembered 15-18 steps from the square: built with 10 (the cinema roof is 5 m over the square, the main flight climbs from the roof)
- found: Kino Muranów's flight 282 (south of the cinema): OSM has 6 steps and a pram ramp, our ground rises only 0.16 m there, so it is 2 low steps; raising the south forecourt would take a raised floor ring
- found: Kino Muranów's south link door on al. Solidarności stays under the 12-14 m mound of the grid south-east of the south pavilion (not this change's floor)
- found: the shrub bed inside the new kerb east of ul. Andersa is still mown lawn; a hedge_low line (or the area's type) would make it the dense planting of the photo
- found: the new kerb is the palette's low_wall (a 0.5 m planter edge), solid like every line drawn 0.3 m or higher, so a car slides along it instead of riding over (the `sc R` class is not read by the game yet); island_edge (0.2 m) would ride over
- found: the bake's OSM flights (`_stair_flight`) and the kit's `kit_stair_flight` are two stair builders (TD-51)
- found: s_-4_-3's sector weight recorded on purpose in bytes: 3,111,615 (was 2,706,778, +15 %). Its ground piece grew 0.65 to 0.98 MB because the site's 13 floor rings draw the forecourt, the flights' feet and the fountain in 2 m (1 m) ground sub-cells instead of the 10 m grid, which is the fix for the buried doors; nodes 60 and pieces 42 (one fewer each), draw calls unchanged, nothing duplicated

## Roadmap
- ticked: "Landmarks: Kino Muranów whole complex" (the surroundings)

## Decisions
- none: the owners are the landmark part (`muranow.gd`), the facade kit (`kit_stair_flight`, a new part), map_builder's SUNKEN floors and a new table `SITE_FLIGHTS` of flights a site builds itself, used by the bake's flights, its painted steps and city_barriers; no pattern across systems beyond that table (docs/architecture/extending.md row)
