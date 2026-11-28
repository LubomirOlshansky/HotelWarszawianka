# Słomińskiego 7: spec

Site key `slominskiego7` (new 2026-11-28; `_find_slominskiego7`, `_build_slominskiego7` and the modern-flats builder `_mf_site` in `game/scripts/landmarks/muranow.gd`). Reference only, never shipped: the 3D view (tools/tiles3d/render.mjs, 2026-11-28) and Street View stills in the working copy's gitignored `refs/slominskiego57/`. Built by the facade recipe (docs/design/facade-kit.md section 9): lean kit parts on the faces the player sees, the tower skin elsewhere.

## 1. Identity

1. Two pale grey 18-storey towers side by side on Słomińskiego, by Dworzec Gdański.
2. Stacks of glass-fronted loggias up the street faces.
3. The towers step down to seven-storey wings round a yard behind.

## 2. Massing (the mapped parts against the 3D view)

Seven mapped parts in the box (-2215, -2560) to (-2125, -2468): two towers of 56 m, their steps of 50.5 m, two wings and a link of 24 m. Each part is lofted to its own height.

3D check: refs/slominskiego57/3dtiles/slominskiego57_top.png 2026-11-28, with the eight orbit views and the LoD2 roof levels (`tools/massing_parts.py -2215,-2560,-2125,-2468 --heights`).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| east tower | part at -2154, -2537, h 56 m (OSM tag), 22 x 21 m | a white tower of 18 storeys; LoD2 roof 55 m | match |
| west tower | part at -2192, -2527, h 56 m (OSM tag), 22 x 21 m | its twin; LoD2 roof 56 m | match |
| two steps | parts at -2150, -2525 and -2189, -2514, h 50.5 m (OSM tag), 16 x 8 m | a step two storeys under each tower's top, on its south side | match |
| east wing | part at -2143, -2501, h 24.1 m, 31 x 16 m | a wing of 7 storeys south of the tower; LoD2 roof 24 m | match |
| west wing | part at -2185, -2489, h 24.1 m, 35 x 16 m | its twin; LoD2 roofs 22 to 25 m | match |
| link | part at -2174, -2536, h 24.1 m, 19 x 13 m | a link of 6 storeys between the towers; LoD2 roof 19 m | differs: 5 m lower in LoD2, kept at the map's 24 m so its floors line up with the wings |

## 3. Facade, base to top

- **North (street) faces**: `kit_shop_band` on faces of 8 m or more, a ledge, then per floor the rhythm 1.5, 1, 1 every 9.6 m: a `kit_loggia` (glass rail) on the wide bay, bare `kit_casement` on the others.
- **South faces**: the loggia stacks alone over the punched skin.
- **Other faces**: S_PUNCHED skin, no parts.

## 4. Roof

Flat roofs with a 0.7 m parapet and a plant room set 3.2 m in on every part large enough.

## 5. Colour and material

Wall #dcdcd6, frames #4d5459, loggia fronts #9fb4c2, roof #8b8d8c. Materials: M_STONE, M_PANE, M_SKIN S_PUNCHED.

## 6. Ground and night

The street and the tram tracks are the map's. Car collision round every part (`_collide`). Night: each pane and each shop bay lights by its own chance (M_PANE); skin faces light as the punched skin does. No lamp, no new material, no draw call, no shader change.

## 7. Detail level and budget

L3. 5729 triangles, budget 6000 (check_mesh_quality BUDGET `slominskiego7`), set before the build: seven parts, parts only on the two fronts. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| S7-1 | prisms | 7 parts, 24 to 56 m | the mapped outlines | M_STONE / M_SKIN S_PUNCHED | towers stepping down to wings |
| S7-2 | kit_loggia | 3 m wide, every 9.6 m | north and south faces | glass rail #9fb4c2 | the loggia stacks |
| S7-3 | kit_casement | 1.6 x 1.5 m | north faces | frame #4d5459, M_PANE | windows lit one by one |
| S7-4 | kit_shop_band + kit_ledge | 3.2 m tall | north faces of 8 m or more | M_PANE | shops at the pavement |
| S7-5 | prisms | 2.6 m tall | roofs | M_STONE | parapets and plant rooms |
