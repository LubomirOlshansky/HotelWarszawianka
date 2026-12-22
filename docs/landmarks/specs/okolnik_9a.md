# Okólnik 9A

## 1. Identity

ul. Okólnik 9A, the white house north of the Krasiński Library, footprint about x -181 to -150, z -168 to -147 (map outline 10183). The way sign on Szczygla names it.

1. A white block of five tall storeys with a strong cornice under the top one.
2. A green-grey metal roof, hipped to the street.
3. A shallow round stair bay on the library side.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 17.5 m | 30 x 10 m, eaves 22 m, ridge about 25 m | fixed: height and roof |
| Stair bay | none | 3.4 m wide, 0.75 m out, its own little roof | fixed: added |
| Library | the wall to the south | low halls | not ours: site bibl_krasinskich |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East | Okólnik | 90 | refs/okolnik_e/streetview/jpcnQar0H16CwLSyobk8cw_h315.jpg; refs/okolnik_e/streetview/jpcnQar0H16CwLSyobk8cw_h270.jpg | yes | two pairs of windows a floor, a long stone balcony on the first floor, iron rails on the third and fourth, small attic windows over the cornice |
| South | over the library | 0 | none (behind the library; read from the 3D view, h000) | no | single and paired windows, the round stair bay, a blank stretch by the street |
| North | back gardens | 180 | none (trees; read from the 3D view, h180) | no | irregular windows, dark bays |
| West | Kopernika 8/18 | 270 | none (a gap of a few metres; read from the 3D view, h135) | no | blank gable with two small windows |

Sills at 2.1, 5.9, 9.8, 13.7 and 18.0 m; cornices at 17.0 and 21.5 m.

## 4. Roof

Seamed metal, hip on Okólnik, gable at the back, six white stacks.

## 5. Colour and material

Walls #e8e5db, dressings #eceae4, roof #8a927d.

## 6. Ground

Stands at about 7.0 m. The house collides.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the flats' own windows light it |

For the light reel every pane is listed by `FacadeKit.reel_sites["okolnik_9a"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the long south wall is the bright one by day.

## 8. Detail level and budget

L2. Triangle budget 1500. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV (F, 2026-12-22).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism, kit_ledge_ring | 30 x 10 x 22 m | map corners | plaster | 1 |
| windows | kit_home_window | about 1.1 x 2.05 m | all sides | white frames | 1 |
| roof | _ok_pitched | rise 3.1 m | hip 5 m at the street | metal | 2 |
| stair bay | prism and _frustum | 3.4 m wide | south side | plaster | 3 |
