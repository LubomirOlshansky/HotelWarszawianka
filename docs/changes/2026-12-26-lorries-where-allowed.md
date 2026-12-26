- Long-haul lorries keep to the streets where Warsaw really lets them: the riverside road, Towarowa, Okopowa, Słomińskiego and the big roads of Praga. The centre, Most Łazienkowski and Aleja Waszyngtona are closed to them, as in life.

## Backlog
- found: traffic deeper than 15 m in a tunnel is not drawn but keeps its collision boxes, so a player who drives in could hit something unseen (all traffic, read in the code, not played)
- found: `lorries.gd` `can_turn` tests the middle lane only; a lorry in the inner lane turns tighter
- found: in the view from behind the car (DEV) lorries stop being drawn at 120 m
- found: a lorry stays level on ramps

## Evidence

- Source of the zones: the City of Warsaw's map of weight limits (zdm.waw.pl, "Mapa ograniczeń tonażowych", served by mapa.um.warszawa.pl), themes C5 (over 5 t) and C10 (over 10 t), bans round the clock; read 2026-12-25 (10 KB, public city data). Simplified to 3 m, kept as rings in `game/data/lorry_roads.json`.
- Single signs from OpenStreetMap (ODbL), where the source is the sign itself: Most Łazienkowski with Aleja Armii Ludowej 10 t (B-5); Wioślarska northbound under Most Poniatowskiego 5 t (way 406718922, B-5 with a plate whose text is not recorded, so it is read as closed).
- Lorry roads: 31 km (more than 40 km before). Not simulated: the ban on lorries over 16 t at 7-10 and 16-20, which a C-16 pass lifts.
- `check_lorries` fails when the zones are missing, when a lorry road lies in one, when a lorry could turn into a closed street, and when its only way on is a turn it can't make (a review of #1981 found that near the map's edge; fixed here).
