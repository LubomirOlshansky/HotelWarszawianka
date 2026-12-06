- The police escort to the hospital no longer crawls at walking pace when a car gets between you and it.

## Backlog
- fixed: police part two E1 (escort) failing 2 of 3 runs on main. Root cause: "Almost empty"
  traffic still keeps at least 6 town cars. When one drove between the player and the escort, the
  escort slowed down to wait for the player (lead over 25 m) and slowed the car too, so all three
  crawled at 11 km/h; that happens in play as well. police.gd now holds the escort's pace while a
  car is between them (ESCORT_BETWEEN, `_cars_between`; the status line counts them). Guards:
  check_police "escort, a car between" (fails on the old rule), and E1 runs with the new
  `--traffic=none` (no town cars), passing 3 of 3.
