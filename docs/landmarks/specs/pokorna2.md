# Apartamenty Murano (Pokorna 2): spec

Site key `pokorna2` (`_find_pokorna2`, `_build_pokorna2` and the modern-flats builder in `game/scripts/landmarks/muranow.gd`). Version 2, 2026-11-28 (facade-recipe thread). F, 2026-11-01: 'Pokorna 2 looks strange, not as an apartment': version 1 was the one 57 m tower under a loggia skin. Now the whole estate. Reference only, never shipped: the 3D view (tools/tiles3d/render.mjs, 2026-11-28) and Street View stills in the working copy's gitignored `refs/murano/`. Built by the facade recipe (docs/design/facade-kit.md section 9): lean kit parts on the faces the player sees, the tower skin elsewhere.

## 1. Identity

1. White six-storey blocks along Stawki with a red brick field across the middle floors of the street fronts.
2. Dark-railed loggias and white-framed windows in that field; shops behind piers at the pavement.
3. White towers of 47 and 57 m behind and beside them.

## 2. Massing (the mapped parts against the 3D view)

Seven mapped parts of 10 m or more in the box (-2285, -2298) to (-2105, -2152). The map gives each part one height, and for three of them it is wrong for most of the outline: the LoD2 roofs and the 3D view show a block with a tower on its end. The towers are cut out of their parts (`MURANO_LOOK` "cuts", rectangles measured by `tools/massing_parts.py -2285,-2298,-2105,-2152 --heights`) and the rest stands at the block's height ("rest").

3D check: refs/murano/3dtiles/murano_top.png 2026-11-28, with the eight orbit views and the LoD2 roof levels.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| west L, block | part at -2243, -2193, h 47.2 m, 84 x 42 m | a block of 8 storeys along the west street; LoD2 roof 26 m | fixed: 26 m instead of a 47 m slab |
| west L, tower | the same part, its north end | a white tower of 15 storeys, 17 x 27 m; LoD2 roof 47 m | fixed: cut out as its own volume, 46.6 m |
| north-east house, tower | part at -2145, -2261, h 24.1 m, 59 x 36 m | a white tower of 18 storeys on the north end, 18 x 27 m; LoD2 roof 54 to 57 m | fixed: cut out at 56.3 m (the map had no tower here) |
| north-east house, wing and podium | the same part | a wing of 8 storeys, LoD2 23 to 26 m, and a terrace podium of 7 m along its east side | fixed: wing at 24.1 m, podium cut out at 6.9 m |
| east tower | part at -2125, -2217, h 57.1 m, 34 x 20 m | a tower that steps down: LoD2 56 m (16 x 15 m), 44 m, 34 m and a 22 m foot | fixed: four volumes at 55.6, 44, 34.1 and 22 m |
| Stawki block | part at -2179, -2183, h 24.1 m, 67 x 13 m | a block of 7 storeys with the brick field, top floor set back; LoD2 26 and 21 m | match |
| north block | part at -2212, -2251, h 20.8 m, 62 x 13 m | a block of 6 storeys; LoD2 21 m | match |
| two villas in the yard | parts at -2177, -2230 and -2211, -2213, h 14.2 m | two houses of 4 to 5 storeys; LoD2 16 m | match |

## 3. Facade, base to top

- **Fronts to Stawki** (volumes of 12 to 30 m; the west fronts carry only the loggia stacks, style `stacks`): `kit_shop_band` on faces of 8 m or more, a ledge, then per floor the rhythm 1, 1, 1.5 every 9.8 m: bare `kit_casement` in white frames and a `kit_loggia` with a dark screen rail; the wall behind floors 2 to 5 is brick.
- **Towers and other faces**: S_PUNCHED skin, no parts.

## 4. Roof

Flat roofs with a parapet and a plant room on every part large enough.

## 5. Colour and material

Wall #e9e7e0, frames #f3f2ed, brick #8a4b42, rails #4b4e52, roof #9c9a94. Materials: M_STONE, M_PANE, M_SKIN S_PUNCHED.

## 6. Ground and night

Stawki and its tram tracks are the map's. Car collision round every part (`_collide`). Night: each pane and each shop bay lights by its own chance (M_PANE); skin faces light as the punched skin does. No lamp, no new material, no draw call, no shader change.

## 7. Detail level and budget

L3. 4758 triangles, budget 5000 (check_mesh_quality BUDGET `pokorna2`), set before the build for seven parts and kept when the parts became twelve volumes: the west face went from full fronts to balcony stacks, towers and podiums stay skin, the flat unit is 9.8 m. The earlier 1500 was for one tower. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| M1 | prisms | 7 parts, 14 to 57 m | the mapped outlines | M_STONE / M_SKIN S_PUNCHED | the estate's blocks and towers |
| M2 | wall band | 4 floors tall | street fronts of parts under 40 m | M_STONE #8a4b42 | the red brick field |
| M3 | kit_casement | 1.6 x 1.5 m | street fronts | frame #f3f2ed, M_PANE | white-framed windows |
| M4 | kit_loggia | 3 m wide, every 9.8 m | street fronts | screen rail #4b4e52 | dark-railed loggias |
| M5 | kit_shop_band + kit_ledge | 3 m tall | street fronts of 8 m or more | M_PANE | shops behind piers |
