# Czackiego and Traugutta, the west edge of the square

Sites `not_dom_technika` (Czackiego 3/5), `traugutta_west` (the block between Traugutta, Czackiego and
Mazowiecka) and `czackiego_biura` (Czackiego 7, the office on the lane to the south, the office
house in the yard) in `game/scripts/czackiego_rows.gd`, drawn by `rynek_houses.gd`; the arched street
fronts by `uw_campus.gd` `_build_uw_block`. Written 2026-12-26.

## 1. Identity

1. Dom Technika: a cream front with giant pilasters, a pediment in the middle, green sheet roof.
2. Behind it a white hall under a grey hipped roof that stands out of lower green ones.
3. The Traugutta block: one roof terrace 6 m deep all along three streets, a storey set back behind it.
4. A cut corner at Traugutta and Czackiego, a cream yard with six rows of windows.
5. Offices with wide windows in a stone grid, each with a set-back top; Brain Embassy between them keeps its own model.

## 2. Massing

3D check: refs/kp_czack/3dtiles/kp_czack_top.png 2026-12-26 and its four orbit views; heights from the laser roofs.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Dom Technika: street house | one block with the hall | eaves 27.6 m, green ridge 31.5 m, gable over the middle bay | fixed |
| Dom Technika: hall | in the same block | low roofs 22.6 to 26 m, raised hipped roof to 30.5 m | fixed: four volumes |
| Traugutta block | two stacked outlines | street walls to 29.0 m, terrace, set-back storey to 33.1 m, stacks to 36 m | fixed: three wings and the cut corner |
| Czackiego 7 | one block | 30.0 m, attic storey 33.6 m | fixed |
| Brain Embassy, Czackiego 15/17 | one block | 29.9 m, two set-back storeys to 36 m, green edge | not ours: `brain_embassy` stands there |
| south office | one block round a small yard | 30.2 m, set-back storey 33.1 m | fixed: three wings |
| office in the yard | a block with a photo front | 27.4 m, almost flat felt roof with a row of vents | fixed |
| shed in the Traugutta yard | small block | low plant house | not ours: stays the plain map block |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Czackiego, north part | the street, east | 270 | refs/kp_czack_st/street/465141011436036.jpg; refs/kp_czack_st/street/938914793560282.jpg (Mapillary, 2020-09) | yes | rusticated arches, tall first floor between pilasters, pediment |
| Czackiego, south part | the street, east | 270 | refs/kp_czack_st/street/431036744785046.jpg; refs/kp_czack_st/street/1056737938183883.jpg (Mapillary, 2020-09) | yes | grey plaster with a tall arched gate, then a stone grid of windows |
| Traugutta | the street, north | 180 | refs/kp_czack_st/street/457931058633580.jpg (Mapillary, 2020-09) | yes | banded ground floor with round-headed windows, three plain storeys |
| Yards | inner courts | 0 | none (closed yards; read from the 3D view) | no | cream plaster, even rows of windows |

## 4. Roof

Green sheet on Dom Technika, grey sheet on the terraces, dark felt on the set-back storeys, with the stacks the 3D view shows.

## 5. Colour and material

Plaster and stone from the 2020 photos and the 3D view, in each row's `col`, `base` and `back`.

## 6. Ground

Colliders follow each volume, so the two yards and the lane between the offices are open.

## 7. Night and hours

Night check: no night photo (the 2020 photos are by day), family default
Family: residential grid, screens and shop glass
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | whole block | warm | evening | nothing beyond ordinary room lights in offices |

By day and in rain: the terrace sheet shines after rain; low sun lights the pediment in the morning.

## 8. Detail level and budget

L2 each house, budget 13200 triangles for the largest site (not_dom_technika 7700, traugutta_west
13200; `check_mesh_quality.gd`). Exception over L2: each site is a block, up to 230 m of street front.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street house | long gabled house | 57 by 19 m | Czackiego | cream stone, green sheet | pilasters, pediment |
| hall | hipped hall | 24 by 24 m | its yard | white plaster, grey sheet | raised roof |
| traugutta wings | three wings, cut corner | 90, 42 and 41 m | round the yard | sand plaster | terrace, set-back storey |
| czackiego 7 | street house | 27.7 m front | middle | grey plaster | one tall gate |
| offices | a street house and a U block | 38 m fronts | south end | stone grid | set-back tops |
