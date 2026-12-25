# Zamek Ujazdowski: spec

Site key `ujazdowski` (`game/scripts/landmarks/ujazdowski.gd`, `_build_ujazdowski`, `_uj_*`). Rebuilt whole on
2026-12-24 (F: the castle as a reel place, frame 9807). The first version of 2026-11-01 was made from the
OpenStreetMap outline alone: round towers, wings 10 m deep round an open lawn, a classical portal; none of the three
is there. Sources: Google 3D Tiles through six orbits, four faces, the top and the game's own camera
(`refs/ujazdowski/3dtiles/`), GUGiK LoD2 for the heights, Google Street View of June 2026 and 2011
(`refs/ujazdowski/streetview/`), a drone photo and a corner photo of the project's store. All local reference, never shipped.

## 1. Identity

Ujazdowski Castle (ul. Jazdów 2): built for Sigismund III from 1619, burnt in 1944, pulled down in 1954, rebuilt from
1975, now the Centre for Contemporary Art. What makes a passer-by say its name, in order:
1. A white square block with four **six-sided corner towers** under green copper bells with an onion on top.
2. One continuous copper-green roof round the block, steep outside, long inside, with tall white chimneys on the ridge.
3. The courtyard under a **white tent roof**, barrel dormers on all four sides of it.
4. Two regular rows of windows in stone frames under straight metal-topped hoods; an arched gate in the west front.
5. The big exhibition banners beside the gate.

## 2. Massing

3D check: refs/ujazdowski/3dtiles/ujazdowski_top.png 2026-12-24, with the orbits `ujazdowski_h000.png`..`ujazdowski_h300.png` and the faces `ujazdowski_face002.png`..`ujazdowski_face272.png`.

Frame: origin (460.5, 1601.7), u along the north wall (2.25 degrees off east), v south. Heights over the plinth's foot.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| block | outline 50.8 x 51.5 m, eave 8.8 m | eave about 13 m, ridge about 22 m | fixed: walls u -27.4..23.4, v -25.5..26.0, eave 13, ridge 21.8 (LoD2) |
| courtyard | 31 x 42 m by the old model | 23 x 17.5 m under a white tent | fixed: u -11..12.2, v -8.3..9.2, tent ridge along u |
| corner towers | four 6.7 m rounds, 16 m | six-sided, three storeys, bell and onion, about 29 m | fixed: were eight-sided drums with pointed hats |
| east bay | 5.7 x 24.6 m | own roof standing over the main ridge | fixed: eave 12.4, ridge 24.1 |
| glass tent at the bay | not mapped | restaurant's clear tent on the escarpment | differs: hidden behind the castle from the reel's camera, left out |
| Laboratorium | house of 16.4 x 50.2 m | white house with a red roof | not ours: site ujazdowski_lab |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| west | the forecourt | 270 | refs/ujazdowski/streetview/lKrGy15IMVpJHF4qABU7Aw_h040.jpg, refs/ujazdowski/streetview/1YE2s5opcIYxAmZUn5oYlA_h110.jpg | yes | eleven windows up, ten low ones and the arched gate, a string course, banners before the wall |
| north | the car park | 0 | refs/ujazdowski/streetview/0POSyPj5SV64fp5TSv8JRg_h160.jpg | yes | uneven bays, two small windows between the rows, two side doors, pale aprons |
| south | the lane to the Laboratorium | 180 | refs/ujazdowski/streetview/lKrGy15IMVpJHF4qABU7Aw_h110.jpg | no | the same rows, the café's corner; the middle built from the 3D view |
| east | the escarpment and the canal | 90 | refs/ujazdowski/streetview/MjEVAyedb8xWXxtMb3pX0A_h270.jpg | no | the bay with three arches at its foot, four windows up, two small ones on the left |

Walls: white lime plaster on a low pale stone foot, a moulded cornice under the eave. Each window has a stone frame, a
cross-barred casement and a straight hood whose top is grey sheet metal; upper windows stand on a pale panel. A metal-topped
string course runs round the block and the towers. The gate is a brown arch with a keystone and two lamps. The banners
carry our own flat pictures.

## 4. Roof

Copper sheet with standing seams: a flatter foot, a steep outer slope, a ridge right round, long inner slopes to the
court. Twelve plastered chimneys with dark flues on the ridge; 22 barrel dormers round the court, four small pointed ones
on the north and south slopes. The towers' bells narrow to a slim neck and an onion.

## 5. Colour and material

Plaster `#efece4`, stone foot `#c9c4b8`, trim `#d9d4c7`, sheet metal `#5c6462`, copper `#74a592` and `#679583`, bells
`#5f9482`, tent `#f5f4ef`, gate `#4b3b2e`. The city's own surface (M_STONE, M_GLASS, M_LAMP); no new material or draw call.

## 6. Ground

Car walls follow the outline and the towers (47 edges). The lawns along the walls, the paved forecourt and the car park are
the map's; the café's umbrellas, the bike racks, the stones and the footbridge's arch are `ujazdowski_park.gd`.

## 7. Night and hours

Night check: no night photo (none in the store, Commons refused the search on 2026-12-24), family default
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the two lamps beside the gate | warm HOTEL_LAMP | dusk to dawn | M_LAMP boxes in `_uj_front` |

By day and in rain: the afternoon sun lights the west front and the inner slopes while the north side stays blue; the wet forecourt mirrors the white wall.

## 8. Detail level and budget

L2, triangle budget 7600 (exception: the subject of a reel frame, a block of 52 x 52 m with four towers, a court and 22
dormers; about 6,360 measured, one site mesh, no draw call of its own).
Shots: `tools/turntable.sh ujazdowski`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | prism, foot and cornice | 50.8 x 51.5 m, 13 m high | the block | M_STONE | 1 |
| towers | hexagon prisms, six-step bells | r 3.45, 29 m high | four corners | M_STONE copper | 1 |
| ring_roof | seamed pitches, ridge beams | ridge 21.8 m | round the court | M_STONE copper | 2 |
| chimneys | boxes with caps and flues | 1.7 m over the ridge | along the ridge | M_STONE | 2 |
| court | walls, tent of two slopes | 23.2 x 17.5 m | middle | M_STONE | 3 |
| court_dormers | boxes with barrel tops | 1.9 m wide | round the court | M_STONE, M_GLASS | 3 |
| windows | casements, frames, hoods | 1.4 m wide | all fronts | M_GLASS, M_STONE | 4 |
| bay | prism, hip roof, arches | 5.9 x 24.7 m | east side | M_STONE, M_GLASS | 2 |
| banners | thin boxes with flat shapes | 5.2 x 7.3 m | west front | M_STONE | 5 |
