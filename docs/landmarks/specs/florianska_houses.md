# The houses and the square round St Florian's Cathedral (Praga): spec

Twelve site keys in `game/scripts/landmarks/florianska.gd` (FK_SITES gives each one's OpenStreetMap
outlines), the place script `game/scripts/florian_square.gd` and the map pass
`tools/florian_ground.py`. Built 2026-12-23 (F, 2026-12-22: identify every building in the reel's
frame, decide what to model and add so that the place lives). Sources: Google 3D Tiles from the game's
own camera, orbits and tops (`refs/florian*/3dtiles/`), Mapillary (`refs/ml_*/street/`). All local
reference, never shipped. The cathedral is florian.md, the department store centrum_praha.md.

## 1. Identity

| site | address | what makes it itself |
| --- | --- | --- |
| `florianska_6` | Floriańska 6 | a white block under a barrel roof with a red gable, the orange clinker block with cream balcony bands and a round corner, a curved white wing round the court |
| `florianska_8` | Floriańska 8 | a tall cream tenement alone on its corner, one long green sheet slope from the street eave up to a high rear edge, little dormers, thin iron balconies, blank grey west wall that climbs with it |
| `florianska_10` | Floriańska 10 and 12 | pale olive houses under grey sheet roofs, balconies over the shops, a near-blank end wall to the square |
| `florianska_3a` | Floriańska 3A | a big cream square block with an open court, tall windows over an ochre ground floor, dark plant round its flat roof |
| `florianska_2a` | Floriańska 2A | a long two-storey cream palace on a wedge, pale sheet roofs, brick chimneys |
| `weteranow_1` | Plac Weteranów 1863 roku, the tower | an eleven-storey white slab on open columns with a peach end, a low glazed pavilion |
| `weteranow_tyl` | the yard behind the tower | a peach slab with a white end and four cream five-storey houses |
| `klopotowskiego_36` | Kłopotowskiego 36 and 38 | a grey-cream tenement row with brown and slate mansards full of white dormers |
| `klopotowskiego_school` | the old school on ul. Kłopotowskiego | cream wings with curled gables, a round stair turret, blue-grey sheet roofs |
| `klopotowskiego_manor` | the low houses before Hotel Hit | cream one- and two-storey houses under pale hipped roofs |
| `hotel_hit` | Hotel Hit | a plain cream cube with one blank wall and a light well in the pale roof |
| `sor_praski` | the Praski hospital, emergency wing | a long grey-white bar of ribbon windows with dark strips at its ends |

## 2. Massing

3D check: refs/florian_east/3dtiles/florian_east_top.png 2026-12-23, with refs/florian_west/3dtiles/florian_west_top.png and refs/florian/3dtiles/florian_frame.png (the reel's own camera).

Every house keeps its OpenStreetMap outline; heights are the map's, corrected where the 3D view differs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Floriańska 6 | one outline, 30.7 m | four volumes: barrel-roofed bar, white corner, clinker block, curved wing | fixed: was one 30.7 m box |
| Floriańska 8 | 21.0 m at the street, 27.4 m at the back | five storeys and a one-sided green roof (its back was never built), blank west wall | fixed: was a hipped mansard, 3 m short at the back |
| Floriańska 10 and 12 | 14.2 and 17.5 m | two houses with grey hipped sheet roofs | match |
| Floriańska 3A | 20.8 m | square block round an open court | fixed: the map's outline has no court |
| Floriańska 2A | three parts, 7.6 m | one wedge round a small court, pale sheet roofs | match |
| the tower | 37.3 m, pavilion 4.3 m | eleven storeys on columns, glazed pavilion | match |
| the yard | 27.4 m slab, 17.5 m houses | the same | match |
| Kłopotowskiego 36 and 38 | three parts, 17.5 to 20.8 m | five storeys and mansards with dormers | match |
| the old school | six parts (13656, its street front, is `sf_jagiellonska_13656`), 4.3 to 17.5 m | wings with curled gables, turret, pyramid roof | fixed: were seven flat boxes |
| the low houses | four parts, 4.3 and 7.6 m | hipped sheet roofs | match |
| Hotel Hit | 24.1 m | cream cube with a light well | match |
| hospital, emergency wing | one outline | five-storey bar | match |
| Rainbow Center | landmark | striped office block | not ours: site rainbow_center |
| hospital, old wing | 17.5 m | cream block over a dark ground floor | not ours: left to the city, its colour set by tools/florian_ground.py |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Floriańska 6, south-west | ul. Floriańska | 180 | refs/ml_fl6/street/map_528616428270365.jpg, refs/ml_fl6/street/map_534068697618429.jpg, refs/ml_fl3a/street/map_4166909016704988.jpg | yes | clinker with balcony bands, round corner with glazing, white corner block |
| Floriańska 8, 10 and 12, south-west | ul. Floriańska | 180 | refs/ml_fl8/street/map_324118372445592.jpg, refs/ml_fl8/street/map_758308341524610.jpg, refs/ml_fl12/street/map_757518064916767.jpg | yes | cream and olive fronts, balconies, brick-red and shop ground floors |
| Floriańska 3A, north-east | ul. Floriańska | 0 | refs/ml_fl8/street/map_160333422701159.jpg, refs/ml_fl8/street/map_324118372445592.jpg | yes | tall windows in pale frames, arched ochre ground floor |
| Floriańska 2A, both long fronts | ul. Floriańska and Jagiellońska | 90 | refs/ml_fl2a/street/map_222412789689237.jpg, refs/ml_fl2a/street/map_310335770698191.jpg, refs/ml_fl6/street/map_891651338059900.jpg | yes | two storeys of white-framed windows on a plain cream wall |
| the tower, south-west | the square | 180 | refs/ml_cath/street/map_491928828816761.jpg, refs/ml_cath/street/map_537904378267879.jpg | yes | columns of three-light windows on white, a peach end |
| the yard, north | al. Solidarności | 0 | refs/ml_tower7/street/map_1389405551418341.jpg, refs/ml_tower7/street/map_2701485553485025.jpg | no | peach and white flats |
| Kłopotowskiego row | ul. Kłopotowskiego | 270 | refs/ml_cpraha/street/map_1333603388894800.jpg, refs/ml_park/street/map_2254007438459193.jpg | yes | grey-cream bays with balconies, shops, mansards |
| the old school and the low houses | ul. Jagiellońska | 180 | none (behind the park's trees and a screen fence; built from the 3D view) | no | cream gables under sheet roofs |
| Hotel Hit | ul. Kłopotowskiego | 270 | none (only the blank wall shows from the crossing) | no | blank cream wall |
| hospital wing | al. Solidarności | 180 | refs/ml_hosp/street/map_2074811759789265.jpg, refs/ml_hosp/street/map_1682795355240340.jpg | no | ribbon windows on grey-white panels |

Windows, balconies and shop bands are the facade kit's (`kit_casement`, `kit_ribbon`, `kit_curtain`,
`kit_shop_band`); each house's look is one row of FK_LOOKS, its masses one call of `_fk_mass`.

## 4. Roof

Seen straight from the reel's camera, so each has its own: a standing-seam barrel (Floriańska 6), a
one-sided green slope with a slate strip behind (8), grey hips (10, 12), a flat roof ringed by dark plant (3A), pale sheet with brick
chimneys (2A), mansards with dormers (Kłopotowskiego), curled gables (school), a light well (hotel).

## 5. Colour and material

Walls from the 3D view, calmed: white `#e9e7e0`, clinker `#b87350`, creams `#e3d5b2` and `#ece1c4`, olive
`#cfcaa6`, peach `#e2bd9d`, grey-cream `#c9c3b6`; roofs slate `#5d6166`, sheet `#a3adb3`, green `#5f9377`.
All in the city's own surface; no new material or draw call. The plain buildings left in the view take
wall and roof colours from tools/florian_ground.py COLOURS (OpenStreetMap carries none for them, and
the game's own pick had been bright red and orange).

## 6. Ground

The square: red and cream diamond paving from al. Solidarności to the doors, flower beds, shrubs,
benches, lamps, and Father Ignacy Skorupka's statue (a pale figure with a raised cross on a tall
tapering granite pedestal; it replaces the generic monument). The church fence is iron between brick
piers. Floriańska carries parked cars on both sides, nose-in by the church, and one blue bay. The plot
OpenStreetMap tags as a playground is a park under tall trees with one rubber patch. In summer a
wedding party stands before the doors and a beer garden is open in the park over the street.

## 7. Night and hours

Night check: refs/ml_tower7/street/map_1335573197198455.jpg 2026-12-23
Family: residential grid
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | shops under Floriańska 6, 8, 10 and 12 and the Kłopotowskiego row | warm | dusk to closing | kit_shop_band(...) |
| letters | Hotel Hit's sign on the front | red | all night | kit_letters on the front |

By day and in rain: low sun warms the cream and clinker fronts across the street while Floriańska lies in shade; wet setts mirror the shop glass at night.

## 8. Detail level and budget

L2, triangle budget 52100 (exception: twelve sites, not one house; each has its own row in check_mesh_quality.gd BUDGET).

| site | budget | measured |
| --- | --- | --- |
| `florianska_6` | 9000 | 7362 |
| `florianska_8` | 3700 | 3109 |
| `florianska_10` | 3700 | 3071 |
| `florianska_3a` | 3500 | 2846 |
| `florianska_2a` | 2700 | 2229 |
| `weteranow_1` | 2100 | 1685 |
| `weteranow_tyl` | 8800 | 7410 |
| `klopotowskiego_36` | 8800 | 7422 |
| `klopotowskiego_school` | 5200 | 4040 |
| `klopotowskiego_manor` | 1300 | 1059 |
| `hotel_hit` | 2100 | 1716 |
| `sor_praski` | 4100 | 3384 |

Shots: `tools/turntable.sh KEY` and `tools/closeups.sh KEY` for each.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| masses | prisms with a plinth storey and windows by side | 4 to 37 m | each outline | M_STONE, M_GLASS | all |
| barrel | half-ellipse sheet roof, glazed red gable | 57 m long | Floriańska 6 | M_STONE | florianska_6 |
| clinker | rounded block with balcony bands | 23 m high | Floriańska 6 | M_STONE | florianska_6 |
| mansards | leaning sheet storeys with dormers | 3 to 6.4 m | Floriańska 8, Kłopotowskiego row | M_STONE | florianska_8, klopotowskiego_36 |
| school_gables | curled parapet gables with an oculus | 5 to 7 m | the old school | M_STONE | klopotowskiego_school |
| columns | open ground floor | 3.7 m | the tower | M_STONE | weteranow_1 |
| paving | diamond slabs | 2.3 m | the square | Models.material | square |
| statue | stepped pedestal and figure | 8.9 m | (414.4, -2006.3) | Models.material | square |
