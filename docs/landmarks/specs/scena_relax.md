# Scena Relax (site `scena_relax`)

## Identity
The big yellow banner with the red word, the glazed foyer, the concrete band.

## Massing
The OSM outline, 14 m, foyer to 4 m.

3D check: refs/scena_relax/3dtiles/scena_relax_top.png 2027-01-01

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| hall, (-885, 96) | 7 corners, about 21 x 38 m, 14 m | One long box with a flat ribbed roof and a red edge, clearly lower than the slab blocks on two sides | match |
| foyer and side annexes | inside the same outline, no height of their own | A low strip with a flat roof along the passage and the street front, 3 to 5 m wide, under a hall set back from it | differs: built as one box on the mapped outline with the 4 m glazed foyer and the concrete band marking the step; setting the hall back is a later refit of the roofline |
| roof vents | none | Two small boxes near the south edge | differs: left out, hidden from the street |
| slab blocks to the north and east | mapped apart, 22 m and up | Tall housing slabs | not ours: dressed by the city's own houses |

## Facade
Glass at street level with slim columns, a concrete band, a plain hall above.
On the 38 m passage side, two warm KADR bays and a service door face the north
approach. The KINO (Cinema) poster case sits farther south on the café stretch.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | Złota | 0 | refs/scena_relax/street/map_840029346720098.jpg, refs/scena_relax/street/map_493393175232214.jpg | yes | The yellow banner with the red handwritten word over a white band and a dark glazed foyer. |
| west | Pasaż Wiecha | 270 | refs/scena_relax/street/map_926395341267103.jpg, refs/scena_relax/street/map_332132078255992.jpg | yes | Rough pale render, a bar front with red neon and menu boards, a service door, posters and wide windows. |
| north | the slab block's yard | 180 | none (a narrow gap nobody drives through) | no | A plain hall wall. |
| east | the car park lane | 90 | none (no street-level photo found) | no | A plain hall wall above a low annexe. |

## Roof
A flat grey roof over the hall, seen plainly from the air.

## Colour and material
Yellow #ecb92c, concrete #b9b6ad, hall #918e87, foyer #2e3c44; M_STONE.

## Ground
A concrete canopy over the foyer. The passage paving meets the west wall without a kerb.

## Night and hours

Night check: no night photo (the open photos found are all by day), family default

Family: neon and letters, screens and shop glass

Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | the word on the south banner | red | all night | `_kquad` glyphs with `M_LAMP` |
| letters | KADR over the passage windows | warm white | all night | `kit_letters` with `M_LAMP` |
| lobby | the two shop bays on the passage | warm amber | all night | `kit_display_window`, lit |
| screen | the KINO poster case | warm paper tone | all night | `_kquad` with `M_MEMBRANE` |

By day and in rain: The low sun catches the yellow banner first. Wet paving in the passage carries the amber of the two bays.

## Detail level and budget
L2, triangle budget 600. Shots cover the wide south front and the north approach to the passage.

## Parts table
| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | prisms | 14 m | outline | M_STONE | mass |
| banner | box | 23 x 8 m | south front | M_STONE | banner |
| canopy | box | 24 m | south front | M_STONE | glazed foyer |
