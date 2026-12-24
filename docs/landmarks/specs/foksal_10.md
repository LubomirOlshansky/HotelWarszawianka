# Foksal 10

## 1. Identity

ul. Foksal 10, a cream neo-Renaissance town palace on the corner of Krywulta, footprint about x -125 to -92, z -52 to -25 (map outline 5398).

1. A cream palace of a raised ground floor, a tall first floor with hooded windows and a low attic floor.
2. A red metal roof, hipped to Krywulta, with long white chimneys, skylights and dormers to the yard.
3. Quoins at the corners, string courses and a deep cornice.
4. A central door on Foksal with steps.

## 2. Massing

3D check: refs/foksal_okolnik/3dtiles/foksal_okolnik_top.png 2026-12-22, with its eight orbit views; the outline and the levels below were drawn over four of them and sit on the edges.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace | one outline, 10.9 m | 27.4 x 18.1 m, eaves 15.3 m, ridge about 20 m | fixed: height and roof |
| Foksal 8 | the wall to the east | lower eaves, grey roof | not ours: site adwentysci |
| Foksal City | north across the yard | sandstone offices | not ours: its own site |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | Foksal | 0 | refs/foksal_m/streetview/1OpmBC2-JRuN-efd08vEBA_h045.jpg; refs/y_f10s/streetview/1OpmBC2-JRuN-efd08vEBA_h055.jpg | yes | seven bays, door in the fourth, hoods on the first floor, square attic windows |
| West | Krywulta | 270 | refs/y_f10w/streetview/1OpmBC2-JRuN-efd08vEBA_h015.jpg | yes | five bays of the same order, cellar windows, quoins |
| North | the yard | 180 | none (closed yard behind Foksal City; read from the 3D view, h180) | no | the same order without the door, four dormers above |

Levels over the pavement: plinth to 1.5 m, ground-floor sills 2.65, string course 7.05, first-floor sills 8.15, attic string 12.35, attic sills 13.0, eaves 15.3.

## 4. Roof

Red seamed metal, hip on Krywulta, a fire wall against Foksal 8. Five long white stacks, three skylights on the Foksal slope, four dormers on the yard slope.

## 5. Colour and material

Walls #e6dfcd, dressings #f3eee0, roof #8f564d, white frames.

## 6. Ground

Stands at about 8.3 m. The steps to the door rise 1.2 m from the front garden. The house collides.

## 7. Night and hours

Night check: no night photo (street-level panoramas here are all by day and no Commons night photo shows this house), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the fanlight over the door | warm amber | all night | _kquad in a home pane |

For the light reel every pane is listed by `FacadeKit.reel_sites["foksal_10"]` and the house builds dark (docs/design/facade-kit.md).

By day and in rain: the south front takes the sun all day, the hoods throw a line of shadow over each window.

## 8. Detail level and budget

L2. Triangle budget 2600. Most of it is the dressed windows.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | prism and kit_ledge_ring | 27.4 x 18.1 x 15.3 m | map corners | plaster | 1 |
| windows | _ok_dressed | 1.2 to 1.3 m wide | 7, 5 and 6 bays, three floors | plaster, white frames | 1 |
| quoins | flat quads | 0.5 and 0.8 m | corners | plaster | 3 |
| roof | _ok_pitched | rise 4.6 m | hip 8.6 m at the west | red metal | 2 |
| stacks and dormers | boxes and kit_dormer | 2 to 3.6 m long | ridge and yard slope | white plaster | 2 |
| door | kit_door and kit_stair_flight | 1.7 x 3.3 m, 8 risers | fourth bay | wood, stone | 4 |
