- The minimap shows your route as one solid amber line, zooms out as you speed up, and has a smaller car mark that no longer hides the next turn. Its edge shows only where you are heading: the target, the main story star, and while driving free the two nearest story starts as small dots.

## Backlog

- fixed: the minimap route was a row of squares every 37.5 m (a "barcode") and the car's mark covered its first 100 m, hiding the turn
- fixed: the minimap kept one fixed reach (360 m); now 180 m slow, easing to 300 m at 110 km/h (`hud.mini_reach_for`)
- fixed: while a route is on, job places, services, "?" places and questline badges fade to 40 % (police, chasers, racers and the target stay full)
- fixed: the full map drew the route dotted and joined the car to a route on another road with a straight line; now a solid amber line, joined only within 30 m
- added: the next junction's dot on the minimap (from target_route.gd's one shared route), hidden under the car's mark
- fixed: the minimap's rim crowded at the 180-300 m zoom (job places pinned out to 700 m, the garage and every story start out to 1,500 m); now jobs and the garage show only inside the map, story starts beyond it become at most 2 small rim dots (7 pt, 1.5 pt NAV_OUTLINE ring, a white "!" for colour-safe mode, no glow: design system section 6; nearest first, one per 14° direction, none while a route is on), and with a route on the main star is pinned only when the route leads to it
- guard: check_hud `_check_minimap_route` (also `Hud.mini_rim_pick`: at most 2 rim dots, one per direction)
- guard (was): check_hud `_check_minimap_route` (reach grows 180..300 m, the line is cut at the rim, the junction dot shows at 60 m, the car mark stays within 11 pt)

## Decisions

- none: a look change inside hud.gd, the existing owner of the minimap drawing; no new owner, tier or budget

## Roadmap

- added: "Navigation: Balanced minimap (solid route line, speed zoom, small car mark)"
