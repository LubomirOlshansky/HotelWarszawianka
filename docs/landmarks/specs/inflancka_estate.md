# The estate by Inflancka and the triangle by Stawki

## 1. Identity

Two sites in `landmarks/inflancka_estate.gd`: `inflancka_estate` and `stawki_triangle`.

1. White houses of eight storeys round a long garden, with taller heads at the corners.
2. A 15-storey house in the south-west corner: dark balcony ribbons on its long sides, blank white ends.
3. The garden stands on the garage's roof: lawns, brick-red paths, three red play squares.
4. Beside it a beige tower on a sharp three-cornered plot, with lower beige wings round a court.

## 2. Massing

3D check: refs/inflancka_estate/3dtiles/inflancka_estate_top.png 2026-12-26, with the four orbit views in the same folder

The map has only the shared garage (one flat outline, 4.3 m), so the game drew a grey slab. Positions
and sizes are measured against the view from above, with the lean of the roofs taken out.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| North row, two street wings | inside the garage outline | 14 m deep, eight storeys, a paved court between them | fixed: added, 26 m |
| North row, three taller heads | absent | one storey more than the wings | fixed: added, 29 m and 37 m |
| East wing and its corner head | absent | nine storeys and a white tower of twelve | fixed: added, 29 m and 40 m |
| South row | absent | eight storeys, three steps back towards the garden | fixed: added, 26 m in three parts |
| South-west tower | absent | the tallest house, a wide slab | fixed: added, 48 m |
| West wing | absent | eight storeys along the side street | fixed: added, 26 m |
| Triangle, tower | 64 m, 5 corners | sharp prow to the west, flat roof with plant | match |
| Triangle, wings | 28, 28, 15 and 15 m | beige wings with green roofs round a court | match the map's heights |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North wings | Inflancka | 180 | refs/inflancka_estate/street/map_1450525805304371.jpg refs/inflancka_estate/street/map_305301087671026.jpg | yes | pale panels with narrow tall windows, a dark ground floor behind piers, cars parked nose-in |
| West wing | the side street and the green | 90 | refs/inflancka_estate/street/map_222084292702341.jpg refs/inflancka_estate/street/map_965595624253007.jpg | yes | the same windows in a pale grid, street trees in front |
| South row | the lane by the triangle | 0 | none (no open photo from the lane) | no | 3D view: dark balcony ribbons between white bands |
| South-west tower | Stawki | 0 | none (trees and the bend hide it in the open photos) | no | 3D view: ribbons on the long sides, blank white ends |
| Garden sides | the garden | 0 | none (a closed garden) | no | 3D view: upright windows in white walls |
| Triangle | Stawki and the lane | 0 | none (no open photo faces it) | no | 3D view: beige walls with a close grid of upright windows |

## 4. Roof

A stone-coloured parapet round a brown-green planted deck, pale slabs under white air units and lift
heads, about one for every 7.5 m.

## 5. Colour and material

Walls #dedad2, the tall house #eeece7, glass #3b4046, ribbons #33373c, planted decks #7d7060, triangle
#cbb291. The shared building material only.

## 6. Ground

The garden deck stands 0.35 m over the ground: paths #a8705c, lawns #6f8f45, play squares #a9473f,
clipped hedges. Cars collide with the houses.

## 7. Night and hours

Night check: no night photo (every open photo of the estate is a daylight one), family default

Family: residential grid

Profile: flats_rooms

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | the windows alone | none | evening | `kit_panes` under `flats_rooms`, rooms lit by chance |

By day and in rain: the white walls stand out against the dark office glass across the street. Wet paving
in front of the wings picks up the lit rooms.

## 8. Detail level and budget

L2, triangle budget 11000 (exception: 21 houses in two sites, 6,969 and 3,457 triangles measured).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| houses | prisms with a parapet | 15 rings, see `IE_HOUSES` | the estate's own frame | pale panels | 1 |
| tower | prism with ribbons | 47 x 22 x 48 m | south-west corner | white panels | 2 |
| garden | low slabs and hedges | 146 x 60 m | inside the ring | brick, grass | 3 |
| triangle | five prisms | map outlines | beside Stawki | beige panels | 4 |
