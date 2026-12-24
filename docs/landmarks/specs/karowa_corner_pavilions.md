# Low houses on the corner of Karowa and Wybrzeże Kościuszkowskie

Site key `karowa_corner_pavilions` (`_build_karowa_corner_pavilions` in
`game/scripts/landmarks/kladka_west.gd`), 2026-12-24. Four unnamed outlines of `centrum.json`:
centres (-62, -1170), (-97, -1143), (-73, -1147) and (-106, -1134), on the south side of Karowa at
its foot, the long faces turned south-west and north-east. No name or number was read on any
photo, so the identity is the outlines and the 3D view, not an address. Seen from above in the
footbridge reel (camera from the south-west).

## 1. Identity

1. A white pavilion: low wings with a wide eave, a higher flat-roofed hall with a band of small
   square windows on every side.
2. A pale hall with a dark roof raised in the middle and a window strip under it.
3. A brown-red lean-to roof along the pale hall's north-east side.
4. A flat gallery joining the two, and a blue canopy at the white pavilion's entrance.

## 2. Massing

3D check: refs/kl_low8/3dtiles/kl_low8_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| White pavilion at (-62, -1170) | h 7.6 m, 19 corners, 38 x 35 m | Low wings with notched corner blocks and a recess, a set-back higher hall 35 x 20 m | fixed: wings to 4.8 m, hall to 8.0 m |
| Pale hall at (-97, -1143) | h 7.6 m, 19 corners, 37 x 21 m | Low wings, a raised middle 28 x 10.5 m with a shallow roof | fixed: wings 4.4 m, raised walls 6.9 m, ridge 7.7 m |
| Gallery at (-73, -1147) | h 4.3 m, 3 x 20 m | A flat dark-roofed passage | fixed: 3.3 m |
| Annex at (-106, -1134) | h 7.6 m, 11 x 7 m | A small porch box and concrete frames beside it, not a 7.6 m block | fixed: porch 3.3 m, three frames 3.25 m |
| Brown lean-to north-east of the pale hall | not mapped | A tiled low roof 19.5 x 4 m | fixed: added, 3.0 m walls, roof to 3.8 m |
| Flat-roofed house west of the pale hall and the glasshouses east | mapped | Separate houses | not ours: other buildings |

Heights are estimates from the orbit views (no LoD2 here).

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South-west | the yard and the reel | 45 | refs/kl_low8/3dtiles/kl_low8_h045.png, refs/kl_low8/street/map_1894725854820375.jpg | yes | three wide doors, window bands, dark red doors on the pale hall |
| North-west | Karowa | 135 | refs/kl_low8/street/map_1894725854820375.jpg, refs/kl_low8/street/map_936832592746234.jpg | yes | white walls, flat parapets, dark shuttered windows, dark doors |
| North-east | Wybrzeże Kościuszkowskie | 225 | refs/kl_low8/street/map_936832592746234.jpg | no | corner wings and a recess with doors behind the fence |
| South-east | the yard | 315 | refs/kl_low8/street/map_181166407292132.jpg | no | plain walls with a few small windows |

Ordinary windows are `kit_casements` without bars; the clerestory is `kit_panes`.

## 4. Roof

Grey flat roofs with pale parapet slabs. The white hall carries a row of four silver cowls, a long
box unit and twelve small vents; the pale hall a shallow gabled dark roof with two vents; the
lean-to a brown-red mono-pitch.

## 5. Colour and material

White #e2e0da, trim #c8c6bf, roof grey #62666d and #53575f, cream #d8d1bd, brown #6e483b, door
red #6e2f2c, canopy blue #5b839b. Everything in the city's one building surface.

## 6. Ground

A grey terrace 0.45 m high, 1 m round the white pavilion. Collision on the terrace, the pale hall,
the gallery, the annex and the lean-to. The white pillar fence along both streets is the map's
(`centrum.json` lines), not this site's.

## Night and hours

Night check: no night photo (none in the reference packs), family default
Family: residential grid
Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | a few windows by chance | warm white and cool | evening | kit_casements, kit_flat(6.0) |

By day and in rain: the white walls take the low sun; the dark flat roofs mirror the sky when wet.

## 7. Detail level and budget

L2, 1477 triangles, budget 2500.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| terrace | offset ring | 0.45 m | round the white pavilion | M_STONE grey | 1 terrace |
| wings | outline prism, eave slab | to 4.8 m, eave 0.45 m out | (-62, -1170) | M_STONE white | 1 low wings |
| hall | box, parapet slab | 34.7 x 20.4 x 3.2 m | on the wings | M_STONE white | 1 window band |
| squares | kit casements | 0.9 x 0.85 m | round the hall, the fronts | M_PANE | 1 windows |
| pale | outline prism, raised middle, gable | 28 x 10.5 m, ridge 7.7 m | (-97, -1143) | M_STONE cream | 2 raised roof |
| lean-to | walls, sloped quad | 19.5 x 4.2 m | north-east of the pale hall | M_STONE brown | 3 brown roof |
| gallery | outline prism | 3.3 m | between the two | M_STONE | 4 gallery |
| canopy | slab on two posts | 5.5 x 4.2 m | north-west corner | M_STONE blue | 4 canopy |
