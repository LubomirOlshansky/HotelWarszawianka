# Stadion Leguminy (Legia's ground, Łazienkowska): spec

Site key `legia` (`_find_legia`, `_build_legia` and its helpers in
`game/scripts/landmarks/ujazdow.gd`). First written 2026-11-01 from `centrum.json` alone,
rewritten 2026-11-15 from twelve Mapillary street photos of the Łazienkowska fronts, and
rewritten again 2026-11-28 **shape first from 3D Tiles** (Cesium ion, `tools/tiles3d/render.mjs`:
eight orbits at pitch -30, four square-on faces, the top view; `refs/legia/3dtiles/`, reference
only, never committed, shipped, traced or posted). On 2026-12-24 (the Legia and Torwar reel) the inside
became real: seats, aisles, boards, goals and the pitch are the place script `game/scripts/legia_bowl.gd`,
the main stand got its leaning grey roof and the folds went shallower. The name is the parody "Stadion Leguminy" (the
club name and crest are a brand: no crest, no real lettering).

## 1. Identity

1. A rectangular roofed bowl, long axis about north-south (top view).
2. The roof is the signature: one full rectangle of white **folded plates** about 20 m wide all
   round, the outer edge a zigzag in plan and in height, a diagonal ridge to each corner, and a
   dark grey polycarbonate band round the hole over the pitch (top view, every orbit).
3. Under the zigzag eave a dark upper band (dark glass and grey cladding; dark red on the north
   side), a white fascia, the open concourse behind slim white columns, banners between them
   (faces 000, 180, 270).
4. The whole bowl stands on a podium deck about 7.5 m over Łazienkowska, whose north front is a
   row of shop and office bays (face 180); on the east and south the deck is the plaza, with
   concrete stair blocks between the columns (faces 000, 270).
5. On the west the kept pre-war main stand front: three storeys of light grey wall in three
   wings, tall windows on two floors and small square ones on top (face 090).

## 2. Massing (heights over the pitch, which lies at street level)

3D check: refs/legia/3dtiles/legia_frame.png 2026-12-24 (the reel camera), refs/legia/3dtiles/legia_top.png 2026-11-28, with the map's outlines drawn over it in the right
projection, `refs/legia/work/overlay_top.png`) and the four face views (scale from the 20 m roof
folds and the camera's range).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| roof plan | 27 m octagon, 165 x 202 m with 21 m cut corners | a full rectangle about 160 x 200 m, square corners, ridges at the edge | fixed: rectangle 160 x 200 m (LEGIA_ROOF), corners not cut |
| roof heights | one height, 27 m | eave valleys about 23.4 m (read again 2026-12-24 through the reel camera), ridges and the inner fold line about 27 m | fixed: valleys 23.4, ridges 27 (corners 27.6), fold line 27.5, hole 26.6 |
| roof hole | the 5.4 m outline's hole, about 80 x 124 m | the same, inside a dark band about 10 m wide | match: hole 80 x 124 m, band to 100 x 144 m |
| facade | the octagon, 152 x 193 m | the octagon's long edges under the eave valleys; cut corners under the roof's square corners | match: concourse and glass corners on the octagon; the upper band on the valleys' rectangle |
| podium deck | 5.4 m outline, about 176 x 211 m | the plaza and the north podium at about 7.5 m | fixed: deck 175.5 x 211 m at 7.5 m (the DTM agrees: 7.4 m) |
| main stand (west) | 20 m outline, 8 x 114 m out of the octagon | three storeys to about 14.5 m, a ribbed grey roof leaning up to the eave | fixed: 14.5 m, the roof to 21 m |
| fascia | none | a white band about 10.5 m over the deck | fixed: a white band at 17 to 18 m |
| deck slivers | four 5.4 m parts of 2 to 300 m2 at the deck's edge (1051,1549; 1062,1435; 1147,1394; 1239,1446) | the deck's own edge, no volume of their own | match: inside the deck prism, nothing drawn apart |
| two huts (east) | 4.3 m, 3 x 2 m each, at 1235,1463 and 1238,1428 | two small kiosks on the east plaza past the deck | not ours: outside the zone, the city's own building pass draws them |
| first build's tents | 31.5 m peaks | none (folded plates, highest 27 m) | fixed: removed |

Neighbours in the zone, checked on the top view: the training pitches and the two air domes to
the west and south-west, the Łazienkowska car park to the north and the east plaza's lawns stay
their own (the zone holds only the octagon and the deck rectangle, whose mapped parts are the
stadium's own: the 5.4 m deck and the 20 m main stand).

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | Łazienkowska | 180 | refs/legia/streetview/o1rMLAvsMYWBi81mDQh1Pw_h150.jpg | yes | the zigzag eave on its struts, banners, the concrete band over the shops |
| west | the training pitches | 270 | none (inside the club, the 3D view h090 and the reel camera) | no | the main stand's three wings, the leaning roof |
| south | the canal | 0 | refs/legia/streetview/CAoSFkNJSE0wb2dLRUlDQWdJRHF2YzdGRUE._h000.jpg | no | the raw concourse and its columns behind the canal's trees |
| east | the plaza | 90 | none (the plaza is closed to street cameras, only the 3D view) | no | columns, banners, stair blocks |

- **Deck front** (north, Łazienkowska): concrete #c9cccb, 15 shop and office bays in a rhythm of
  seven, a gap, seven (dark glass #2b3237, lit from inside at night, a concrete lintel), the
  deck's shade over them.
- **Concourse** (7.5 to 18 m): a dark recess #2c3136 3 m in; slim white columns (0.9 m) under
  every roof valley, about 20 m apart; green #2b6e3f and white banners on every third bay; on
  the east and south fronts concrete stair blocks (8 x 3.6 x 3.4 m, #7b7570) between the
  columns; a lit strip under the fascia (the concourse lights).
- **Cut corners**: dark glass #3a4652 (M_GLASS) from the deck to the fascia.
- **Fascia**: a white band #f6f7f4 1.1 m deep at 17 to 18 m round the upper band's rectangle,
  its soffit closing the corners over the glass.
- **Upper band** (18 m up to the plates): dark glass and cladding #3c454e, #5a3a34 on the north,
  its top following the zigzag eave.
- **Main stand front** (west): wall #d8d9d5 over a base band #c3aea8 to 1.8 m; `kit_rhythm` of
  three wings, 11 + 10 + 11 bays with two blind gaps; `kit_casements` (white frames #f1f1ee, no
  bars, 2.6 m tall, sills at 2.3 and 6.2 m) and small `kit_panes` (0.9 m) at 11.2 m; `kit_shade`
  under the cornice at 14.5 m; over it the ribbed grey roof leans on the bowl to 21 m.
- **Sign**: LEGUMINA in green neon, 22 m wide, on the upper band of the north and east fronts; inside, LEGUMINA in
  white seats across the east stand (legia_bowl.gd).

## 4. Roof

Four sides, each from the inner fold line (100 x 144 m, 27.5 m) out to the outer rectangle
(160 x 200 m): N = round(side / 23 m) folds, 2N plate pairs of two triangles. Ridges on the
rectangle at 27 m (corners 27.6 m, the diagonals are ridges); valleys 4 m in at 23.4 m. White
#f6f6f3 and #e8eae7 in turn (M_MEMBRANE). The polycarbonate band #6d7880 from the fold line down
to the hole (26.6 m), its steel ribs every 2.6 m; a dark rim #3b4046 round the hole; the floodlight strip under it (M_LAMP).

## 5. Colour and material

Wall / accent / frame: the stadium's three colours are the white roof and fascia, the dark grey
upper band and recess, and the club green of seats and banners; the main stand is light grey
#d8d9d5 with white frames and a pinkish base. Materials M_STONE, M_MEMBRANE, M_GLASS, M_LAMP,
M_PAVILION; no new material.

## 6. Ground

The deck replaces the old apron and meets the raised plaza on the east and south (the DTM has
the deck at 7.4 m there). Car walls on the deck's edge and on the octagon. The pitch and the seats
stay green in winter: the pitch is heated and the roof keeps the snow off the seats.

## 7. Night and hours

Night check: no night photo (the street photos of the ground are all by day), family default

Family: floodlit stone, neon and letters

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the strip under the rim round the hole, the concourse strip | warm white | all night | M_LAMP faces |
| letters | LEGUMINA on the north and east fronts | green | all night | neon signs |
| lobby | the shop bays of the north deck, the main stand's windows | warm white | evenings | M_PAVILION, kit_casements |

By day and in rain: the white folds take the low sun side by side, light and shade; the wet street carries the
green letters.

## 8. Detail level and budget

L2 (the city's second stadium). Budget 2,000 triangles, set from the plan before the build
(check_mesh_quality BUDGET "legia"): roof plates about 300, upper band about 150, deck and north
bays about 120, main stand front about 520, columns, banners and stair blocks about 350, bowl
and pitch about 150. Built: 1,754 triangles (2026-12-24); 0 z-fights; one mesh in the shared building
material, no draw call added.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| deck | prism + capped ring | 175.5 x 211 m, 0 to 7.5 m | round the bowl | M_STONE #c9cccb, top #b6b4ac | 1.4 podium |
| north bays | flat glass + lintels | 15 bays, 0.3 to 4.25 m | deck's north front | M_PAVILION #2b3237 | 1.4 podium |
| main stand | box + leaning ribbed roof + kit casements and panes | 8 x 114 m, to 14.5 and 21 m | west, out of the octagon | M_STONE #d8d9d5 | 1.5 main stand |
| recess | walls | 7.5 to 18 m | octagon 3 m in | M_STONE #2c3136 | 1.3 concourse |
| concourse lights | strip | 0.4 m | under the fascia on the recess | M_LAMP | 6 night |
| corners | walls | 7.5 to 18 m | the cut corners | M_GLASS #3a4652 | 1.3 corners |
| columns | two walls each | 0.9 m, 7.5 to 16.9 m | under each valley | M_STONE #e2e4e2 | 1.3 concourse |
| banners | panels | 6.5 m tall | every third bay | M_STONE green, white | 1.3 banners |
| stair blocks | prisms | 8 x 3.6 x 3.4 m | east and south fronts, one a bay | M_STONE #7b7570 | 1.4 plaza |
| fascia | prism + soffit | 1.1 m | 17 to 18 m, valleys' rectangle | M_STONE #f6f7f4 | 1.3 fascia |
| upper band | quads | 18 m to the plates | valleys' rectangle | M_STONE #3c454e, north #5a3a34 | 1.3 upper band |
| plates | 2 triangles each | about 10 m a half fold | fold line to the zigzag eave | M_MEMBRANE white | 1.2 roof |
| polycarbonate | quads | 10 m wide | fold line to the hole | M_STONE #6d7880 | 1.2 roof |
| rim + floodlights | strips | 1.6 m, 0.6 m | round the hole | M_STONE #3b4046, M_LAMP | 6 night |
| tiers | stepped rings | 0.4 to 22 m | round the pitch | M_STONE green seats | 1.1 bowl |
| pitch | slab (its grass, lines and goals: legia_bowl.gd) | 111 x 76 m | the centre, on the axis | M_STONE | 1.1 bowl |
| signs | neon word | 22 m | north and east upper band, 20 m | neon | 6 night |

## Not built, and what only the phone can show

- The V struts under the eave, the banners' pictures and sponsors, the mural on the east
  concourse, the stairs inside, the screens.
- Phone: whether the zigzag eave and the folded plates read at the driving zoom, and whether the
  north deck's lit shop bays and the concourse strip read at night.
