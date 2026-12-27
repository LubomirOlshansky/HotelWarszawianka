# Rondo 1 (Rondo ONZ 1): spec

Site key `rondo1` in `game/scripts/landmarks.gd` (`TOWERS` entry, built by `_build_rondo1`). Written 2026-11-08 in a cloud thread from the top-50 photo set F gathered on the Mac (`warsaw-needed-photos/top-50/T03`, Wikimedia Commons photos, reference only, never shipped): T03-01 and T03-02 the roof from Varso, T03-03 and T03-06 the tower by night from Rondo ONZ, T03-05 the tower from the roundabout by day, T03-07 the skyline from the Palace, T03-08 the stepped back from Śliska. Massing from the OpenStreetMap parts in `centrum.json`. Brand as the parody EJ; the clinic's ENELMEDIK kept. Colours, roof and the shape table revised 2026-12-24 from Google 3D Tiles (`refs/rondo1/3dtiles/`, `refs/f_onz_nw`, `refs/f_onz_se`).

## 1. Identity

1. A long slab with a rounded north end turned to the roundabout, in dark grey-green glass with floor bands: from above it reads almost black-green, only at eye level does it mirror a blue sky (3D view, T03-05, T03-08).
2. Its glass runs on above the roof as a screen of open framing, tallest over the rounded end (T03-02, T03-05).
3. A narrow graphite slab on the west side, flat-topped, the tenant's name on it with a yellow stroke (T03-02, T03-05; by night only the name burns, T03-03).
4. The back steps down to the south-west in glass (T03-08).
5. The red-and-white antenna to 192 m (T03-02, T03-05).

## 2. Massing

From the mapped parts: the slab with the rounded end, 159 m; the west block, about 12 x 10 m, 159 m (+1 m parapet); the steps 146, 125, 125 and 80 m; the 20 m base and, in the outline, the car park and the low neighbours in their mapped colours. The antenna's foot on the slab's long axis, 6 m south of its centre.

3D check: refs/rondo1/3dtiles/rondo1_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| slab at -1671, 114 | h 159.0 m, 31 corners, 74 x 20 m | the tall slab with the rounded north end, its glass running on over a sunken roof | match |
| west block at -1688, 138 | h 159.0 m, 6 corners, 12 x 10 m | the solid slab on the west side, warm dark grey with pale louvres | match |
| steps at -1678, 135 to -1681, 158 | h 146, 125, 125 and 80 m | the back stepping down to the south-west | match |
| low parts at -1656, 105 and -1651, 101 | h 20 to 32 m | the entrance hall and glass blade on the east | match |
| car park and annexe at -1611, 160 | h 20 to 30 m, 69 x 13 m | low block with copper-green roofs | fixed: green copper colour |
| metro roofs at -1690, 101 and -1697, 150 | h 4.0 m | the station's glass shelters | not ours: the metro station, dressed by mw_onz |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-west | Rondo ONZ | 225 | refs/onz_st/street/map_1408529587770294.jpg, refs/onz_st/street/map_1539104198261011.jpg | yes | the rounded end in banded glass, the screen over the roof |
| west | al. Jana Pawła II | 270 | refs/onz_st/street/map_1132060545344379.jpg | yes | the long glass side over a green-glass base, the solid slab |
| north | ul. Świętokrzyska | 180 | refs/onz_st/street/map_1281545875946427.jpg | yes | the rounded end from below |
| east and south | yards | 90 | none (yards, no street photo; 3D views f_onz_nw and f_onz_se read) | no | the stepped back, the car park |

Base: the 20 m parts in darker glass, the annexe's roofs in green copper. Middle: the slab and the steps in dark grey-green glass with fine floor lines. Top: the screen, 12 m of open framing (S_FRAME) over the rounded north end falling to 4 m at the south end, along the slab's whole edge; the west block's warm dark grey with pale louvre strips to 160 m, EJ and the yellow stroke on its north and south faces 3 to 9 m under the top.

## 4. Roof

The slab's roof is a well inside the screen, full of plant (`_roof_plant`), a 3 m lattice to 171 m, then the antenna in six red and white pieces to 192 m with a red lamp; parapets on the steps' roofs; three red aviation lamps.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Slab and steps | #434947 | M_SKIN profiled glass |
| Screen | #6d7778 | M_SKIN S_FRAME |
| West block, louvres | #6c6561, #8d8a88 | M_STONE |
| Base | #4e6266 | M_SKIN S_BANDS |
| Roofs, annexe | #8b8f8e, #5c7f75 | M_STONE |
| Antenna | #c8302a / #ecebe6 | M_STONE |
| Name, stroke | white, #ffdb1a | neon signs |

No new material or draw call.

## 6. Ground

The base, the slab, the block and the steps carry the car walls.

## 7. Night and hours

Night check: no night photo (none in the cloud's refs; T03-03 of F's set on the Mac was read on 2026-11-08), family default

Family: office tower

Profile: `skin`

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | EJ with its stroke on the west block, ENELMEDIK over the ground floor | white, yellow | all night | neon signs |
| aviation | roof corners and the antenna's top | red | all night | _red_lamp |

By day and in rain: the rounded end mirrors a strip of sky towards the roundabout; the wet crossing doubles the yellow stroke.

## 8. Detail level and budget

L2; triangle budget 2200 in `check_mesh_quality.gd` (1956 measured: 769 before the roof's plant and the west block's louvres of 2026-12-24; the rounded end has 20 facets, each walled twice, glass and screen).

Shots: `--solo=rondo1 --solo-look=lit --at=-1640,220 --yaw=320 --lift=90 --size=280` by day; the city from the south by day and night.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | mapped outline, rounded north end | 75 x 22 m, 159 m | middle | S_BANDS glass | 1 |
| screen | walls on the slab's edge, sloped top | 12 m to 4 m | over the roof | S_FRAME | 2 |
| block | prism 0.15 m proud, louvre strips | 12 x 10 m, 160 m | west side | M_STONE | 3 |
| name | neon EJ and a stroke | share 0.55 and 0.4 | block, north and south | sign | 3 |
| steps | mapped outlines | 146, 125, 80 m | south-west | S_BANDS glass | 4 |
| base | mapped outlines | 20 to 32 m | ground | glass, car park teal | 1 |
| antenna | lattice and six pieces | 162 to 192 m | slab's axis | S_FRAME, red and white | 5 |
