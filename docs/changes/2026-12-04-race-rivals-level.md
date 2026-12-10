- Settings → GAME has a new Race rivals choice (Luzik / Normalnie / Ostro): easier rivals drive slower with no catch-up, harder ones race a clean day with fewer mistakes and sharper launches.

## Backlog
- fixed: ROADMAP "Race difficulty option": a player setting for the six rivals, the final and the street meet's club (not the guided first race, not Kebabulo's story race)
- found: the Fable critique showed that raising a harder rival's corner grip would pass the car's own 19 m/s² once traffic.gd's corner effort (× 1.15) is on, and that the catch-up undid most of an easier ease; HARDER now never raises the share or grip, and EASIER takes the catch-up off
- found: the race bench takes only `ease` in its spec, so it cannot yet race a HARDER profile; a `level` key there would let the Skill ladder mark be measured per level

## Roadmap
- ticked: "Race difficulty option (F, 2026-11-13, later): easier / harder rivals by skill, after step 6a"

## Decisions
- none: a new player option whose default (Normalnie) is the race as before; it plugs into the existing owners (settings.gd, ladder.gd's ease) and keeps the car's limits that check_ladder already guards
