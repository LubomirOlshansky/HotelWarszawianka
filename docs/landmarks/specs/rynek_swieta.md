# The Old Town at Christmas 2026: spec

Site keys `rynek_swieta` (the Rynek) and `zamkowy_swieta` (Plac Zamkowy) in
`game/scripts/landmarks/old_town_xmas.gd` (`_find_*`, `_build_*`), with chalets, arches, gifts and
LED figures from `landmarks/jarmark_kit.gd`. Written 2026-12-11 from the city's own carousel of the
new 2026-2029 set (4 Dec 2026, 17 photos), drone photos of 29 Nov and 5 Dec 2026, the rink's
opening post and the city's reel of the WARSZAWA letters. Refs (never committed):
`/mnt/project-files/boar-santa-reel/refs/rynek-2026/`. The paving, cafés, Syrenka and the Zamkowy
tree and Basilisk stay old_town.gd's.

**Changed 2026-12-23:** the ice is whiter, the boards are glass with white posts, the stalls have wooden
backs, the string bulbs are smaller; 36 skaters and a crowd (`rynek_square.gd`).

## 1. Identity

1. **The rink round the Syrenka** under **a net of warm LED strings** from two dark steel masts
   standing by the rink's boards on the long axis (the Syrenka stands free), fanning out to a ring
   of gold-poled light trees round the market: the drone photos' signature (section 10).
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
| Canopy masts and strings | 2 masts at u -17.6 / +17.6, v -3.75, 10 m; anchors on the stalls' backs (r 24) and the outer light trees' gold poles (r 26, 4.6 m) | not in the tiles | match: F's 12 Dec drone photo (IMG_9393), aerial_DgVonpVI4CC_00, aerial_DgpzaIXiHCb_00: two tent peaks by the rink, the fans crossing over the ice |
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
| masts | foot plate, lower tube + sleeve, upper tube, hub hoop, finial bulb | 10 m | u ±17.6, v -3.75 (by the boards, the long axis) | M_STONE steel #2e3034 | the net's poles |
| strings | ~120 strings: each anchor from its near mast, every second also from the far one (over the ice), two peak to peak | sag 0.25 + 3.5 % of length | mast hoops to the anchors | M_LAMP cord #a8804c + warm dots | the net |
| festoon | big warm bulbs on a dark cord, pole to pole | r 26 m, 4.45 m | round the market | M_LAMP | the net's edge |
| stalls | kit huts x24 | 3.2 x 2.3 m | ring r 22.5 m | M_STONE, M_LAMP | the market |
| light_trees | gold pole + white LED crown + gold box foot | 6.4 m (the 16 outer ones and two by the tree), else 4.6 m | each side of the 8 gaps, rink side, fronts | M_LAMP | the ways in, the net's poles |
| arches | kit light arches x4 | 4 x 4 m | on the axes inside the 7 m lines | M_LAMP | the ways in |
| tree | six tiers on a red folk-flower dais, helix of gold and warm dots, 30 folk discs, star with 8 rays, gift boxes, LED angel | 13.5 m | north corner | M_STONE, M_LAMP | the Rynek's tree |
| letters | pixel boxes in rows | 8.4 m wide, 8.5 m tall | Zamkowy terrace | M_LAMP | WARSZAWA |
| maze | ~80 framed panels in folded rings (r 3, 5.8, 8.6) + spokes, gold lattice egg on a plinth | 18 m round, 2.4 m | Zamkowy, towards Krakowskie | M_LAMP | the maze |
| fish | stacked spheres on a plinth | 4 m | the maze's mouth | M_LAMP | the golden fish |
| duck | spheres, frustums, crown, wing fan | 4.5 m | by the letters | M_LAMP | the Golden Duck |
| frame | bulb rim, waves, tail, words | 5 x 3.6 m | west of the tree | M_LAMP | Wars i Sawa |
| book | two lit pages on a stand | 3.6 m | west side | M_LAMP | the legends |
| sleigh | gold box sleigh, two swans | 5 m | by the castle | M_LAMP | the sleigh |

Rink ice (12 Dec): material M_ICE (building.gdshader): the sky mirrored, skate scratches, roughness 0.12, coloured light pools at night (F's 2026 night photo); skaters from city_life.gd RINK_SKATERS (riders' MultiMesh, +0 draw calls). Krakowskie Przedmieście's street trees carry warm fairy lights (foliage.gdshader KP_LINE corridor, 22 m), +0 draw calls.

## 10. The canopy and the tree, 12 Dec (builder brief)

**Why.** F, 12 Dec, on the first version (one mast in the fountain, 36 strings to the house fronts):
"there it stands on such poles around, and it makes a little net, and we stuck a pole right into
the Syrenka in the middle ... look at the structure of the light and the poles and the lighting",
then on his drone photo: "rebuild it by this photo, add the tree by it, all this light, so it looks
beautiful". The reel thread's helper first moved the strings to two poles (347b6020); the canopy
thread then built on it (masts, edge, cord, tree, angel, skate hire).

**Pack** (refs/rynek-2026/, never committed): F's drone photo of 12 Dec (IMG_9393: from the
south-west, two masts by the rink, the tree behind); aerial_DgVonpVI4CC_00 (from the south-east
tower: two tent peaks on the long axis, the fans crossing over the ice); aerial_DgpzaIXiHCb_00 (low,
a mast at the boards); canopy_DgVj42gjLe0_01, canopy_Dgp483eiHPX_00/02 (from under a mast: hub
hoop, sleeve, the fan, the steep strings by it); tree_Dgp483eiHPX_03, tree_DgYRDIZqqgt_00.

**What the photos show** (bottom to top):

- *Masts.* Two, dark steel, just outside the boards on the square's long axis, never in the
  fountain; the skate hire's white cabins by the one on the tree's side. A foot plate, a thicker
  lower tube with a sleeve collar about half way, a slimmer upper tube, a hoop at the top (~10 m,
  about six people) where every string is tied, a short finial.
- *Fans.* From each hoop dozens of strings of tiny warm-white LEDs fan down all round to the
  stalls' backs and to the light trees round the market; the ones behind the mast steep (the
  "cone" from under it). Many also run across the ice to the far side, so the two fans cross into a
  net over the rink. At distance a string reads as a line of light, close up as points.
- *Edge.* White LED light trees on gold poles (~4.5 m pole, a crown of branches above, a gold gift
  box at the foot); bigger warm bulbs on a cord run from pole to pole.
- *Light.* Warm white (#ffd9a0) over everything, the light trees colder; at dusk the net already
  glows, at night it is the brightest thing on the square. By day the cords are thin and dark.
- *Tree.* ~13.5 m fir covered in warm and gold lights, large round folk (wycinanki) baubles in
  concentric red, yellow, blue and green rings, a gold eight-pointed star with rays, on a round dais
  with a red folk-flower skirt; gold gift boxes; a gold-poled light tree and the lit angel (white
  gown, wings spread behind, halo) beside it.

**Checked.** Square at dusk (16:30) and night (19:00) beside IMG_9393 and the aerial; the tree at
night beside tree_Dgp483eiHPX_03; check_mesh_quality --site=rynek_swieta clean, 53,043 triangles
(budget 58,000), +0 draw calls.
