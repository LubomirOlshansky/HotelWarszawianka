# Academy of Fine Arts, Wybrzeże Kościuszkowskie 37 and 39: spec

Site key `asp37` in `game/scripts/landmarks/powisle.gd` (`_find_asp37`, `_build_asp37`,
`_asp_head`). First written 2026-11-13 from sixteen Commons photos; rebuilt 2026-12-22 from the 3D
view for the still reel (F's frame 9818): the first model was two flat-topped prisms of the mapped
outlines, the street wing in dark glass, which the real one is not. Not the Krasiński-Czapski palace on
Krakowskie Przedmieście (that is `czapski`).

## 1. Identity

1. **JEMS's street bar (2013)**: pale concrete, one long dark window band under the roof, slit windows.
2. **A ribbed zinc box** set back on the bar's roof, the studios stepping back behind it.
3. **The 1911-14 school**: white Ionic columns and an arched window to the river, and a long range behind it under a steep zinc roof with five big roof lights on its north slope.

## 2. Massing

3D check: refs/bank/3dtiles/bank_top.png 2026-12-22

Heights are over the lowest ground under the building; the roofs are GUGiK's 2018 laser model
(`tools/massing_parts.py 330,-660,560,-440 --heights`) where it covers the building.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Street bar | one outline, h 10.9 | 10 m deep, level with No. 41's roof | fixed: 17.8 m, carried on to No. 41's wall |
| Zinc box | none | about 5.5 m over the bar, set back | fixed: to 23.2 m |
| Studios | the same outline | stepped back from the street, stone garden side | fixed: 19.2 m |
| School range | h 14.2 | 51 x 15 m, ridge 27 to 28 m (GUGiK) | fixed: zinc from 15.6, eave 19.4, ridge 26.8 m |
| School head | h 14.2 | 23 m (GUGiK), hipped | fixed: eave 17.6, roof to 22.6 m |
| Round stair on the school's south side | in the outline | a round bay | differs: left out, hidden in the court from every street |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Street bar | north-east | 225 | refs/wk39/street/map_1135892206924064.jpg | yes | band, slits, lower ribbon, entrance |
| School front | north-east | 225 | refs/asp37/Akademia_Sztuk_Pi_knych_ul._Wybrze_e_Ko_ciuszkowskie_2021.jpg | yes | columns, arched window, attic row |
| Garden side | north-west | 135 | refs/wk39/street/map_1135892206924064.jpg | no | not seen from the street: stone, slits and roof kerbs after the 3D view |
| Court | south | 0 | refs/asp37/Wybrze_e_Ko_ciuszkowskie_39.jpg | no | glass wall opposite the school's studio bays |

Bar: band 29 x 3.7 m at 12.4 m, five slits 0.65 x 3.8 m beside it, a row of 2.6 m slits under it.
School: cream ground floor, white piers and columns to 14 m, five attic windows, zinc eave.

## 4. Roof

Bar and studios flat; the box with a white kerb and ribs every 1.5 m; the range a steep gable with
five roof lights on the north slope; the head a low hip.

## 5. Colour and material

Concrete #c9c5bb, zinc #6d7680, roof #59636f, deck #b7a899, band #3d3a38, cream #ecd3b0, white
#efece5. No new material.

## 6. Ground

Every volume collides as built.

## 7. Night and hours

Night check: no night photo (none found with an open licence), family default

Family: residential grid

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | the panes only, lit by chance | mixed | office hours, a few late | kit_night |

By day and in rain: the zinc goes blue under the sky; the roof lights catch it.

## 8. Detail level and budget

L2, triangle budget 2600

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bar | prism | 42 x 10 x 17.8 m | along the street | M_STONE | 1 |
| band and slits | ribbon and panes | 3.7 m, 3.8 m, 2.6 m | street front | M_PANE | 1 |
| box | prism with ribs | 27 x 14 m, 17.6 to 23.2 m | on the studios | M_STONE | 2 |
| studios | prism | 19.2 m | behind the bar | M_STONE | 2 |
| court glass | curtain wall | 18 m | south side | M_PANE | 2 |
| range | prism, zinc storey, gable | 51 x 15 x 26.8 m | along the court | M_STONE | 3 |
| roof lights | 5 framed panes | 3.4 x 4.2 m | north slope | M_STONE | 3 |
| head | prism, columns, hip | 21 x 15 x 22.6 m | river front | M_STONE, M_PANE | 3 |
