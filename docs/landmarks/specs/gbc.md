# Gdański Business Center: spec

Site key `gbc` (`_find_gbc`, `_build_gbc` in `game/scripts/landmarks/skyline.gd`). Version 2, 2026-11-28 (facade-recipe thread): the blocks were pale blue ribbon skins with white bands; they are a graphite frame with green-grey glass. Reference only, never shipped: the 3D view (tools/tiles3d/render.mjs, 2026-11-28) and Street View stills in the working copy's gitignored `refs/gbc/`. Built by the facade recipe (docs/design/facade-kit.md section 9): lean kit parts on the faces the player sees, the tower skin elsewhere.

## 1. Identity

1. A 74 m dark glass tower whose crown is cut on a slant.
2. Beside it office blocks of 31 to 45 m: a graphite frame, green-grey glass bay by bay, a dark top floor.
3. The tenants' names on the crowns (parodies: AWIWA, NIELZEN).

## 2. Massing (the mapped parts)

The mapped parts of 25 m or more in the box (-2175, -2520) to (-1945, -2335): the tower and five blocks, each lofted to its own height.

## 3. Facade, base to top

- **Tower**: a lit lobby 5 m tall, dark teal glass in the S_GRID skin to the shoulder, a dark crown sloping 7.5 m.
- **Blocks**: a lit lobby 5 m tall; above it a graphite wall with one `kit_panes` pane per 6 m bay and 3.7 m floor on every face; a dark top floor 3.8 m tall that overhangs 0.5 m.

## 4. Roof

Tower: the slanted dark crown. Blocks: a pale flat roof with a dark plant box set 6 m in.

## 5. Colour and material

Tower glass #2f5266, block glass #8fb0a8, frame #474d51, dark #2a2d33, roof #9ba1a5. Materials: M_STONE, M_PANE, M_PAVILION (lobbies), M_SKIN S_GRID.

## 6. Ground and night

Inflancka and the yards are the map's. Car collision round every part (`_collide`). Night: each pane and each shop bay lights by its own chance (M_PANE); skin faces light as the punched skin does. No lamp, no new material, no draw call, no shader change. The lobbies glow (M_PAVILION) and the names stay lit.

## 7. Detail level and budget

L3. 2547 triangles, budget 3600 (check_mesh_quality BUDGET `gbc`), set from the plan before the build: about 190 bays of 6 m by 7 to 10 floors at 2 triangles a pane. The earlier 750 was for skins alone. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| G1 | prism + sloped crown | 74 m | the tallest part | M_SKIN S_GRID #2f5266 | the tower and its slanted crown |
| G2 | prisms | 31 to 45 m | five blocks | M_STONE #474d51 | the graphite frame |
| G3 | kit_panes | 5.5 x 2.6 m per bay and floor | every block face | M_PANE #8fb0a8 | glass bay by bay, lit one by one |
| G4 | prisms | 3.8 m tall, 0.5 m out | block tops | M_STONE #2a2d33 | the dark top floor |
| G5 | prisms | 2.4 m tall | block roofs | M_STONE | plant boxes |
| G6 | crown signs | 2.6 m and 1.0 m letters | tower and block crowns | sign material | AWIWA and NIELZEN |
