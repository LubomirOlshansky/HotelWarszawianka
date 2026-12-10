- Warsaw's map data now knows its real shops, cafés, banks, filling stations and parcel lockers, every chain under its own parody name (Biedronix, Żubr, Membank, Skrytkomat and 60 more); their fronts come next, built into the buildings.
- Plac Zbawiciela: the frog-green corner shop no longer hangs on the church.

## Backlog
- fixed: a triple corner's made-up corner sites skipped the landmark test, so the wall ray hung a Frogs on Plac Zbawiciela's church; the wall the ray finds is now tested (storefronts.wall_ok), guarded in check_parodies
- found: fronts, lockers and chain signs need baked wall slots and an element library before anything is drawn (approach doc, F 2026-12-10); the lockers are data only until then
- found: the corner pilot (one recognisable corner, Targowa 24 has Biedronix, two Frogs, a bakery, a pharmacy, a Fee-o-Mat and a Skrytkomat within 80 m)
- found: Overpass refuses this project's addresses; OSM now comes from Geofabrik's extract (tools/osm_commerce_cut.py)

## Roadmap
- added: "Living city phase 2: commerce layer and chain catalogue (fronts in buildings next)"

## Decisions
- ADR-0037
