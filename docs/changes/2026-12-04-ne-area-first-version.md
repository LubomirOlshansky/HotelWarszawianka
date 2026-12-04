- The map now reaches north to Arkadia's line: New Town's north end, the fountain park and the Vistula boulevards, and Praga round Dworzec Wileński, Ząbkowska and Koneser (first version: streets, crossings, courtyards; buildings get their own models next).

## Backlog
- fixed: rail_covers found the Zawiszy and Żelazna decks by group number, so any bake with more bridges took the wrong deck off (a railway bridge at 1452, 1225); now found by place
- found: the new area's fences still want a census (object_types v5 types most of them: fence default 8.7 %, under the 9.1 % ratchet)
- fixed: the area is put on main's map: main's later passes re-run, main's elements kept away from the corner and its seam band, main's raster pixels outside the re-bake windows (graft_proof against main: five pass counters only)
- found: the bake chain does not reproduce main's map exactly (a few edges, tree records, light phases; tools/diff_map.py); the graft keeps main's
- found: bake_street_pois places scooters greedily over the whole map, so new ground moves a few far ones; the graft keeps main's away from the corner
- found: FALL at Zygmunta Słomińskiego (-1658, -2733), a 1.5 m drop at the new north-west edge (check_walk); fix or fence it before any store build
- found: phone bench (iPhone, A56, Nothing) owed for the new area before a store build

## Roadmap
- ticked: "Map: the north-east corner up to Arkadia's line" (first version; dressing and models follow docs/design/ne-corner.md)
