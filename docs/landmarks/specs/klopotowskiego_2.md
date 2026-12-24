# Kłopotowskiego 2 (the postwar slab by the footbridge)

Site key `klopotowskiego_2` (`_build_klopotowskiego_2` in `game/scripts/landmarks/kladka_houses.gd`), 2026-12-24.
Footprint at x 316, z -1618 (centrum.json building 902), the Praga bank, long sides facing west and east.

## 1. Identity

1. A tall postwar slab of about fourteen storeys with **flat orange-red gable walls**.
2. **Cream long sides**: wide white-framed windows alternating with dark loggia columns with pale fronts.
3. An **orange lift house** on the dark grey flat roof, over a red projecting bay on the east side.
4. A south end half white panels with balcony fronts, half red.

## 2. Massing

3D check: refs/kl_houses_a/3dtiles/kl_houses_a_top.png 2026-12-24

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Slab, the outline 24 x 37 m | h 40.6 m, flat | Fourteen storeys, flat dark roof, the outline's steps at the south end and the east bay | match: walls to 40.4 m on the outline |
| East bay 4.5 x 5.4 m | part of the outline | Red bay with the lift house standing on the roof over it | fixed: lift house 3 m over the roof, low brick porch at its foot |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| West | the river road | 90 | refs/kl_klop2/street/map_830136870187703.jpg | yes | the slab over the road at dusk, windows lit by flat |
| South | the parking and porch | 0 | refs/kl_klop2/street/map_1517364636406357.jpg | yes | the red gable strip with small windows beside white panels and balconies |
| East | the courtyard | 270 | refs/kl_klop2/street/map_4454224944858070.jpg | no | the brick-red porch with its stair and the red bay above |
| North | the courtyard trees | 180 | none (hidden by trees; 3D view h135) | no | red half and pale half with small windows |

## 4. Roof

Flat dark grey with a pale coping, seven small vents, a mast, the orange lift house.

## 5. Colour and material

Gable red #bd4c34, long sides cream #d5c4a2, pale panels #d9d5cb, frames #e9e6de, roof #5b5e66, coping #b9bcc0, porch #7d4536.

## 6. Ground

Collision on the footprint and the porch. Ground is the map's.

## Night and hours

Night check: refs/kl_klop2/street/map_830136870187703.jpg 2026-12-24
Family: residential grid
Profile: panel_estate

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | windows only | warm | the homes' hours | none: the slab has no crown, sign or flood light |

By day and in rain: the red gables take the low sun; the wet street is the city's own.

## 7. Detail level and budget

L2, 2402 triangles, budget 2600.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| walls | outline stretches | 40.4 m | the outline | M_STONE | red gables, cream sides |
| bays | kit casements and panes | fourteen storeys | long sides | M_STONE, M_PANE | windows and loggias |
| gables | kit casements | one column | gable ends | M_STONE, M_PANE | small windows |
| lift | prism | 6 x 5.6 x 3 m | over the east bay | M_STONE | orange lift house |
| porch | prism | 2.6 x 5.4 x 3.4 m | foot of the east bay | M_STONE | entrance |
