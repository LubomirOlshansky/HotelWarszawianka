- The game loads a little faster once more: placing the crowds on the squares no longer searches every pavement in the city.

## Backlog
- fixed: each of 89 groups of people walked every footway of the city in 2.5 m steps to find the ones within 36 m, the largest single part of the build. The footways now lie in a 64 m grid (crowds.gd `_foot_near`)
- fixed: a box poured into a mesh set its colour and UV at each of 36 corners; now once a box (models.gd `box_face`, shared by props.gd `obox`): 55,000 boxes at a launch
- fixed: the neon signs' atlas is lit in bytes like the shop signs' (neon_signs.gd `light`, one writer for both)
- fixed: the wild boars' 13 parks each made every footway of the city into points again; now once for all (dziki.gd `setup`)
- fixed: every ground height in the centre walked all 101 sunken places (stairs, ramps, quays); they lie in 32 m cells now (map_builder.gd `sunk_floor`), which also serves the car's own ground reads
- found: shader pipelines (TD-48), measured one by one: a vertex layout with a second UV or bones, or another kind of StandardMaterial3D, costs a pipeline (two with shadows); a MultiMesh, an index or no shadow costs none. About 15 of today's 94 could go by giving the glow, foliage and poster meshes one layout and merging the unshaded materials, not the 65 the plan hoped for. It helps the first launch only, so it waits for the phones' numbers

## Evidence
- Cloud, headless, prebuilt city, one run each: city built in 9.6 s before and 8.1 s after. Phones not measured.
- After merging main and with the last two fixes, main and this branch in turn: 19.7 and 24.2 s against 16.3 and 13.9 s (a busy machine, so the spread is wide). The boars' step alone: 2.76 s to 0.85 s, the same routes and heights by hash.
- Same by hash before and after: every crowd site's spots, the neon atlas, the shop signs' atlas; 20,000 random boxes (turned, flat, mirrored) have the same arrays.
- Guards: `check_crowds.gd` (the grid finds every footway the plain walk finds), `check_parodies.gd` (the signs' bytes against the plain drawing), `check_quay_walls.gd` (the cells find what a walk over every sunken place finds, also after one is added or dropped; it fails when the cells are not made again, or not made before the streamer's thread can ask).
