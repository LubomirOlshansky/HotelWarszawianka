# Marszałkowska 87

Marszałkowska 87 at (-778, 727) stands on the west side of the avenue between Żurawia and Wspólna and faces east. The avenue frontage and its position before Wspólna are visible in `refs/a_m87/street/map_1075565195369063.jpg` and confirmed by the unlabelled slab in frame e.

## Identity

- A long beige-grey residential slab with staggered single balconies, ending in a pale surround around deep loggias at Wspólna.
- Wide plain yard risers divide three balcony stacks. The grey felt deck has narrow transverse hatch housings.
- The shallow shop strip projects toward the pavement from the middle of the street frontage.

## Massing

3D check: refs/aleje_marsz/3dtiles/aleje_marsz_top.png 2026-12-26, with h045, h090, h270 and frames b, e and f.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| residential slab | missing, with a measured 84 m street edge | ten rows of flats over the shops and a level felt roof about 31 m above the street | fixed, constant footprint with the stepped west wall and the roof and wall closing on one ring |
| street shops | missing | low strip in front of the main face with a flat grey roof | fixed, project the middle of the ground-floor footprint about 3 m |
| courtyard neighbors | mapped parts 11145, 1528, 1536 and 1531, checked in the same block | smaller wings and buildings separated by courts and seams | not ours, close the northern seam to 11145 within the 1 m tolerance and keep the open yard clearances |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Marszałkowska | 90 | refs/a_m87/street/map_1075565195369063.jpg, refs/a_m87/street/map_1068750652310154.jpg | yes | light plaster, small divided casements and single balconies that alternate on successive floors above shop glass |
| south | Wspólna | 0 | none (the street sequences face along the avenue, with the end resolved in frames e and h315) | no | broad white blind strip framing the end stack of open loggias |
| west | interior courts | 270 | none (yard stacks and plain risers are read from the h045 and h090 orbits) | no | grouped punched windows with continuous stacks between the plain end piers |
| north | Żurawia | 180 | none (the available street views look down the avenue, with the end read from h045 and frame f) | no | mostly blank pale end with a compact punched group |

The east `kit_rhythm` has 24 positions in groups of narrow casements and wider balcony doors. Balcony positions alternate across each pair of rows and meet the separate Wspólna loggia stack at the end. The yard uses grouped punch windows and fixed balcony columns.

## Roof

Neutral mid-grey felt, a pale rim and low transverse rectangular hatches. The long casement and balcony rows stop below the parapet, leaving a continuous slab edge.

## Colour and material

| part | colour | material |
| --- | --- | --- |
| render | beige-grey #d9d7cf | M_STONE |
| joinery and end strip | warm white #eceae2 | M_STONE |
| balcony rails | muted green, grey, cream and blue-grey | M_STONE |
| roof felt | slate grey #5f656d | M_STONE |
| casements and recessed doors | slate glass | M_PANE |

## Ground

The model has its own collision at the ground and up the slab walls. Its combined ground footprint excludes trees, parked vehicles, street furniture and barriers. The siting and footprint are the same with an empty building list.

## Night and hours

Night check: refs/a_m87/street/map_1141683101915926.jpg 2026-11-28

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | retail strip and yard entry | soft white with brighter shop bays | dusk and evening, select shops late | kit_shop_band, kit_lobby |
| stairwells | openings in the yard risers | warm neutral | evening and late | kit_stair_strip |

By day and in rain: the end surround is brighter than the beige walls and the colored balcony rails remain visible in shade. Wet pavement picks up the ground-floor glass.

## Detail level and budget

L3, triangle budget 6000 in `check_mesh_quality.gd`. Walls, roof, kit panes and shops use the shared building surface.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | stepped ring | 84 m street edge, 31 m high | west of the avenue | M_STONE, M_PANE | checkerboard street balconies and punched casements |
| end | recessed loggia stack | two openings per row | Wspólna return | M_STONE, M_PANE | pale end surround |
| courtyard | articulated west wall | full length | behind the slab | M_STONE, M_PANE | fixed balcony stacks and stair panes |
| shops | one-storey strip | about 3 m deep and 4 m high | middle of the street side | M_STONE, M_PANE | lower roof and retail glass |
| roof | flat felt with vents | full ring | top of slab | M_STONE | low transverse hatch housings |
