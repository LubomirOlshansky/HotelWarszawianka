# Gdański Business Center: spec

Site key `gbc` (`_find_gbc`, `_build_gbc` in `game/scripts/landmarks/skyline.gd`). Version 3, 2026-11-28 (facade-recipe thread, F: "the corner house has its own shape, everything must follow the 3D tiles"): every volume is read from the 3D view. Version 2 dressed all four mapped outlines alike and kept an invented slanted crown; the stone house south of the tower wore the glass dress. Reference only, never shipped: the 3D views (tools/tiles3d/render.mjs, 2026-11-28) in the working copy's gitignored `refs/gbc/`, `refs/gbc_beige/`, `refs/gbc_tower/`.

## 1. Identity

1. A dark green glass tower of two volumes with flat roofs: a 74 m L and a lower west wing with a terracotta roof terrace.
2. South of it a house of pale sandstone in two volumes: tall dark windows two floors high between stone piers, a set-back upper stage, a dark plant box, four stone pylons on the plaza.
3. West and south of them four glass bars of one height: pale slab bands and uprights round dark teal glass, a dark top stage set back from the edge, a lower link with a roof terrace.
4. The tenants' names on the crowns (parodies: AWIWA, NIELZEN).

## 2. Massing (the mapped parts against the 3D view)

Four mapped parts of 25 m or more in the box (-2175, -2520) to (-1945, -2335). The LoD2 model of 2018 does not cover them: their heights are OpenStreetMap tags, and each outline merges several volumes. The volumes are constants in map metres (`GBC_TOWER_TALL`, `GBC_TOWER_LOW`, `GBC_STONE_W`, `GBC_STONE_E`, `GBC_STONE_LINK`, `GBC_BARS`, `GBC_LINK`), cut from the mapped corners along the lines the top view shows; heights are storeys counted on the orbit views at 3.7 to 3.9 m.

3D check: refs/gbc/3dtiles/gbc_top.png 2026-11-28, with the eight orbit views, and the closer sets refs/gbc_beige/3dtiles/gbc_beige_top.png and refs/gbc_tower of the same day (`tools/massing_parts.py -2175,-2520,-1945,-2335` for the map side).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| tower, tall L | part at -2017, -2487, h 74 m (OSM tag), 21 corners, 52 x 63 m | an L of 16 storeys, flat roof with plant, no slanted crown | fixed: its own volume at 74 m, flat roof and plant box |
| tower, west wing | the same part, its south-west end (22 x 32 m) | a wing about 5 storeys lower, a terracotta roof terrace | fixed: cut out as its own volume at 54 m |
| tower walls | the same part | the short end faces lean out a few metres towards the top | differs: built upright, a lean of under 5 degrees does not read from the driving camera and would break the skin's grid |
| stone house, west volume | part at -1996, -2429, h 45 m (OSM tag), 13 corners, 50 x 65 m | a sandstone bar 25 x 50 m: body of 10 storeys, an upper stage of 2 storeys set back 2 m, a dark plant box | fixed: its own look (it wore the glass dress); body 36 m, stage to 42.5 m, box to 46.5 m |
| stone house, east volume | the same part, its north-east end | a sandstone square 26 x 26 m with the same stages | fixed: its own volume |
| stone house, joint | the same part, between the two | a lower joint under a terracotta roof | fixed: its own volume at 30 m |
| pylons | not mapped | four free stone pylons about 14 m tall on the plaza by the west face | fixed: added |
| north bar | part at -2105, -2428, h 30.7 m (OSM tag), 27 corners, its north-east arm 25 x 59 m | a bar of 8 glass floors and a dark top stage of 2 floors set back 2 m | fixed: 38 m (31 m of glass, the stage to 38 m); the tag was the glass height only |
| west bar | the same part, its south-west arm 25 x 57 m | the same bar | fixed: its own volume at 38 m |
| link | the same part, between the two bars | a lower link, about 7 storeys, with a terracotta roof terrace | fixed: its own volume at 27 m, no top stage |
| south bars | part at -2081, -2384, h 45 m (OSM tag), 17 corners, 88 x 50 m | two joined bars of the same height as the others | fixed: 38 m instead of 45 m, with the top stage |

## 3. Facade, base to top

- **Tower**: a lit lobby 5 m tall, dark green-teal glass in the S_GRID skin to the roof, a dark parapet band 1.2 m tall. No parts on a tower shaft.
- **Stone house**: sandstone walls; five bands of two floors each, every band carrying dark panes 6.1 m tall between piers in the turn wide (2.0 m), narrow, narrow (1.1 m); the upper stage one row of panes 5.2 m tall. Faces against the joint carry none.
- **Bars and link**: a lit lobby 5 m tall; above it a pale wall with one dark teal `kit_panes` pane per bay and floor (3.7 m), bays of 6 m on even floors and 4 m on odd floors so the uprights do not line up, as on the real fronts; a dark top stage 7 m tall set back 2 m on the bars.

## 4. Roof

From refs/gbc/3dtiles/gbc_top.png. Tower: flat grey roof with a dark plant box set 5 m in on the tall volume; terracotta terrace on the west wing. Stone house: grey roofs, the terracotta ledge where the upper stage steps back, terracotta over the joint. Bars: grey roofs on the set-back stage; terracotta over the link.

## 5. Colour and material

Tower glass #2c4a4d, bar glass #3f5f63, bar frame #d5d8d4, sandstone #d8c3a0, stone-house windows #3a4046, terracotta #9a6a58, dark #3a3d44, roof #9ba1a5. Three colours apart on every building: wall, glass, and the dark top or terracotta. Materials: M_STONE, M_PANE, M_PAVILION (lobbies), M_SKIN S_GRID.

## 6. Ground and night

Inflancka and the yards are the map's. Car collision round every mapped part (`_collide`); the pylons carry none. Night: each pane lights by its own chance (M_PANE); the tower lights as the grid skin does. No lamp, no new material, no draw call, no shader change. The lobbies glow (M_PAVILION) and the names stay lit.

## 7. Detail level and budget

L3. 2913 triangles, budget 3600 (check_mesh_quality BUDGET `gbc`), the budget of version 2, not raised: the tower's two skins 150, the stone house 900, the bars and link 1700, stages and roofs 160. 0 z-fights.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| G1 | two prisms | 74 m and 54 m | the tower's L and its west wing | M_SKIN S_GRID #2c4a4d | the tower of two volumes |
| G2 | prism | 3 m tall | on the tall volume, 5 m in | M_STONE | plant box on a flat roof |
| G3 | prisms in three stages | 36, 42.5 and 46.5 m | two sandstone volumes | M_STONE #d8c3a0, #3a3d44 | the stone house and its set-back stages |
| G4 | kit_panes | 2.0 and 1.1 m wide, 6.1 m tall | stone house faces | M_PANE #3a4046 | tall dark windows between piers |
| G5 | prism | 30 m | between the stone volumes | M_STONE, terracotta roof | the lower joint |
| G6 | four prisms | 1.1 m square, 14 m tall | the plaza west of the stone house | M_STONE | the pylons |
| G7 | prisms | 31 m and a stage to 38 m | three bar volumes | M_STONE #d5d8d4, #3a3d44 | the bars and their set-back top stage |
| G8 | kit_panes | 5.6 and 3.6 m wide, 2.95 m tall | every outward bar face | M_PANE #3f5f63 | glass in pale bands, uprights off line |
| G9 | prism | 27 m | between the north and west bars | M_STONE, terracotta roof | the link with a roof terrace |
| G10 | crown signs | AWIWA, NIELZEN | tower and south bar crowns | sign material | the tenants' names |
