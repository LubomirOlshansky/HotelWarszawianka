# The Old Town at Christmas 2026: spec

Site keys `rynek_swieta` (the Rynek) and `zamkowy_swieta` (Plac Zamkowy) in
`game/scripts/landmarks/old_town_xmas.gd` (`_find_*`, `_build_*`), with chalets, arches, gifts and
LED figures from `landmarks/jarmark_kit.gd`. Written 2026-12-11 from the city's own carousel of the
new 2026-2029 set (4 Dec 2026, 17 photos), drone photos of 29 Nov and 5 Dec 2026, the rink's
opening post and the city's reel of the WARSZAWA letters. Refs (never committed):
`/mnt/project-files/boar-santa-reel/refs/rynek-2026/`. The paving, cafés, Syrenka and the Zamkowy
tree and Basilisk stay old_town.gd's.

## 1. Identity

1. **The rink round the Syrenka** under **an umbrella of warm bulb strings** from one mast in the
   fountain to every house front: the drone photos' signature.
2. **A ring of wooden stalls** round the rink, dark roofs, garlands and bulbs, bars with
   red-and-white candy poles; **white light trees** at the gaps and **coloured light arches** at the
   ways in.
3. **The tree in the north corner** with gold and red gifts and a lit angel.
4. On Plac Zamkowy: **the WARSZAWA letters** (a star, W, ARS, ZAWA in solid colours), **the
   turquoise maze** (about 80 separate LED panels, ~1.3 x 2.4 m, folded rings and spokes ~18 m across, sized against the people in F's 12 Dec photo from above) with a gold lattice egg and **the golden fish** at its mouth, **the Golden Duck** in a
   crown, **the Wars i Sawa frame**, **the book of legends**, **the gold sleigh with swans**.

## 2. Massing

3D check: refs/rynek_swieta/ortho.jpg 2026-12-11 no 3D view (temporary decorations are not in the 3D Tiles; positions from the drone photos refs/rynek-2026/aerial_DgVonpVI4CC_00.jpg and the game's own top view)

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Rink | round the fountain, r 15 m | not in the tiles (seasonal) | match: drone photo, rink ~0.37 of the square's width |
| Canopy mast and strings | mast in the pond, strings to the fronts at 8 m | not in the tiles | match: drone photo, umbrella from one mast |
| Stall ring | 8 groups of 3 at r 22.5 m | not in the tiles | match: drone photo, ring of stalls round the rink |
| North-corner tree | u -31, v -21 in the square's frame | not in the tiles | match: drone photo, tree by the Dekert side near the corner |
| Zamkowy letters | terrace over Trasa W-Z, facing south-west | not in the tiles | match: city reel, castle tower behind |
| Zamkowy maze, duck, frame, book, sleigh | lower square west of the tree | not in the tiles | differs: placed by the carousel's backgrounds, exact spots not mapped |

## 3. Facade

The decorations have no facades; the sides are the views round them.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Rynek from the south-east | Świętojańska's mouth | 135 | refs/rynek-2026/aerial_DgVonpVI4CC_00.jpg | yes | rink, canopy, stall ring, tree in the corner |
| Rynek from the north-west | Nowomiejska's mouth | 315 | refs/rynek-2026/aerial_DgpzaIXiHCb_00.jpg | yes | rink boards, mast with the star, stalls |
| Letters from the south-west | the square's south end | 225 | refs/rynek-2026/city_Dgit9xBjW26_17.jpg | yes | the letters in rows, the castle tower behind |
| Maze and fish | the square's middle | 180 | refs/rynek-2026/city_Dgit9xBjW26_16.jpg, f-zamkowy-maze-2026.jpg | yes | separate glowing teal and gold panels with lit frames, gold lattice egg, the golden fish |

## 4. Roof

The stalls' dark gable roofs with bulbs on the eaves and rakes (the kit's hut); no other roofs.

## 5. Colour and material

Ice #e4ebf0, boards #f2f3f4 with blue panels #2d63b0, gold #e8b030, turquoise #2fd6c8, the letters'
eight colours, warm bulbs #ffd9a0, LED white. Everything lit is M_LAMP (its colour by day, glowing
at night); the rest M_STONE. No new material: the city's building surface (+0 draw calls).

## 6. Ground

The ice sits 8 cm over the Rynek's paving, the boards 1.1 m; the stalls, tree and figures stand on
the paving or on low dark stages. Cars meet the rink's boards, each stall, the tree, the maze, the
letters, the duck and the sleigh (car collision rings).

## 7. Night and hours

Night check: refs/rynek-2026/city_Dgit9xBjW26_00.jpg 2026-12-11
Family: neon and letters
Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| letters | WARSZAWA on the Zamkowy terrace | eight solid colours, white bulbs | dusk to 23:00 | M_LAMP pixel boxes, _xz_glyph |
| edges | the canopy strings, stall eaves, arches, light trees, maze tops | warm white, LED white, teal | dusk to 23:00 | XmKit.Ctx.string, hut, light_arch |
| crown | the gold stars on the mast, the tree and the letters | gold | dusk to 23:00 | _xm_star |

By day and in rain: by day every light reads as its painted colour (gold duck and fish, teal maze,
coloured letters, white boards); the low winter sun catches the gold; the wet paving mirrors the
strings at night.

## 8. Detail level and budget

L3 exception: a whole square's decorations, not one building: `rynek_swieta` ~38,500 triangles
(budget 42,000), `zamkowy_swieta` ~8,600 (budget 10,000), +0 draw calls.

## 9. Parts table

| Id | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| rink | annulus cap + 38 board walls | r 5.1-15 m, boards 1.1 m | round the fountain | M_STONE ice, boards | the rink |
| mast | octagonal prism + star | 15 m | in the pond, 3 m off the Syrenka | M_STONE, M_LAMP star | the canopy's centre |
| strings | 36 sagging bulb strings | to the fronts at 8 m | from the mast's crown | M_LAMP bulbs | the umbrella |
| stalls | kit huts x24 | 3.2 x 2.3 m | ring r 22.5 m | M_STONE, M_LAMP | the market |
| light_trees | lit trunk + branches x16 | 4.6 m | each side of the 8 gaps | M_LAMP | the ways in |
| arches | kit light arches x4 | 4 x 4 m | on the axes inside the 7 m lines | M_LAMP | the ways in |
| tree | kit fir + bulb rings + star + gifts + angel | 12 m | north corner | M_STONE, M_LAMP | the Rynek's tree |
| letters | pixel boxes in rows | 8.4 m wide, 8.5 m tall | Zamkowy terrace | M_LAMP | WARSZAWA |
| maze | ~80 framed panels in folded rings (r 3, 5.8, 8.6) + spokes, gold lattice egg on a plinth | 18 m round, 2.4 m | Zamkowy, towards Krakowskie | M_LAMP | the maze |
| fish | stacked spheres on a plinth | 4 m | the maze's mouth | M_LAMP | the golden fish |
| duck | spheres, frustums, crown, wing fan | 4.5 m | by the letters | M_LAMP | the Golden Duck |
| frame | bulb rim, waves, tail, words | 5 x 3.6 m | west of the tree | M_LAMP | Wars i Sawa |
| book | two lit pages on a stand | 3.6 m | west side | M_LAMP | the legends |
| sleigh | gold box sleigh, two swans | 5 m | by the castle | M_LAMP | the sleigh |

Rink ice (12 Dec): material M_ICE (building.gdshader): the sky mirrored, skate scratches, roughness 0.12, coloured light pools at night (F's 2026 night photo); skaters from city_life.gd RINK_SKATERS (riders' MultiMesh, +0 draw calls). Krakowskie Przedmieście's street trees carry warm fairy lights (foliage.gdshader KP_LINE corridor, 22 m), +0 draw calls.
