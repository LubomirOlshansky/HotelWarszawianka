- Low walls, tram-stop railings and stair balustrades no longer stop the car dead: anything 1.2 m or lower with no drop, water or bridge edge behind it now breaks like a fence when you drive through it.

## Backlog

- fixed: Thin low hard things trapped players (F, 2026-12-03). The bake (tools/object_types.py v6, `soft_low`) classes S every barrier line of class H standing 1.2 m or lower by its setting height `hs`, unless its hazard is a drop, water, a deck or the railway, its type is a guard rail, parapet, deck or waterfront railing, it is a landmark site's own look (Plac Zamkowy) or another thread's lines (Plac Defilad's south-west corner). 729 lines, 21.4 km: tram railings 10.7 km, housing-yard walls at 1.2 m 7.1 km, stair balustrades 3.6 km. 198 low lines stay hard on purpose (one tram stop's railing because breaking it traps the car). The game now breaks S walls and stair balustrades as it breaks S fences (12 % of the speed a panel, stone debris), so both city paths read the bake's class alone.
- fixed: The defect class is counted over the whole map: `python3 -I tools/object_types.py --low-hard` and check_map_data.py "low hard" (730 lines before, 0 after).
- found: Walls that were already S (0.6-1.2 m, 2.6 km) break now too, as the build plan's item 8 planned; the walls look has no broken look for a wall yet (debris flies, the wall stays drawn, as every fence does under the default classic look).
- found: 42 hard lines OpenStreetMap maps at 1.2 m or lower (`h`, not `hs`) keep their class; a masonry smash sound and "wall" smash lines are still missing (the metal fence's sound plays).

## Roadmap

- added: "Driving: low walls, tram railings and stair balustrades break (no trap under 1.2 m)"
