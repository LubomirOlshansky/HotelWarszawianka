- Railway: at Warszawa Ochota the white jagged slope between Aleje Jerozolimskie and the tracks is gone: a concrete retaining wall holds the pavement, with a grass bank below it where the wall stands back from the tracks.

## Backlog
- fixed: railway: the cutting's banks (rail_cut.gd) came from the 10 m grid's blur and ran 8-11 m wide, past OSM's real retaining wall and parapet along Aleje Jerozolimskie (1-8 m from the tracks). The pavement's paving and a footway's ground profile were draped down the bank as a white jagged "landslide" (F, build 20 M2 item 3). A mapped wall (OSM `wall`, or a concrete `parapet` fence) running along a bank now ends it: grass from the floor's edge to the wall's foot (1 m up per 1.6 m out, the wall at least 2 m high), then the wall to the rim, its face at the mapped line; within 1-2 m of the floor's edge the face moves to the edge. The grass below the wall is held by it, so no approach or footway lifts terraces into it
- added: tools/bake_sectors.py puts the walls near the cut's boxes in the index as `cut_walls` (60 walls, 6.9 KB of a 13.2 MB index.json; the index builds the cut, the lines are per sector)
- added: check_rail_cut step 10: behind every mapped wall over a bank the ground is level (within 1 m over 2.5 m, measured behind the drawn wall's top band). Gated at Ochota (15 sloped samples without the walls, 0 now); elsewhere counted: 6 samples where a bank runs over a short garden wall or two walls stand one behind the other
- backlog: check_rail_cut step 10 counts 6 samples outside Ochota where a bank still runs past a mapped wall, ungated: a short garden wall on the bank (-2121, 831), two walls one behind the other, and stone walls west of Plac Zawiszy (-2495, 1008), (-2758, 1110); trace them against photos before gating the whole cut
- found: a siding's butt end west of Plac Zawiszy (-2527, 967) leaves a 3 m floor pocket 1.5 m deep by its wall

## Roadmap
- added: "Railway: cutting banks end at the mapped retaining walls (docs/design/rail-network.md)"

## Decisions
- none: a rule inside rail_cut.gd's banks; the owner is unchanged
