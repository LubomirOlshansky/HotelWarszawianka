## Backlog
- fixed: railway: beta tester on build 20 (F 19 Dec), "the train drove over a bridge in Wola instead of under it". The bridge is the Towarowa-Grójecka slab at Plac Zawiszy (Wola's corner): before #1464 one outer track ran at 13-14.4 m, the slab's own level, at (-2375, 962), so its trains rode on the bridge. #1464 (the covered way, merged 10 Dec, after build 20 was cut) removed that; build 21 has it. Every train traced on main over 40 simulated minutes, both city paths: no track or running car is at or over a street's or path's deck anywhere
- added: check_rail_network OVER: a street's or path's deck (not the railway's own) at the track's height or less than a train's height (4.4 m) under it, on the walked tracks and on the running trains' cars; any one fails. CLEAR counted only gaps over 0.5 m, so a train riding on a bridge had no guard. On the pre-#1464 map it reports 3 m at (-2375, 962); on main 0. `MapBuilder._decks_at(..., skip_rail)` leaves out the railway's own decks for it

## Decisions
- none: a guard in an existing check
