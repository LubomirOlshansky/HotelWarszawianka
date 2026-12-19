- Car parks you can drive into: painted rows follow the drives, a clear aisle and a turn-in at the street, and parked cars sit inside their bays. Many more car parks across the city have painted spaces.

## Backlog

- fixed: surface parking selection counted its own access drives as through roads (241 lots dropped, now 3)
- fixed: parked cars and painted bays could block aisles and traced courtyard walks (295 bay centres on service strips, now 0)
- fixed: rows now run along the service drive instead of the lot's own frame; gravel and paver lots keep their cars and get no bay grid
- found: 185 parked cars (5 %) have no free bay within 8 m and are dropped

## Roadmap

- ticks: "Empty ground" step 2 (car parks you can drive into) of the Astra 6.3 plan

## Decisions

- none: a bake rule and data change inside the lot bake's owner (tools/bake_lots.py, map_builder lot drawing); no cross-system owner, pattern, budget or gate rule changed
