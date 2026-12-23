# Mennica Legacy Tower (the bank's head office)

## Identity

Prosta 18, Wola (Goettsch Partners with Epstein, 2020), the head office of mBank; in the game MBĄK.
Site `mennica`, footprint x -2134..-2089, z 65..157, on the north side of Prosta between Żelazna and
Rondo ONZ, its broad round corner towards Prosta. What makes it itself:

1. **Two L-shaped glass blades** round one body: the south-west one turns a round corner to Prosta,
   the north-east one a round corner to the lane. They pass each other at two sharp corners.
2. **The sloping top**: 140 m at the south-east tip, falling to about 106 m at the north-west.
3. **The green recess** the full height of the south-east corner (and a narrower one north-west).
4. **The south face steps out** every third floor towards its tip, a ladder of thin ledges.
5. **Silver fins**: every bay of the wall is turned a little (a saw-tooth), so its edge catches light.

F, 2026-12-22: "the shape of this skyscraper is wrong". The old model was the mapped outline pulled
straight up to a flat 140 m.

## Massing

3D check: refs/mennica/ortho.jpg 2026-12-22 (no 3D view: Google's 3D Tiles still show the building
pit, seen again on 2026-12-22 in refs/mennica_t/3dtiles/mennica_t_h000.png)

Heights were measured on two street photos. A camera fitted to the mapped corners of both buildings
gives the west face's top (refs/mennica/1.jpg); the south tip's silhouette (1.jpg and 2.jpg) shows ten equal
three-floor tiers from the 13 m soffit and a crown of 1.38 tiers, which makes a floor 3.72 m with the
published 140 m. The view from Varso (12.jpg) gives the east blade: lower than the south tip by about
7 m where they meet. Expect 2 m of error on the sloping edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Shaft at (-2112, 126) | h 140 m flat, 22 corners, 71 x 33 m | orthophoto and 1, 2, 12.jpg: two blades with a sloping top, 140 m SE tip, 133 m SE end of the east face, 129.5 m at the SW corner, 110 m NW, 106.5 m north tip | fixed: two blades with their own top line |
| Corner recesses | two notches of 1 to 7 m in the outline | 12.jpg and 1.jpg: green glass set about 5 m in, the full height | fixed: notches deepened, own green glass |
| South face | one straight wall | 1, 2 and 12.jpg: each three-floor tier stands about 0.45 m further out at the tip | fixed: eleven tiers, 4.5 m at the crown |
| Roof | flat cap | orthophoto: floors stepping up to the south behind open screens, plant in two nested ovals | fixed: five deck levels, two ovals with sloping rims |
| North wing at (-2119, 88) | h 20 m, 42 x 25 m | orthophoto and 12.jpg: five storeys, planted roof terrace with a small pavilion | fixed: 20.4 m (two floors over the soffit), garden and pavilion |
| Lobby at (-2111, 121) | h 13 m, 19 corners, 62 x 26 m | 9 and 10.jpg, Street View: set in behind columns on the passage and Prosta, flush with the shaft on the lane | fixed: the mapped line kept (the old model set it 5 m further in) |
| Sixteen posts | h 13 m, 1 x 1 m each | 9 and 10.jpg: round brushed-steel columns | match |
| West building at (-2153, 125) | h 28 and 36 m | orthophoto: separate building across the passage | not ours: site `mlt_west` |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Prosta | 0 | refs/mennica/2.jpg | yes | eleven three-floor tiers stepping out to the right, a round left corner, the name in the crown |
| south-west | Prosta and Żelazna crossing | 315 | refs/mennica/1.jpg | yes | the west face's silver fins every 2.7 m under a top that falls to the left, the green recess at its far end |
| south-east | Rondo ONZ and Varso | 45 | refs/mennica/12.jpg | yes | south blade, green recess with V-shaped floors, finned east face with its own sloping top and second name |
| east | the lane | 90 | refs/mennica/streetview/k3M4IgDnopoWdUF5iAbqKQ_h218.jpg | no | flat finned wall over a flush three-storey glass lobby, the wing's fins down to the ground |
| north | Pereca | 180 | refs/mennica_ne/streetview/tIhTsheLxglQwx6snNOFBA_h240.jpg | no | the round north-east corner over the five-storey wing |
| north-west | Żelazna and Pereca | 225 | refs/mennica_nw/streetview/SEalCffDt4K-KOF7NRNS7A_h130.jpg | no | the narrow recess between the two blades, the top low on this side |

Bays 2.7 m (two panes of 1.35 m), the edge of each 0.42 m out (0.2 m on the south) with a silver return and a silver strip; the round corners
are flush. `kit_rhythm` is not used: the grid is even on every side in the photos.

## Roof

From refs/mennica/ortho.jpg: three pale terraces step up from the north, each edge bending south at
the round corner; then two nested ovals of grey panels on the tower's long axis, coolers in rows
inside the inner one. The screens of both blades stand open above the decks with pale grey backs.

## Colour

Glass `#37547a` (blue mirror), fins `#c6ced4`, recess glass `#2f6664`, screens' backs `#8b949b`,
decks `#b9bdbd`, plant ovals `#7c858d`, lobby stone `#8a4a32`, columns `#c9ced3`.

## Ground

The passage and Prosta sides are an open arcade 13 m high on round columns, with a copper-red stone wall
behind. The lane side is glass flush with the shaft. The plaza, fountain and trees are the map's own.

## Night and hours

Night check: no night photo (none found on Commons, Mapillary or Street View), family default
Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the crown of both blades by the south-east corner | white | all night | neon sign |
| lobby | the copper wall and the glass round it, a line of light under the soffit | warm white | all night | M_PAVILION, M_LAMP strip |
| aviation | the south-east tip, the east blade's end, the north tip | red | all night | `_red_lamp` |

By day and in rain: the west fins go gold in low sun, the south curve mirrors the sky; wet paving in
the arcade reflects the lit copper wall.

## Detail level and budget

L2. **3000 triangles** (2,224 used). One mesh in the city's shared material, no new
draw call. Shots: turntable, facade sheet, Prosta from the west and the view from Rondo ONZ.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| `_mn_blade` SW | saw-toothed bays, eleven tiers on the south | 80 m long, top 110 to 140 m | west and south | M_SKIN S_MIRROR, returns M_STONE | 1, 2, 4, 5 |
| `_mn_blade` NE | saw-toothed bays | 78 m long, top 133 to 106.5 m | east and north | M_SKIN S_MIRROR, returns M_STONE | 1, 2, 5 |
| `_mn_recess` | glass notch | 5 m deep, to 130 and 106.5 m | SE and NW corners | M_SKIN S_MIRROR, green | 3 |
| `_mn_decks` | five levels, two ovals, four plant units | 102 to 126 m; ovals 38 x 26 and 26 x 15 m | roof | M_STONE | 2 |
| `_mn_base` | lobby, columns | 13 m high | under the shaft | M_PAVILION, M_STONE | arcade |
| `_mn_wing` | glass box, roof garden, pavilion | 42 x 25 x 20.4 m | north | M_SKIN S_MIRROR, M_STONE | wing |
| `_mn_signs` | two lit names | 14 and 10.5 m wide | crown, by the SE corner | neon atlas | the bank's name |
