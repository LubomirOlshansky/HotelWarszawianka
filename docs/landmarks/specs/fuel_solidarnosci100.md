# ORLĄTKO petrol station, al. Solidarności 100: spec

**Which one:** al. „Solidarności” 100, Wola, the triangle between Leszno and al. Solidarności;
OSM way 320954798, the shop's centre at game x -2817.8, z -494.2. The shop's doors face west, to
the canopy; the canopy's long sides face west and east. Site key `fuel_solidarnosci100`, a row
of `game/data/fuel_stations.json` built by `game/scripts/landmarks/fuel.gd` (quiet: no card).
It is the pilot of docs/design/petrol-stations.md: the next station is a new row, not new code.
In the game it carries the map's parody chain, ORLĄTKO.

Frame of every number below: u east and v south along the shop's walls, metres, from the shop's
north-west corner at (-2826.3, -500.0); u = (0.9728, -0.2316).

## 1. Identity

1. A long flat white canopy, open on every side, with a coloured band along its edge.
2. Four pump islands across it, each with one square column in the middle and a pump on each side.
3. A low light-grey shop with a dark flat roof, brown slatted panels and a blue food board.
4. Two tall price pylons, one at each street corner.
5. One paved forecourt that cars cross in every direction, with bays round the shop.

## 2. Massing

3D check: refs/orlatko_solidarnosci/3dtiles/orlatko_solidarnosci_top.png 2026-12-22 (and the h000 to h270 orbit views).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| shop | 17.3 x 14.8 m, LoD2 height 14.0 m | same outline, one storey, 4.4 m | fixed: 4.4 m, the scanned block is replaced |
| canopy | none (the bake drops `building=roof`) | 9.5 x 28.6 m, underside 4.85 m, top 5.95 m | fixed: built from the 3D view |
| pylon south | a 6.6 m "tree" of the scan | a slab 8.2 m tall | fixed: a pylon, the tree removed |
| pylon west | none | a slab 8.2 m tall | fixed: added |
| service cabinet | none | a white box 1.2 x 3.2 x 2.2 m at the west edge | fixed: added |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | al. Solidarności | 0 | refs/orlatko_solidarnosci/street/map_1374694206672313.jpg, refs/orlatko_solidarnosci/street/map_845688456757163.jpg | yes | canopy's short end with the sign, first island, pylon; shop wall with two slatted panels round a food board, a staff door |
| east | the bays | 90 | refs/orlatko_solidarnosci/street/map_191035136912221.jpg | no | plain grey panels, a staff door, two small windows |
| north | Leszno | 180 | refs/orlatko_solidarnosci/street/map_1844224506963508.jpg | yes | slatted panel behind climbing plants, the food board, canopy's north end |
| west | the pumps | 270 | refs/orlatko_solidarnosci/street/map_958827827206747.jpg, refs/orlatko_solidarnosci/street/map_1913530302696346.jpg | yes | canopy's long edge with two signs over four islands; the shop's glazed front, sliding door and brown panels under an awning |

- Canopy: white fascia 1.1 m; an orange band 0.2 m proud with slanted ends on the drivers' sides;
  the eaglet and ORLĄTKO on it. White underside with light panels.
- Shop: grey sandwich panels with two joints, dark plinth 0.3 m, white coping, orange wedges at
  the roof's corners. No strip windows and no house cornice.
- The board reads HOT DOG / TAŃSZY NIŻ PALIWO ("cheaper than fuel"), our joke in the real
  board's place.

## 4. Roof

Canopy: flat, white, one grey gutter along the middle. Shop: dark grey membrane, a double cooling
unit in the middle and three small vents, all placed from the top view.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Canopy | white | M_STONE |
| Bands, wedges, pylon head, letters | the chain's fascia colour from the catalogue, white letters | M_LAMP |
| Shop walls, plinth, roof | light grey, near-black, dark grey | M_STONE |
| Slatted panels | brown wood | M_STONE |
| Food board | navy, white and yellow letters | M_LAMP letters |
| Forecourt | #a3a3a2 | M_STONE |

## 6. Ground

One grey paved forecourt over the map's service lanes (in the photos nothing separates them from
the yard; `lane_free` keeps those lanes from being drawn under it), to the footways and the grass of the south-east tongue. White bay lines north, east and
south of the shop, a blue bay for disabled drivers by the south-west corner, pink charging bays at
the east end, four tank lids west of the canopy, a lawn round the south pylon. The columns, pumps, island bars, pylons, shop,
planters (closed round the terrace: a 2 m gap trapped the car), tables, cash machine and cabinet are solid; the canopy is open. `check_fuel_stations.gd` drives a car along
seven routes, both sides of every pump.

## 7. Night and hours

Night check: no night photo (none found on Mapillary, Panoramax or in the pack), family default 2026-12-22
Family: screens and shop glass
Profile: retail_podium

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the ground under the canopy and before the shop's doors | warm white | dusk to dawn (open all night) | M_PAVING_SPILL in three hard bands (`_fu_pool`) |
| letters | canopy bands, pylon heads and prices | white and yellow on orange and navy | dusk to dawn | kit_letters |
| lobby | the shop's glazed front and east windows | warm shop light | dusk to dawn | _fu_pool, _retail_glass |

By day and in rain: the low sun catches the white canopy and its long shadow falls over the pumps; at night the wet street picks up the orange bands.

## 8. Detail level and budget

L2, triangle budget 5000 (an exception to the L2 limit: four islands with eight pumps, two pylons
with prices, and 2300 m² of forecourt draped on the terrain; about 4800 measured, in the landmark mesh,
no new draw call or material).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| canopy | slab | 9.5 x 28.6 x 1.1 m | u -20.6..-11.1, v -2.8..25.8, underside 4.85 m | M_STONE | 1 |
| bands | slanted strips | 0.9 m high, 0.2 m proud | canopy edge | M_LAMP | 1 |
| islands | 4 kerbs, nosed ends | 6.6 x 1.2 m | u -15.85, v 0.9, 8.0, 15.1, 22.2 | M_STONE | 2 |
| columns | 4 square posts with bay numbers | to the underside | middle of each island | M_STONE | 2 |
| pumps | 8 boxes with screen, hoses, lit top | about 1.9 m tall | 1.6 m either side of each column | M_STONE, M_LAMP | 2 |
| shop | box | 17.27 x 14.8 x 4.4 m | u 0, v 0 | M_STONE | 3 |
| food boards | 2 panels | 5 x 2.4 m | north and south walls | M_STONE, M_LAMP | 3 |
| pylons | 2 slabs | 8.2 m tall | (-12.3, 31.4) and (-34.9, 0.9) | M_STONE, M_LAMP | 4 |
| forecourt | draped cap | 2300 m² | the yard | M_STONE | 5 |
| bays | painted lines, 2 coloured tiles | 0.12 m lines | round the shop | M_STONE | 5 |
