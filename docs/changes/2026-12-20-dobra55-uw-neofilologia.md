- Dobra 55, the University of Warsaw's Faculty of Modern Languages beside the BUW library, now stands where there was an empty lot: a four-storey glass block with lime and green panels, louvre bands, a copper-green Dobra side and a glass corner blade.

## Backlog
- fixed: Dobra 55 (OSM relation 5627370, about 7,900 m2) was missing from the map
- found: the raw OSM export behind centrum.json lacks four real buildings (Dobra 55 relation 5627370, ways 961531969, 136491717, 1043093383), not a bake rule: tools/bake_osm.py keeps relations and ways it is given; the export (tile_r0c1.json holds about half the buildings centrum.json has in its own area) was incomplete. Sites with an explicit zone polygon are the fix; a re-fetch of the export would drift the map
- found: the 3D Tiles still show the lot SW of the ring building empty while Street View 2026 shows the long Lipowa wing built; the model follows OSM and Street View
- found: tools/check_sites.gd needed a row so the old box inside the zone counts as replaced

## Roadmap
- ticked: "Landmarks: missing real buildings (Gemini lane)"
