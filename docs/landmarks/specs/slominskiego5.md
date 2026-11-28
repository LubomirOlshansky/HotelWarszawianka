# Słomińskiego 5: spec

Site key `slominskiego5` (new 2026-11-28; `_find_slominskiego5`, `_build_slominskiego5` and the modern-flats builder in `game/scripts/landmarks/muranow.gd`). Reference only, never shipped: the 3D view (tools/tiles3d/render.mjs, 2026-11-28) and Street View stills in the working copy's gitignored `refs/slominskiego57/`. Built by the facade recipe (docs/design/facade-kit.md section 9): lean kit parts on the faces the player sees, the tower skin elsewhere.

## 1. Identity

1. A long white 18-storey block that bends along Słomińskiego, with a gate through it.
2. At its east end a taller tower on a blue glass base with a blue glass band at the crown.
3. White balcony bands on every floor of the south side.

## 2. Massing (the mapped parts against the 3D view)

Five mapped parts in the box (-2125, -2592) to (-2020, -2520): the bent block of 57 m (39 corners), the piece over the gate (from 16.5 m up), the towers of 67 and 73 m, a 24 m piece.

3D check: refs/slominskiego57/3dtiles/slominskiego57_top.png 2026-11-28, with the eight orbit views and the LoD2 roof levels (`tools/massing_parts.py -2125,-2592,-2020,-2520 --heights`).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| east tower | part at -2049, -2571, h 73 m, 34 x 27 m | the tall end, 23 storeys, blue glass at its foot and crown; LoD2 roofs 70 to 76 m | match |
| tower shoulder | part at -2043, -2562, h 67 m, 35 x 24 m | a step beside the tower; LoD2 roof 64 m | match |
| bent block | part at -2089, -2549, h 57 m, 42 x 41 m | the bent block of 17 storeys over a gateway; LoD2 roofs 56 to 58 m | match |
| piece over the gate | part at -2078, -2561, h 57 m, 25 x 12 m | joins block and tower above the gateway; LoD2 roof 57 m | match |
| small piece | part at -2092, -2529, h 24.1 m (OSM tag), 9 x 7 m | a stair house by the yard, LoD2 37 m on 16 m2 | differs: 34 m2 behind the block, kept at the map's height |
| garage podium | part at -2111, -2536, h 8 m, 41 x 33 m | a garage deck with a garden | not ours: under 10 m, the city draws it |

## 3. Facade, base to top

- **North faces of the block**: `kit_shop_band`, a ledge, bare `kit_casement` in 3.3 m bays on every floor.
- **South faces of the block**: a `kit_balcony_run` (solid white rail) on every floor of faces of 6 m or more, over the punched skin.
- **Towers** (60 m and over): all S_PUNCHED skin, with the blue S_GRID glass round the first 19.6 m and the top 6.2 m.
- **Gate**: the part over it starts at 16.5 m with a shaded soffit.

## 4. Roof

Flat roofs with a parapet and a plant room on every part large enough.

## 5. Colour and material

Wall #eeede8, balcony fronts #f4f3ee, blue glass #4f79ad, roof #8d8f8e. Materials: M_STONE, M_PANE, M_SKIN S_PUNCHED and S_GRID.

## 6. Ground and night

The street is the map's; the gate piece collides by its mapped outline. Car collision round every part (`_collide`). Night: each pane and each shop bay lights by its own chance (M_PANE); skin faces light as the punched skin does. No lamp, no new material, no draw call, no shader change.

## 7. Detail level and budget

L3. 4723 triangles, budget 6000 (check_mesh_quality BUDGET `slominskiego5`), set before the build. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| S5-1 | prisms | 5 parts, 24 to 73 m | the mapped outlines | M_STONE / M_SKIN S_PUNCHED | the bent block and the towers |
| S5-2 | kit_casement | 1.6 x 1.5 m, 3.3 m bays | north faces of the block | frame #eeede8, M_PANE | windows lit one by one |
| S5-3 | kit_balcony_run | face long, 1.1 m deep | south faces of 6 m or more | solid rail #f4f3ee | the white balcony bands |
| S5-4 | prisms + skin | 19.6 m base, 6.2 m crown | the two towers | M_SKIN S_GRID #4f79ad | the blue glass base and crown |
| S5-5 | soffit | gate 16.5 m tall | the gate piece | M_STONE | the gate through the block |
