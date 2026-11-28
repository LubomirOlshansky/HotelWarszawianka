# Apartamenty Murano (Pokorna 2): spec

Site key `pokorna2` (`_find_pokorna2`, `_build_pokorna2` and the modern-flats builder in `game/scripts/landmarks/muranow.gd`). Version 2, 2026-11-28 (facade-recipe thread). F, 2026-11-01: 'Pokorna 2 looks strange, not as an apartment': version 1 was the one 57 m tower under a loggia skin. Now the whole estate. Reference only, never shipped: the 3D view (tools/tiles3d/render.mjs, 2026-11-28) and Street View stills in the working copy's gitignored `refs/murano/`. Built by the facade recipe (docs/design/facade-kit.md section 9): lean kit parts on the faces the player sees, the tower skin elsewhere.

## 1. Identity

1. White six-storey blocks along Stawki with a red brick field across the middle floors of the street fronts.
2. Dark-railed loggias and white-framed windows in that field; shops behind piers at the pavement.
3. White towers of 47 and 57 m behind and beside them.

## 2. Massing (the mapped parts)

Seven mapped parts in the box (-2285, -2298) to (-2105, -2152): blocks of 14 to 24 m, towers of 47 and 57 m. The map gives each part one height.

## 3. Facade, base to top

- **Fronts to Stawki and to the west** (parts under 40 m): `kit_shop_band` on faces of 8 m or more, a ledge, then per floor the rhythm 1, 1, 1.5 every 9.3 m: bare `kit_casement` in white frames and a `kit_loggia` with a dark screen rail; the wall behind floors 2 to 5 is brick.
- **Towers and other faces**: S_PUNCHED skin, no parts.

## 4. Roof

Flat roofs with a parapet and a plant room on every part large enough.

## 5. Colour and material

Wall #e9e7e0, frames #f3f2ed, brick #8a4b42, rails #4b4e52, roof #9c9a94. Materials: M_STONE, M_PANE, M_SKIN S_PUNCHED.

## 6. Ground and night

Stawki and its tram tracks are the map's. Car collision round every part (`_collide`). Night: each pane and each shop bay lights by its own chance (M_PANE); skin faces light as the punched skin does. No lamp, no new material, no draw call, no shader change.

## 7. Detail level and budget

L3. 4461 triangles, budget 5000 (check_mesh_quality BUDGET `pokorna2`), set before the build for seven parts. The earlier 1500 was for one tower. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| M1 | prisms | 7 parts, 14 to 57 m | the mapped outlines | M_STONE / M_SKIN S_PUNCHED | the estate's blocks and towers |
| M2 | wall band | 4 floors tall | street fronts of parts under 40 m | M_STONE #8a4b42 | the red brick field |
| M3 | kit_casement | 1.6 x 1.5 m | street fronts | frame #f3f2ed, M_PANE | white-framed windows |
| M4 | kit_loggia | 3 m wide, every 9.3 m | street fronts | screen rail #4b4e52 | dark-railed loggias |
| M5 | kit_shop_band + kit_ledge | 3 m tall | street fronts of 8 m or more | M_PANE | shops behind piers |
