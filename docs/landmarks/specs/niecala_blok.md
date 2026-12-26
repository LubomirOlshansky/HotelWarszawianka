# Niecała 6

## 1. Identity

Long apartment slab west of Niecała at game x −1098, z −971, with a cross-wing at the west end. The rhythm of grey stair enclosures across the green roof identifies it from above. Site key `niecala_blok` in `game/scripts/landmarks/wierzbowa.gd`.

## 2. Massing

3D check: checked against the 3D view by the lane session 2026-12-26, niecala_w_h000.png to niecala_w_h225.png (six headings at 45° intervals), top view niecala_w_top.png.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Apartment slab [815] | 1261 m², 104 m long, 940 m² near 19 m | Main six-storey slab about 105 m long and 11 m deep | match: entire outline is residential |
| West cross-wing and stair enclosures | 309 m² in the 22 m LoD2 band, concentrated west | One extra floor on the west and seven raised full-depth roof enclosures along the slab | fixed: raised cross-wing and green-grey rhythm |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| North | access street | 180 | refs/niecala_blok/street/map_2965918120348828.jpg, refs/niecala_blok/street/map_795351637757582.jpg | yes | Pale blue-grey plaster, paired white casements, grey brick piers round the stair glazing, a dark red awning over each entrance; seven roof huts above. |
| South | garden | 0 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Vertical loggia bays between light strips, with red-brown and white rails and occasional projecting slabs. |
| East | Niecała | 90 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Blue-grey end with two vertical stacks of paired residential windows. |
| West | cross-wing end | 270 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | One extra storey at the cross-wing, with simple paired openings below its green roof. |
| West cross-wing returns | short faces towards the garden and main slab | 45 | none (no street-level photo reaches this side; read from the 3D view, 2026-12-26) | no | Plain paired openings on the end of the higher volume. |

## 4. Roof

Flat pale green roof interrupted by seven grey full-depth enclosures about seven metres wide, with white coping. The west cross-wing rises one storey.

## 5. Colour and material

North side and ends pale blue-grey plaster `#c5ccd4` with grey brick piers `#a3a8ad` (photos of 2020); the loggias inside warm grey plaster `#dcd3c4`, brown-red rails `#8a4f40`, green roof `#86b096`, grey huts `#c9c9c6`. Shared building material throughout.

## 6. Ground

Terrain-sampled plinth beneath the long straight faces. Collision follows the long block and the west cross-wing.

## 7. Night and hours

Night check: no night photo (the supplied reference pack has no matched night view of this site).

Family: residential grid
Profile: panel_estate

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | paired windows and garden loggias | warm cream | flats at dusk with a late upper-floor pattern | `kit_night("panel_estate")`, `kit_home_window`, `kit_loggia` |
| stairwells | north stair glazing under each enclosure | mixed warm and neutral panes | dusk with late scattered panes | `kit_stair_strip` |

By day and in rain: The garden rail colours and white vertical strips read in low sun. After rain the stair panes form a quieter line than the warm rooms.

## 8. Detail level and budget

L2, triangle budget 2500 triangles maximum. The mesh check measured 2440 triangles. Hero sides carry the reel detail. One shared mesh with zero added materials, lights or draw calls.

End-wall details and the exact loggia and balcony sequence are estimates.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| north | pairs of home windows around stair strips | six regular rows and a seventh at west end | access street | M_STONE / M_PANE | stair rhythm |
| south | rail and paired loggia stacks | 16 bays, six storeys | garden | M_STONE / M_PANE | alternating rails |
| roof | pale green cap and seven cross-roof enclosures | each enclosure about 7 m wide, full depth | slab and west wing | M_STONE | green-grey roof chain |
