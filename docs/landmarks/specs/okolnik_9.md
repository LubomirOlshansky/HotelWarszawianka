# Okólnik 9

## 1. Identity

ul. Okólnik 9, the white house between the corner slab and the Krasiński Library, footprint about x -164 to -133, z -129 to -108 (map outline 10182). The way sign on the corner names Okólnik 9 and 9A.

1. A narrow white street front with paired windows, small iron balconies and an attic floor over a cornice.
2. A long low wing along the slab, with a stair tower at its end.
3. A grey-green metal roof that leans on the slab.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street block | one bent outline, 17.5 m | 17 x 9.9 m, eaves 20.4 m | fixed: height |
| Court wing | the same outline | 12.7 x 7 m, the same eaves | fixed: height |
| Stair tower | none | 2.8 m wide, 2 m over the eaves, round light | fixed: added |
| Library | the wall to the north | low halls | not ours: site bibl_krasinskich |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Okólnik | 90 | refs/okolnik_s/streetview/zjf9qpVgXuQLy2gydc5TFg_h315.jpg; refs/y_slabe/streetview/zjf9qpVgXuQLy2gydc5TFg_h300.jpg | yes | two pairs of windows a floor, a stone balcony on the first floor, iron ones above, attic floor over the cornice |
| North | the library yard | 180 | none (closed yard; read from the 3D view, h180) | no | paired and single windows, the stair tower at the west end |

The front was behind a scaffold in the 3D view; the street photo shows it finished. Sills on the street at 1.9, 6.2, 9.8 and 13.2 m, attic 17.7 m.

## 4. Roof

One seamed metal slope from the slab down to the yard, hipped to the street, two white stacks.

## 5. Colour and material

Walls #dedcd6, dressings #eceae4, roof #4f5f61, black iron.

## 6. Ground

Stands at about 7.0 m. Both volumes collide.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the flats' own windows light it |

For the light reel every pane is listed by `FacadeKit.reel_sites["okolnik_9"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the street front faces the morning sun; its balconies draw short shadows.

## 8. Detail level and budget

L2. Triangle budget 1500. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV (F, 2026-12-22).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| volumes | two prisms | 17 x 9.9 and 12.7 x 7 m, 20.4 m | map outline | plaster | 2 |
| windows | kit_home_window | about 1 x 2.1 m | street and yard | white frames | 1 |
| balconies | kit_balcony_run | 3.2 and 5.5 m | street front | iron, stone | 1 |
| roof | _o9_roof | rise 2.9 m | over both volumes | metal | 3 |
| stair tower | box and _hip | 2.8 x 3.9 x 23.9 m | west end of the wing | plaster | 2 |
