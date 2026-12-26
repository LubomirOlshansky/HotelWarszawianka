# PKO office at Marszałkowska and Nowogrodzka

Site `pko_marszalkowska` at (-841, 610) is on the west side of Marszałkowska. Its long north face looks onto Nowogrodzka and its narrow ribbed end faces Marszałkowska. The tower corner and pale podium appear together in `refs/a_pko/street/map_1030829159791357.jpg`. The supplied street views establish the corner address.

## Identity

1. A slim slab tower with pale grey belts, dark blue ribbons and little vertical ribs. The belts wrap the narrow ends.
2. A two-storey podium with a pale overhang ahead of the shaft, above recessed shop glazing.
3. A lower wing and service court toward Wolf, with small punched openings across their grey yard walls.

## Massing

3D check: refs/aleje_marsz/3dtiles/aleje_marsz_top.png 2026-12-26, with h090, h180, h225 and aleje_d_frame.png

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main tower | 8052, 39 × 13 m, tagged 7–40.5 m | Narrow slab with eleven ribbons under a pale cap, LoD2 roof around 44–46 m by the lowest ground sample | fixed, eleven bands above the podium to a 43 m felt deck |
| Roof plant | 8050, 14 × 7 m, tagged 39.6–43 m | Low housing and small exposed equipment along the inset tower deck | fixed, put the plant on top of the flat deck |
| Podium and canopy | 8042, tagged 3–7 m | Pale projecting storey wraps the street corner over a glazed lower level | fixed, separate the lower facade from the upper overhang and cap the soffit |
| South return | 8043, tagged 3.3–28 m | Taller rectangle at the east edge of the service court, roughly 29 m in LoD2 | match, six rows above the lower podium level |
| Court deck | 8054, 19 × 13 m, tagged 5.5–6.5 m | Pale inset roof with two caps in the court | fixed, lay the inset above the lower court volume |
| Low link | 8055, 21 × 6 m, tagged 5.5–9.5 m | Short flat-roof volume in the gap near Wolf | match, grey service link with a dark roof |
| Podium details | 8051, 8053 and 8056 | Narrow lift or roof strip, ground-floor setback and the court's low floor | fixed, folded into the podium and service volumes |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Marszałkowska | 90 | refs/a_pko/street/map_2082401639041907.jpg, refs/a_wolf/street/map_424515557317084.jpg | yes | narrow end of the tower with thick little ribs, pale overhanging glazed podium and dark ground floor |
| north | Nowogrodzka | 180 | refs/a_pko/street/map_1030829159791357.jpg, refs/a_pko/street/map_2162917244602477.jpg | yes | long pale floor bands, continuous navy ribbons and narrow metal ribs across them, low glazed podium as in the h180 orbit |
| west | service yard and drive | 270 | none (the supplied street sequence looks into the main intersection, read from the h090 orbit) | no | ribbon and ribs wrap the end above a low cap; the return faces it across a grey service court |
| south | gap toward Wolf | 0 | none (the street sequence does not reach the service gap, read from aleje_b_frame.png and the h045 orbit) | no | ribbon glazing continues across the tower, with six rows of smaller openings on the short wing |

Eleven horizontal bands repeat around the tower. The north and south faces have 34 ribs per ribbon. Both narrow ends have 11. The lower podium has wider panes below a projecting pale fascia. The yard face of the return uses small punched panes in six rows and a separate stair strip.

## Roof

Mid-grey tower felt inside pale parapets. A central plant housing, low vents and dark felt patches follow the visible service strip. The return has a shallow dark flat roof. A pale rectangular deck with two dark vent caps picks out the lower court.

## Colour and material

| part | colour | material |
| --- | --- | --- |
| Bands and ribs | pale grey #c5c6c2 | M_STONE |
| Ribbon panes | subdued blue #384d60 | M_PANE |
| Canopy and yard | pale grey fascia, darker grey yard wall #777a7a | M_STONE |
| Main and return roofs | grey #696d6e | M_STONE |

## Ground

Collision follows the inset lower glazing and outside service walls. The projecting storey has collision above its soffit. The towers and service decks use the city roof grid.

## Night and hours

Night check: refs/a_pko/street/map_1657042772781571.jpg 2026-11-28

Family: office tower, screens and shop glass

Profile: office_late

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | street-level glazing under the canopy | warm white | evening | kit_shop_band with Use.RETAIL |
| stairwells | west face of the shorter office return | soft neutral white | evening and late | kit_stair_strip with Use.LOBBY |

By day and in rain: pale ribs catch the light on the narrow end. At dusk the low glazed band and pavement reflections sit under a nearly dark tower, as in the November street view.

## Detail level and budget

L3, triangle budget 5000 in `check_mesh_quality.gd`. The shaft and wings use the shared building surface. The finer ribs, canopy corner and roof plant spacing are approximated from the photographs.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | prism with wraparound ribbons and ribs | 39 × 13 m, 35 m above canopy | Nowogrodzka side | M_STONE, M_PANE | eleven navy ribbons between pale bands |
| podium | recessed ground shell and overhanging glazed band | 55 m long, 8.1 m high | around street corner and under tower | M_STONE, M_PANE | pale fascia and shop glass |
| return | prism and punched window grid | 13 × 18 m, 28.2 m high | east edge of service court | M_STONE, M_PANE | lower office wing |
| court | low deck and connecting prism | 24 × 29 m and 21 × 6 m | between tower, return and Wolf | M_STONE | pale inset service roof and dark link |
| roof_plant | low boxes, vents and parapet | 39 × 13 m roof | tower cap | M_STONE | felt deck and pale perimeter |
