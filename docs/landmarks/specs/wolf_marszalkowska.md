# Wolf Marszałkowska, Marszałkowska 89

Site `wolf_marszalkowska` at (-827, 650) is on the west side of Marszałkowska and faces east onto it. The map identifies No. 89. The projecting head and glazed corner identify the building in the 30 August street view, `refs/a_wolf/street/map_1727970225123973.jpg`.

## Identity

1. A broad charcoal glass base with close silver uprights. On the street the glazing folds past a narrow step and back into a silver-framed corner.
2. A south-facing planted terrace around a low rectangular glass field, with a grey walking strip around it.
3. A tall rectangular plant block behind the terrace. Fine light grey louvres and a lighter middle belt face the terrace. Plain dark cladding forms the street-side head and the back toward the bank.

## Massing

3D check: refs/aleje_marsz/3dtiles/aleje_marsz_top.png 2026-12-26, with h090, h180, h225 and aleje_e_frame.png

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| South and street podium | 8040, tagged 30 m, 56 × 39 m overall | LoD2 roof about 33 m above its lowest sampled ground. The south end is a broad six-storey front under the terrace | fixed, close the podium across the mapped cutout |
| North podium | 8048, tagged 30 m below the plant block | A continuous lower mass, blind grey toward the bank with short strips of glazing low down | fixed, join the podium shell and keep a distinct north face |
| Plant block | 8041, 45 × 17 m, tagged 30–47 m | High flat roof, about 51 m in the LoD2 sample. A narrow walk goes around the outside | fixed, 49.3 m roof deck plus parapet and exposed equipment |
| Glass field | 8049, 25 × 12 m, tagged 30–31 m | Low rectangular field in the planted terrace on the south side of the plant block | match, use a raised frame of dark segmented roof glazing |
| Street return | 8047, lower projecting part tagged 3.5–9 m | Narrow low projection turns round from Marszałkowska | fixed, glazed turn below the silver canopy fascia |
| Street seam | 8046, narrow 27 m strip at the glass face | Dark crease between glass planes | fixed, glazed frontage and a recessed joint on the podium |
| Court house | 12787 and its low part 8044 west of Wolf | Independent pale masonry house with a pitched roof around a court | not ours, stays with its existing city owner |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| east | Marszałkowska | 90 | refs/a_wolf/street/map_1727970225123973.jpg, refs/a_wolf/street/map_1437458508294729.jpg | yes | charcoal curtain glass in two runs as in the h225 orbit, close silver fins on the corner, recessed seam, dark upper head |
| south | Żurawia | 0 | none (the base is partly blocked by the next block in the street set, read from aleje_e_frame.png and the h000 orbit) | no | five rows of tall glazing on the high base above a recessed ground row, brightest fins on this face |
| west | yard by the separate court house | 270 | none (the available street sequence stays on Marszałkowska, read from the h045 and h090 orbits) | no | close narrow punched openings over a dark base and larger stacked glazing at the south end |
| north | gap toward the bank | 180 | refs/a_wolf/street/map_1727970225123973.jpg | no | silver-framed corner beside plain grey cladding below the dark plant wall, low runs of small glass as in the h180 orbit and aleje_f_frame.png |

The fin pitch groups the south into runs of 14 and 15 glass bays across the slight plan step. The street run is broken by a dark glazed joint, with a taller entrance at street level. The west has ten narrow bay axes and a separate stair strip. Fine ribs are grouped at game scale where the photographs do not resolve individual members.

## Roof

Medium grey felt and metal edging. A dark rectangular glass field is split into framed cells and set between planted rectangles and light paths. The taller roof has pale housings and a long row of grilles along its terrace edge. The glass mounting, planter positions and equipment spacing are approximations.

## Colour and material

| part | colour | material |
| --- | --- | --- |
| podium shell and spandrels | charcoal grey #5f6b78 | M_STONE |
| silver fins | pale grey #c6cacc | M_STONE |
| vision glass | dark neutral grey #30363b | M_PANE |
| upper cladding and louvres | slate cladding #66717e and neutral grey #898c8c | M_STONE |
| felt, walk and planting | grey #696d6e, pale grey paving and subdued greens | M_STONE |

## Ground

The podium and its street turn have collision. The plant enclosure and roof edges have collision at their own heights. The model uses the mapped position in the full map and in the prebuilt city.

## Night and hours

Night check: refs/a_wolf/street/map_1669287801589782.jpg 2026-11-28

Family: office tower, screens and shop glass

Profile: office_late

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | east entrance and street base | neutral warm white | evening | kit_lobby and kit_shop_band with Use.RETAIL |
| stairwells | west end strip | soft neutral white | evening and late | kit_stair_strip with Use.LOBBY |

By day and in rain: silver fins catch the light across the darker glass. Wet street paving picks up the ground-floor glazing. The 28 November view shows a largely dark office block above street level.

## Detail level and budget

L3, triangle budget 5000 in `check_mesh_quality.gd`. The dark and pale faces, deck and equipment share the city building surface.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | stepped prism with pane rows | 55 × 38 m, 31.4 m high | whole plot | M_STONE, M_PANE | charcoal glass and silver fins |
| canopy | low folded slab with glass below | 30 m main run | lower east and southeast corner | M_STONE, M_PANE | projecting band over entries |
| yard_wall | narrow pane rows and stair strip | 37 m west face | back toward the court house | M_STONE, M_PANE | narrow punched rhythm |
| terrace | planted beds and flat roof glazing | 25 × 11 m glass field | south of upper block | M_STONE | planted grey deck with framed cells |
| plant | louvred rectangular prism | 45 × 17 m, about 18 m over deck | north of the terrace, set in from the west wall | M_STONE | high dark head and silver service bands |
| plant_roof | parapet, housings and fans | 45 × 17 m | upper roof | M_STONE | pale rooftop machinery |
