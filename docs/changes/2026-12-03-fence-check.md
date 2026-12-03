- Fences round schools, yards and offices now look like the black steel bars that really stand there, instead of grey wire mesh, and 65 of the longest street fences were matched to their photos (railings, site hoardings, fences between brick piers, a glass noise screen).

## Backlog
- fixed: F's "what is this fence for" in Powiśle (empty-ground thread, 2026-12-03). The 105 longest fences OpenStreetMap maps with no type, by footways and streets, were checked on Street View (Google Street View, images kept in the gitignored refs/fences): every one stands on the real street, so none was removed; the look the bake guessed was wrong for most. Root cause: v1's setting rule drew every school, playground and pitch fence as mesh panels, but 22 of 30 seen were steel bars. Rule `ctx_bars` (tools/object_types.py v6): a setting's mesh_panel away from an OSM pitch is bars_black (460 lines, 23 km); 65 lines typed by id from their photos (road_objects.json `types`, "fence check 2026-12-03"). Guarded by object_types `--selftest` (four new cases) and verify `postpasses` (the map must stay the rule's fixed point) and `overrides` (every id reached the map).
- fixed: the fence F pinned by the Powiśle footway: no street photo reaches inside that estate; the dotted square round the car in that shot is the see-through cut of the block in front, not a fence.
- found: the chain_link and fence_plain guesses are mixed too (of 32 seen: 10 steel bars, 9 site hoardings, 5 street railings, 4 wire netting, 4 other); no single rule fits, so they need the street sweeps, not a citywide retype.
- found: the palette has no green-painted bar fence (10 of the 65 photos); they are drawn as the dark bars for now.

## Roadmap
- added: "Fences: the guessed chain_link and fence_plain lines checked street by street"
