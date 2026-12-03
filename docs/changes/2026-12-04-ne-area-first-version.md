- The map now reaches north to Arkadia's line: New Town's north end, the fountain park and the Vistula boulevards, and Praga round Dworzec Wileński, Ząbkowska and Koneser (first version: streets, crossings, courtyards; buildings get their own models next).

## Backlog
- fixed: rail_covers found the Zawiszy and Żelazna decks by group number, so any bake with more bridges took the wrong deck off (a railway bridge at 1452, 1225); now found by place
- found: the new area's fences are untyped (fence default share 10.1 %, ratchet raised on purpose); fence census next
- found: bake_street_pois places scooters greedily over the whole map, so new ground moves a few far ones; the graft keeps main's away from the corner
- found: FALL at Zygmunta Słomińskiego (-1658, -2733), a 1.5 m drop at the new north-west edge (check_walk); fix or fence it before any store build
- found: fence-default ratchets raised for the new area (10.2 % fence, 12.0 % all); ratchet them back down after the new area's fence census
- found: phone bench (iPhone, A56, Nothing) owed for the new area before a store build

## Roadmap
- ticked: "Map: the north-east corner up to Arkadia's line" (first version; dressing and models follow docs/design/ne-corner.md)
