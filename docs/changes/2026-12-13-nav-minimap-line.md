- The minimap shows your route as one solid amber line, zooms out as you speed up, and has a smaller car mark that no longer hides the next turn.

## Backlog

- fixed: the minimap route was a row of squares every 37.5 m (a "barcode") and the car's mark covered its first 100 m, hiding the turn
- fixed: the minimap kept one fixed reach (360 m); now 180 m slow, easing to 300 m at 110 km/h (`hud.mini_reach_for`)
- fixed: while a route is on, job places, services, "?" places and questline badges fade to 40 % (police, chasers, racers and the target stay full)
- fixed: the full map drew the route dotted and joined the car to a route on another road with a straight line; now a solid amber line, joined only within 30 m
- added: the next junction's dot on the minimap (from target_route.gd's one shared route), hidden under the car's mark
- guard: check_hud `_check_minimap_route` (reach grows 180..300 m, the line is cut at the rim, the junction dot shows at 60 m, the car mark stays within 11 pt)

## Decisions

- none: a look change inside hud.gd, the existing owner of the minimap drawing; no new owner, tier or budget

## Roadmap

- added: "Navigation: Balanced minimap (solid route line, speed zoom, small car mark)"
