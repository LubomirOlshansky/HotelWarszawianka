# The tall blocks and the corner tower round Plac Mirowski: spec

Site keys `marszalkowska_111a`, `graniczna_4` (`_build_mirow_slab`) and `jpii_32` (`_build_jpii_32`) in
`game/scripts/landmarks/mirowska.gd`, 2026-12-24.

## 1. Identity

1. **Two large-panel slabs of 1972** (Osiedle Za Żelazną Bramą), 86.5 m long, with columns of white balconies.
2. **A blank shaft with two dark slits** on each long side, past the middle.
3. **The red roof** of Marszałkowska 111A, grey on Graniczna 4.
4. **The stone corner tower of 1954** at Jana Pawła II 32: a pale arcade, giant pilasters, a deep cornice.

## 2. Massing

3D check: refs/hm_slab1/3dtiles/hm_slab1_top.png 2026-12-24 (also hm_slab2, hm_jp32_top.png)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slabs | one box each | 86.5 x 15.2 m, 51 m | match |
| Set-back tops | none on the map's box | 43 m long, up to 54.4 m | fixed: new |
| Stair shafts | none | 9.6 m wide, 1.8 m back, two dark slits | fixed: new |
| Corner tower | two boxes | an L, 29 m, arcade below, chimneys on top | fixed: one body |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Slabs, west | the park and the market | 90 | refs/hm_st_JP/street/map_273084584554627.jpg | yes | rows of white balconies between grey panels, far behind the square |
| Slabs, east | Marszałkowska and the Saxon Garden | 270 | none (the 3D view; not seen from the reel camera) | no | the same rows, the shaft past the middle |
| Tower, east | aleja Jana Pawła II | 270 | none (the 3D view, hm_jp32_h270) | no | the arcade and triple windows between pilasters |
| Tower, west and south | the yard and Elektoralna | 90 | none (the 3D view, hm_jp32_h090) | no | the same bays |

## 4. Roof

Flat: red #a4434b on Marszałkowska 111A, both levels; grey #70757d on Graniczna 4; vents on each level. The tower
has dark sheet and eight stone chimneys.

## 5. Colour and material

Panels #bcc2cc, end walls #d6d9de, balconies #eceef0, glass #38414b; the tower's stone and arcade are `JP_*`. No new material.

## 6. Ground

Shop bands along the slabs' foot. The outlines stop the car. No cards: they are backdrop.

## Night and hours

Night check: refs/hala_mirowska/night/hall_3189607994596358.jpg 2026-12-24 (the corner tower: a dark arcade, a few lit windows, no floodlight; the slabs are not in it)
Family: residential grid
Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | none | none | none | homes only: the lit windows come from kit_night, no light of their own |

By day and in rain: the afternoon sun picks out the balconies' white edges; the wet car park mirrors the slabs.

## 7. Detail level and budget

L3, budgets: `marszalkowska_111a` and `graniczna_4` 6400 triangles each (5328 measured), `jpii_32` 1250 (1006 measured).

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism with shaft recesses | 86.5 x 15.2 x 51 m | the outline | M_STONE | 1 slabs |
| top | box | 43 x 11.9 m, to 54.4 m | over the middle | M_STONE | 3 red roof |
| balconies | ledges and dark panes | 17 storeys, 14 columns a side | both long sides | M_STONE, M_GLASS | 1 balconies |
| slits | dark strips | 0.7 m wide | the shafts | M_STONE | 2 shaft |
| tower | L-shaped prism with arcade, pilasters, cornice | 20.7 x 22.3 x 29 m | corner of Elektoralna | M_STONE | 4 tower |
