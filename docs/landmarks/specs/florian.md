# Katedra św. Michała Archanioła i św. Floriana (Praga): spec

Site key `florian` (`game/scripts/landmarks/florian.gd`, `_build_florian`, `_fl_*`). Rebuilt whole on
2026-12-23 (F: the cathedral as a reel place); the first version of 2026-11-02 was read from three
photos and had square towers with white corners, a big rose window and a bright orange-red brick that
the real church does not have. Sources: Google 3D Tiles through eight orbits, four faces, the top and
the game's own camera (`refs/florian/3dtiles/`), Mapillary (`refs/ml_cath/street/`), the Mac's photo
report (`refs/st_florian/`). All local reference, never shipped.

## 1. Identity

Praga's neo-Gothic cathedral (Józef Pius Dziekoński, 1888-1904; blown up in 1944, rebuilt 1947-72).
What makes a passer-by say its name, in order:
1. Two dark red-brick towers that turn **octagonal** half way up, with tall white-backed niches, under
   slim ribbed green copper spires (75 m) with a black gallery round the foot.
2. The west front between them: a stepped brick gable, a row of three round-headed windows, a clock
   gable over the deep pointed main door with its turquoise and gold tympanum.
3. Dark, even brick: the white is only in the backs of the niches, never a trim on the corners.
4. **Flying buttresses** over green aisle roofs, and stepped transept gables with pinnacles.
5. The long dark sheet-metal nave roof with two dark turrets over the choir.

## 2. Massing

3D check: refs/florian/3dtiles/florian_top.png 2026-12-23, with the orbits `florian_h000.png`..`florian_h315.png` and the faces `florian_face000.png`..`florian_face270.png`.

Frame: origin (434.89, -1980.8), the front's middle between the towers' outlines; u across the front
(axis (-0.523, 0.852)), +v out of it to the west-north-west.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| nave and choir | 35 m, one outline of 1,336 m2 | gabled dark roof, eave about 21 m, ridge 33 m | match: ridge and eave from the faces, outline from the map |
| two west towers | 75 m, 58 and 55 m2 | square to about 26 m, octagon to 43 m, spire to 75 m | fixed: were square all the way up |
| transept | part of the outline | gables with steps and pinnacles, about 34 m | fixed: were plain triangles |
| aisles | part of the outline | low green lean-to roofs under flying buttresses | fixed: were dark lean-tos without buttresses |
| choir turrets | not mapped | two slim dark turrets, about 45 m | fixed: were one copper fleche |
| chapel (Kaplica, 27 m2) | 3 m | octagonal kiosk by the fence | not ours: site church_kaplica_florianska |
| presbytery (Plebania) | 14.2 m | brick house behind the choir | not ours: site church_plebania_florian |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | Plac Weteranów 1863 roku and al. Solidarności | 270 | refs/st_florian/4.jpg, refs/ml_cath/street/map_1208207636776386.jpg, refs/ml_cath/street/map_546621457485983.jpg | yes | two towers, stepped gable, three round-headed windows, clock gable, three pointed doors, stone plinth and steps |
| south | ul. Sierakowskiego and the crescent block | 180 | refs/ml_cath/street/map_491928828816761.jpg, refs/ml_cath/street/map_1208207636776386.jpg | yes | aisle bays with pointed windows between buttresses, flying buttresses, transept gable with a tall three-light window |
| north | ul. Floriańska | 0 | refs/ml_fl12/street/map_829248314359833.jpg, refs/ml_fl12/street/map_1368001063584084.jpg | yes | the same bays, trees in front; the tower's niches |
| east | the presbytery garden | 90 | none (seen only from the garden; built from the 3D view) | no | five-sided choir end, low sacristies |

Walls: brick `FL_BRICK`, darker string courses, corbel friezes of small pale teeth under the galleries.
Every opening is a pointed window with dark glass between brick mullions; white fills only its arch, round the
tracery (F, 2026-12-23, with three photos: "the windows look odd"). Patterns, all from `_fl_tracery`: the
towers' front and side windows have three panes under a six-petal rose with a small roundel each side; the
twin windows (middle bay, second stage, aisles) two panes under an eight-spoke wheel; the clerestory,
transept and choir three panes under three roundels in a triangle. The round window half behind the main
portal has a brick ring and no white. The belfry openings are narrow, grey slats up into the point. The
middle bay has a group of four small white niches under each window; the front gable three lancets and
tight white niches up its slopes. Piers end in small brick gables with slate slopes. The flying buttresses
are straight green backs over a quarter arch, white between. The other white is the plastered back of
blind niches. Doors: dark leaves under a turquoise tympanum with a gold figure.

## 4. Roof

Nave, choir and transept: steep dark brown-grey sheet roofs with a ridge and a small gable at each
end. Aisles: green copper lean-tos with the flying buttresses springing over them. Towers: eight green
copper gables, a black iron gallery, the ribbed octagonal spire, a gilt ball and cross. Two dark
turrets over the choir.

## 5. Colour and material

Brick `#7a493d` (sampled from the 3D view, darker than the first version's `#a4472e`), stone plinth
`#8f8a80`, niche backs near white, roofs dark brown-grey, copper `#7fb39a`, tympana turquoise and gold.
All in the city's own surface (M_STONE, M_GLASS); no new material or draw call.

## 6. Ground

Plinth and steps meet the forecourt; the diamond paving, the fence, Father Skorupka's statue and the
lawns are the square's (florianska_houses.md "Ground"). Collision follows the outline and both towers.

## 7. Night and hours

Night check: refs/st_florian/5.jpg 2026-11-02
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | west front, towers and long walls from the paving | warm FLOOD_WARM | dusk to midnight | kit_flood(FLOOD_WARM) |
| crown | both spires from the galleries | cool FLOOD_COOL | dusk to midnight | kit_flood(FLOOD_COOL) |

By day and in rain: the low western sun lights the front and the niches' white backs while the north side stays dark red; wet paving mirrors the warm front at night.

## 8. Detail level and budget

L3, triangle budget 14000 (exception: Praga's skyline landmark and the subject of a reel frame, 66 m
long with two 75 m towers; 13,732 measured, one site mesh, no draw call of its own).
Shots: `tools/turntable.sh florian`, `tools/closeups.sh florian`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| towers | square shaft, octagon with niches, eight gables | 8 m, to 43 m | front corners | M_STONE brick | 1 |
| spires | ribbed octagonal cones, galleries, crosses | 43 to 75 m | towers | M_STONE copper | 1 |
| west_front | stepped gable, three windows, clock gable, doors | 15 m wide, to 30 m | v 0 | M_STONE, M_GLASS | 2 |
| nave | walls with pointed windows and a gabled roof | 62 m, ridge 33 m | u 0 | M_STONE, M_GLASS | 5 |
| aisles | lean-to bays between buttresses | to 13 m | both sides | M_STONE copper | 4 |
| flyers | sloped arches with pinnacled piers | 6 m span | over the aisles | M_STONE | 4 |
| transept | stepped gables with pinnacles, tall windows | to 34 m | v -37 | M_STONE, M_GLASS | 4 |
| choir | five-sided end, low sacristies, two turrets | turrets to 45 m | east end | M_STONE | 5 |
| plinth | outline grown, steps at the doors | 1.2 m | outline | M_STONE stone | 3 |
