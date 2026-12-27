- Dobra 55, the University of Warsaw's Faculty of Modern Languages beside the BUW library, now stands where there was an empty lot: a four-storey glass block with lime and green panels, louvre bands, a copper-green Dobra side and a glass corner blade.
- Nowowiejska 37A, the Staszic school's three-storey courtyard complex in Ochota, is now a real building instead of a small box.
- The Praga tram depot hall on Kawęczyńska, a long dark shed with skylight lanterns and arched tram doors, now stands in the game.
- The new Copernicus Science Centre research workshop on Wybrzeże Kościuszkowskie, a silver double-skin glass box, now stands in the garden by the river.
- Browarna 6 and the yard garage behind the Missionaries' house on Radna now stay on the map instead of being swallowed by the church site's footprint.

## Backlog
- fixed: Dobra 55 (OSM relation 5627370, about 7,900 m2) was missing from the map
- found: the raw OSM export behind centrum.json lacks four real buildings (Dobra 55 relation 5627370, ways 961531969, 136491717, 1043093383), not a bake rule: tools/bake_osm.py keeps relations and ways it is given; the export (tile_r0c1.json holds about half the buildings centrum.json has in its own area) was incomplete. Sites with an explicit zone polygon are the fix; a re-fetch of the export would drift the map
- found: the 3D Tiles still show the lot SW of the ring building empty while Street View 2026 shows the long Lipowa wing built; the model follows OSM and Street View
- found: tools/check_sites.gd needed a row so the old box inside the zone counts as replaced
- fixed: Nowowiejska 37A was missing from the map or drawn as a small box (raw OSM export gap, see the Dobra 55 change note)
- fixed: Kawęczyńska 16A was missing from the map or drawn as a small box (raw OSM export gap, see the Dobra 55 change note)
- fixed: Pracownia Przewrotu Kopernikańskiego was missing from the map or drawn as a small box (raw OSM export gap, see the Dobra 55 change note)
- fixed: Browarna 6 (OSM #2283 at -85, -753, an ordinary five-storey postwar osiedle Radna block with ground-floor shops and a red pitched roof already given by GUGiK LoD2, matching its twin Browarna 4 across Radna) and the one-storey yard garage behind Radna 14 (OSM #6967 / LoD2 #2757 at -75, -768) fell inside `church_misjonarze_radna`'s 3.0 m zone offset; chose fix (a) and narrowed that site's zone offset to 0.5 m so the map's own buildings and street-fronts dressing draw them without altering Dom Księży Misjonarzy.
- fixed: srodmiescie.gd's extends chain passed 30,000 lines with the new facade kit parts (tools/check_architecture.py rule 5); MDM, Plac Zbawiciela and Osiedle Latawiec moved into their own part landmarks/mdm.gd with no line changed (site_parity: 4 sites same)
- fixed: the kit sampler's new samples (Dobra 55, Nowowiejska 37A, Kawęczyńska 16A, Pracownia) stood on top of each other and of the Atlas samples (271 z-fights); each now has its own stretch of the street

## Roadmap
- ticked: "Landmarks: missing real buildings (Gemini lane)"
