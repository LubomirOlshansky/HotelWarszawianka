- Traffic lights now show the phase of the junction they stand at.

## Backlog
- fixed: SF-01 (S2), later map edits shifted signal poles onto other junctions' light cycles. The final map pass now gives each head a local compatible stop line and the map check verifies it.
- found: 32 real signal heads have no clear approach and are left unbound; they show only their painted housing (two painted lenses, no lit red/amber/green, no halo) where before they cycled a far junction. 18 axis (Rondo ONZ/Prosta, Nowy Świat x3, Leszno, Rondo Waszyngtona x2, Grzybowska x4, Wronia x2, Plac Krasińskich x2, a secondary link x2), 10 no stop (Nowy Świat x3, Leszno, Targowa x2, and Marszałkowska x4 at (-1008,34) to (-935,150) by Plac Defilad, inside the first-10 area: the Marszałkowska road design rebuilt the zebras and the graph has no stop line within 30 m there), 4 level (Rondo Czterdziestolatka, Chałubińskiego, Towarowa x2 by the deck). Each wants a graph stop line or a reviewed override (street furniture plan PR 4/6).
- found: owed before the next full raw re-bake on the Mac: run it once with this branch's bake_osm and show (a) game/map/centrum.json equals the committed file and (b) the top-level keys gain no unrecorded `signal_sources` (record it in check_map_data on purpose if it stays).
- found: SF-02 a stop post inside a shelter's footprint and a second D-15 beside the shelter's own (street furniture plan PR 7)
- found: SF-03 the light bake puts a 1.2 m arm offset on centred lanterns and KP croziers; suppressed lamps still light (plan PR 3)
- found: SF-04 ordinary lamps face a coordinate hash and gap-filled lamps skip historic styles (plan PR 3)
- found: SF-05 Tamka's corner name plates differ between the full map and the phone index (Dynasy × Zajęcza) (plan PR 8)
- found: SF-06 tram support clearance searches one 8 m cell; tram masts and lamps are placed independently (plan PR 6)

## Decisions
- ADR-0045
