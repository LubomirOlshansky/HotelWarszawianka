# Warszawa Śródmieście (`srodmiescie`)

## Identity

Two 1963 stair pavilions on Aleje Jerozolimskie, framing the square below the Palace of Culture. Their pale stone, five deep bays, tall street-end glazing and long low grey roofs carry the station above ground.

## Massing

3D check: refs/lussi/3dtiles/lussi_top.png 2026-12-03

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West pavilion, (-1152, 520) | 42 × 9 m, 353 m², 7 m tag, LoD2 roof level 8 m | Straight low stone block, five inset bays, shallow coping | fixed: fit the mapped outline to a clean rectangle, lower the roof edge to 5.6 m |
| East pavilion, (-1086, 495) | 42 × 9 m, 357 m², 7 m tag, LoD2 roof level 8 m | Same section and orientation as the west pavilion | fixed: same fitted treatment on its own outline |
| Roof strips | No separate mapped part | Long, shallow raised strips with dark oblongs toward the ends | fixed: add a low grey rooflight strip and end sections to each roof |
| Kiosk, (-1108, 525) | Separate 6 × 3 m retail outline, 4.3 m tag | Small street kiosk on the south edge of the square | not ours: the `lussi` site replaces it |
| Plaza and stairs | Two mapped park patches and several narrow step lines | Two octagonal beds, compass disc, broad stair flights at the plaza edges | differs: retain the mapped ground profile and dress the beds and compass |

## Facade

Five tall recessed openings between wide pale piers on each long face. The central run uses `kit_rhythm` `[1, 1, 1, 1, 1]` with broad blind end panels. Dark metal mullions divide the glazing. A much taller glazed opening with stone cheeks faces the Aleje, with a transom and two mullions. Use one centred opening on each short end (`[1]`). A low grey plinth and a shallow coping shade establish the base and top.

## Roof

The flat grey deck and its narrow raised strip follow `refs/lussi/3dtiles/lussi_top.png`. Keep the strip low, with darker short rooflight sections near the ends. The parapet reads as a thin edge around each pavilion.

## Colour and material

Pale stone wall (`PAL_PALE_CONCRETE`), grey coping and plinth (`PAL_GREY_GRANITE`), and iron frames (`PAL_IRON`). Use smoke glass in the long bays and muted cool glass at the street ends. The roof uses `PAL_ROOF_GREY` and `PAL_ROOF_DARK`, all in the shared mesh.

## Ground

Two 12 m octagonal red and yellow beds over the mapped grass patches and a small brass-on-grey compass disc north of them. The sampled terrain rises roughly 0.1–0.25 m toward the street where the real flight descends. Keep the game's ground and add no wide flights. The two pavilion footprints carry the site’s only car collision.

## Night and hours

Night check: no night photo (modern above-ground night view unavailable), family default

Family: neon and letters, screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | above the Aleje glazing at each pavilion | cool blue | all night | landmark neon ŚRÓDMIEŚCIE |
| lobby | lower panes of the Aleje end glazing | cool station light | all night | `kit_crown_band` |

By day and in rain: Low south-west sun catches the cheeks and coping. Wet paving picks up the blue lettering and the softer end glazing.

## Detail level and budget

L2, budget 780 triangles. `facade_budget.py` plans 703 triangles including the wall sections, flat plaza decoration and roof. Review the day, dusk, night and dead-of-night closeups and the turntable top.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shells | fitted rectangular prisms | about 42 × 9 × 5.6 m each | mapped pavilion footprints | M_STONE | long low blocks |
| bays | kit_wall, kit_lesenes and kit_panes | five tall openings per long face | between the blind end panels | PAL_PALE_CONCRETE, PAL_IRON | inset glazing |
| portals | kit_panes, kit_lesenes and kit_crown_band | about 3.5 × 4.2 m | short ends | PAL_IRON, M_PAVILION at Aleje | tall glazed stair entrances |
| rooflight | shallow strip with dark sections | about 31 × 1.6 × 0.4 m per roof | on the flat grey decks | PAL_ROOF_GREY, PAL_ROOF_DARK | roof silhouette |
| beds | octagonal ground fans | about 12 m across | between the pavilions | M_STONE, muted red and yellow | planted plaza |
| compass | round ground fan with inlaid points | about 10 m across | north of the beds | M_STONE, grey and gold | compass paving |
| letters | neon word | about 4.6 m wide | over both Aleje entrances | cool blue sign batch | station name |
