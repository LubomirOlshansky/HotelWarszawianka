- During the Nocny spot race the other racers show on the big map too, as coloured dots; off screen they wait at the map's edge.

## Backlog

- fixed: F's build 21 playtest (21 Dec), the full map drew no meet racers (only the minimap had them); it now reads the same list (hud.quest_dots) and pins off-screen racers inside the edge (hud.full_quest_mark)

## Roadmap

- ticks: "Night meet Phase A: active, fast, fair (A1 bugs, A2 shared finish, A3 no standing, A4 race gaps, A5 drag timing)"

## Decisions

- none: one producer (street_meet.gd -> hud.set_quest_dots) and two readers; the map-marker registry's layers stay unchanged
