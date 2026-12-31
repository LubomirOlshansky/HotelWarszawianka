# Dom Schichta

Identity pin: Nowy Zjazd 1, Warsaw, on the south side of the bridge approach at x −340, z −1490. The site key is `dom_schichta`, built by `game/scripts/landmarks/dom_schichta.gd`. The landmark replaces the 20.8 m office shell of map building 80.

A nineteenth-century bathhouse was enlarged in 1926–28 and housed the offices of the Schicht soap works in the interwar period. The building survived the war beside the bridge. The card uses the documented office use. [Warsaw road authority](https://zdm.waw.pl/aktualnosci/odkrycie-na-nowym-zjezdzie-to-wyjatkowe-kamienice/) · [Atlas Warszawy](https://iwaw.pl/obiekt.php?p=26623567) · [National Digital Archives, 1948](https://www.szukajwarchiwach.gov.pl/jednostka/-/jednostka/12244609/obiekty/640850)

## 1. Identity

1. Ochre brick wings wrapped around a narrow court open toward the south-west.
2. Red giant pilasters and corner piers under a projecting white cornice. Six rows of paired white casements on the outer ranges.
3. Blue-grey hipped sheet-metal roofs, white eaves and four rust-red corner terraces with dark walls.
4. Two-storey white stone entrance on the river side.

## 2. Massing

3D check: 2026-12-26, the measured 3D view described in the build brief (no 3D view image or ortho file supplied). The view identifies three ranges around a narrow court, the lower hips on its open side, four open corners, and a row of chimneys behind the main roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main body | U-shaped building 80, 20.8 m | Three wings about 14 m deep, each with six storeys to the main ledge | fixed, 21.5 m to the roof edge on the mapped corners |
| Upper ranges | Part of the office shell | Three raised central ranges and four open corners | fixed, 3 m of attic walls with chamfered returns, then low hips |
| South-west tips | Ends of building 80 | Two lower hips by the court opening | fixed, hips rise from the main roof deck one storey below the upper eaves |
| Courtyard deck | Open notch in building 80 | Low grey garage roof across the floor of the court | fixed, flat infill around the separate mapped garage |
| Garage 6972 | Separate 4.3 m service outline | Adjoins the courtyard deck | not ours, the map asset stays in the replacement hull's keep area |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North-west | Bridge approach | 315 | refs/schicht/street/map_479264160051001.jpg, refs/schicht/street/map_970143490417256.jpg, refs/schicht/street/map_309277897576969.jpg, refs/schicht/street/map_344836877051382.jpg | yes | Tall paired windows, red piers, white cornice and dark upper ledge |
| South-west wing ends | Court opening | 225 | refs/schicht/street/map_344836877051382.jpg, refs/schicht/street/map_476507154645949.jpg, refs/schicht/street/map_1581315082343693.jpg | yes | Ochre end wall, two window stacks and red corner brickwork |
| North-east | River road | 45 | none (the street series looks from the bridge and the portal follows the measured brief) | no | Two-storey portal between the paired bays, with a short stair |
| South-east | Car park | 135 | none (the street series looks from the bridge and this side follows the measured brief) | no | Six rows of paired windows and the projecting cornice |
| Courtyard | Garage roof | 225 | none (the inner elevations follow the measured brief) | no | Regular small casements, with tall stair glazing on the inner north-east wall |

Street series dated 2020–2024 in `refs/schicht/street/SOURCES.md`. The facade detail comes from the 2020–2022 bridge-side views. The 2024 view frames the approach through trees.

## 4. Roof

Three low standing-seam hipped roofs run over the raised ranges. Two shorter hips sit over the south-west wing ends. Four 6 m corner decks have rust-red surfaces and dark parapets on the two exposed edges. The flat inner roofs have white-headed chimney blocks, red vents and a few antennas. Chimney spacing, ridge height and the placement of vents and antennas are estimates. The rooftop letters are omitted for the current model.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Main brick | #bd9670 | M_STONE |
| Pilasters and quoins | #98594d | M_STONE |
| Cornice, portal and joinery | #f5eee2 | M_STONE and kit |
| Sheet-metal hips | #6f8291 | M_STONE |
| Flat roof | #4a4d52 | M_STONE |
| Corner decks and cornice flashing | #9c5344 | M_STONE |
| Casements | #414a54 | Facade kit pane modes |

## 6. Ground

The entrance fixes the vertical datum at the game's sampled terrain. Continuous wall bases extend below the terrain around the full U. The portal steps and low side wall project less than 2.5 m from the north-east face. The hull replaces the shell whose centre falls in the court. The original court outline supplies the walls and the roof follows the courtyard notch. The separate map garage has its own footprint, walls and roof.

## 7. Night and hours

Night check: no night photo (the supplied bridge series shows the building in daylight), family default.

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Tall court casements at the north-east stair | Mixed office panes | Office profile | `kit_night("office_rows")` and `kit_casement` |

By day and in rain: the white cornice separates ochre brick from the dark roofline, and the raised seams catch light along the blue-grey pitches. The kit also lights the outer office casements.

## 8. Detail level and budget

L2. Triangle budget 8100 (7331 measured) in `check_mesh_quality.gd`. Budget exception for three long elevations, two end elevations, three courtyard walls, and the articulated roof and terrace volumes. The facade uses kit casements, bands, pilasters and stairs. The standing seams use the kit's pitched roof part.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | Closed U-shaped walls and flat roof | 21.5 m high, wings about 14 m deep | Building 80's footprint | M_STONE | 1 |
| court_deck | Flat roof with cutout for mapped garage | One storey, 4.3 m | Courtyard floor | M_STONE | 1 |
| brickwork | Pilasters, piers, bands and casements | Six rows, seven pairs per main face | Three long sides and wing ends | M_STONE and kit | 2 |
| upper_ranges | Chamfered attic walls and seamed hips | 3 m attic walls | Middle of the three outer ranges | M_STONE and kit | 3 |
| terrace_decks | Flat decks with parapets | About 6 × 6 m | Four outer corners | M_STONE | 3 |
| end_roofs | Two seamed hips | 1.25 m roof rise | Inner halves of the south-west tips | M_STONE | 3 |
| roof_plant | Capped stacks, vents and antenna masts | Up to 2.12 m above deck | Behind the raised ranges | M_STONE | 3 |
| portal | Stone jambs, lintel, double door and enclosed stair | Two storeys, 2.22 m stair projection | Middle of north-east elevation | M_STONE and kit | 4 |
