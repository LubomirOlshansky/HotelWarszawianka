# Smolna 10A

## 1. Identity

ul. Smolna 10A, a pre-war tenement in the yard between Smolna 10 and Młotek, footprint about x 17 to 41, z 15 to 41 (map outline 5401, address point at 30.5, 29.5). The map calls it an office, so the game drew it with ribbon glass.

1. A white plastered tenement with a pale metal gable roof and a row of stacks along the ridge.
2. A narrow, higher wing towards Smolna 10 with one column of windows and a round light on top.
3. An end wall to Młotek that is blank but for a column of small stair lights.
4. Two gabled bays under the eaves on the garden side.

## 2. Massing

3D check: refs/smolna_10a/3dtiles/smolna_10a_top.png 2026-12-22, with the views at 23, 157 and 247 degrees and four wider ones; the outline and the levels below were drawn over four of them.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| House | one outline, 14.2 m | 20.4 x 14 m, eaves 18.2 m, ridge 21.4 m | fixed: height and roof |
| Yard wing | the same outline | 6.7 x 5.6 m, eaves 19.7 m, lean-to up to 22.3 m | fixed: its own height |
| Yard bay | small steps in the outline | 6.4 m wide, 0.5 m out | fixed: simplified to one step |
| Garden terrace | (26, 17), 4.3 m | low flat roof | not ours: stays the map's |
| West annex | (16, 27), 14.2 m | dark low roofs | not ours: stays the map's |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | the yard and the drive to Młotek | 0 | refs/smolna_10a/streetview/ogA3VgqAWkmZX5TgCG0Hig_h325.jpg; refs/smolna_10a/streetview/wfKdmoQWx-kgKl9gyfTqLw_h304.jpg | yes | two columns of twin windows, a string course over the ground floor and a darker foot, a shallow bay with the front door under a small flat canopy and one tall window a floor over it, the wing with a round light |
| East | Młotek | 270 | none (closed yard; read from the 3D view, h247) | no | blank, a column of small stair lights, two attic windows |
| North | the garden | 180 | none (garden; read from the 3D view, h157) | no | windows in seven axes, a string course, two gabled bays |
| West | the workshops | 90 | none (over the roofs; read from the 3D view, h023) | no | a few small windows, a fire wall |

Sills on the yard at 1.4, 5.0, 8.5, 12.0 and 15.6 m. The lowest floor is behind trees in the 3D view; the door, the canopy, the string course and the pairs of windows on it are read from Street View on Smolna (2026-06 and 2022-06), through the gap beside Smolna 10. The upper floors are behind trees there. The cellar lights in the darker foot are left out: too small to see in the game.

## 4. Roof

Seamed pale metal, gables at both ends, five white stacks on the ridge; the wing has its own lean-to, hipped to the south.

## 5. Colour and material

Walls #dbd8d0 (greyish white in both street views), wing #cfccc5, door #2b2a2b, roof #a9b3b9, white frames.

## 6. Ground

Stands at about 7.1 m. House and wing collide.

## 7. Night and hours

Night check: no night photo (both street views are by day, and no night photo of the yard was found), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | only the flats' own windows light it |

For the light reel every pane is listed by `FacadeKit.reel_sites["smolna_10a"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the pale roof is the bright plane between two grey blocks; at night only a few warm windows show.

## 8. Detail level and budget

L2. Triangle budget 1500. The flats are homes: `kit_home_window` gives every room its own lamp, curtains, blind or TV (F, 2026-12-22).

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| house | prism, kit_ledge | 20.4 x 14 x 18.2 m | map corners | plaster | 1 |
| roof | _ok_pitched | rise 3.2 m | the whole house | metal | 1 |
| wing | prism, _lean_to, kit_round_window | 6.7 x 5.6 x 19.7 m | towards Smolna 10 | plaster, metal | 2 |
| entrance | kit_door, _kbox canopy, kit_ledge | door 1.3 x 2.4 m, canopy 2.2 x 0.85 m, course at 4.1 m | foot of the yard bay | dark leaf, plaster | 2 |
| stair lights | kit_home_window | 0.84 x 0.62 m | middle of the end wall | white frames | 3 |
| gabled bays | _kbox, kit_pediment | 3.5 m wide | garden side | plaster | 4 |
