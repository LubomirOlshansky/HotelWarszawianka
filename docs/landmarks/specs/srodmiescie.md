# Warszawa Śródmieście (`srodmiescie`), north side of Aleje Jerozolimskie at (-1152, 520) and (-1086, 495), portals facing south-southeast

## Identity

Two 1963 stair pavilions frame the square below the Palace of Culture. The street ends and roof lettering are visible in `refs/srodm2/map_1586313243200718.jpg` and `refs/srodm2/map_1485115582507843.jpg`. The five deep bays, square stone piers, heavy cornice and small-paned portals identify the station from the westbound lane at 15–40 m.

## Massing

3D check: refs/lussi/3dtiles/lussi_top.png 2026-12-03 (existing survey of the roof and square)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West pavilion, (-1152, 520) | 42 × 9 m, 353 m², 7 m tag, LoD2 roof level 8 m | Straight low stone block with five inset bays | fixed in the original model by fitting the mapped outline and lowering the main roof to 5.6 m. The refit adds a deep arcade below the eave. |
| East pavilion, (-1086, 495) | 42 × 9 m, 357 m², 7 m tag, LoD2 roof level 8 m | Same section and orientation as the west pavilion | fixed with the same arcade and a red shop panel inside its Aleje portal. |
| Roof strips | No separate mapped part | Long shallow strips with dark oblongs toward the ends | match the existing raised rooflights on the two decks. |
| Kiosk, (-1108, 525) | Separate 6 × 3 m retail outline, 4.3 m tag | Small street kiosk on the south edge of the square | not ours because the `lussi` site owns that footprint. |
| Plaza and stairs | Two mapped park patches and narrow step lines | Two octagonal beds, compass disc and broad flights at the plaza edges | differs because the game's terrain and paths establish a different ground profile. Keep the beds and compass. |

## Facade

The long faces have five openings between broad end cheeks. Four 1.10 m square freestanding piers stop 0.40 m short of glazing set 1.50 m behind the outer wall line. On each east face, pale frames pick out two 2.20 m glazed double doors. Two 1.88 × 1.40 m boards pair yellow departures with white arrivals in the middle bay. Original 1.58 × 1.62 m posters flank them in the outer bays. The Aleje portal has a projecting frame, a wide granite step and a five-column, four-row pane grid. The east pavilion carries the red LUZIK shop fascia with 0.50 m lettering.

Car walls follow the cheeks, their returns, the piers and the recessed pane line. The granite plinth and portal step have low colliders at their drawn heights.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Aleje ends | south-southeast toward Aleje Jerozolimskie | 0 | refs/srodm2/map_1485115582507843.jpg, refs/srodm2/map_1586313243200718.jpg | yes | Tall recessed glazing and stone cheeks, with the red shop panel on the east pavilion. |
| East long faces | east-northeast along the westbound approach | 45 | refs/srodm2/map_5677993362275074.jpg, refs/srodm2/map_2959989730995896.jpg | yes | Five tall openings, thick square piers and a deep cornice from the pavement. |
| West long faces | west-southwest toward the square and the west lawn | 315 | refs/srodm2/map_517060629421758.jpg, refs/srodm2/map_1586313243200718.jpg | yes | Long rhythm of iron glazing with stone ends and a broad low roof. |
| Palace ends | north-northwest toward the park | 180 | none (the supplied photos were taken on or along Aleje) | no | The glazed short ends follow the existing pavilion layout. |

## Roof

The projecting stone cornice has an underside and a darker shadow course. The attic sets back 0.22 m from the wall line. The flat grey deck and its low raised rooflight strip follow the existing roof survey. Cut-metal ŚRÓDMIEŚCIE letters stand on a low rail above each Aleje portal with 0.82 m capitals. A second rail above each east arcade carries 0.90 m capitals in front of the pale cornice, facing the westbound approach.

## Colour and material

Warm grey limestone uses three close slab tones in roughly 0.9 m courses with fine dark joints on the east faces and Aleje ends. The plinth and portal steps are dark granite. Light grey-green glass and off-white frames face the westbound approach. The other sides have smoke-grey glass and charcoal ironwork. The walls, glazing and letter faces use existing material modes in the merged building mesh.

## Ground

The two octagonal beds, compass and the two pavilion collision footprints follow the existing site. The terrain-paving and paving-trace helpers place their surfaces at 0.08–0.085 m above terrain, below the raised plaza paths at 0.14 m. Keep the existing plaza surface for this pass.

## Night and hours

Night check: no night photo (the supplied views are daytime and early dusk)

Family: neon and letters, screens and shop glass

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | each Aleje roof edge and east cornice | blue | dusk to dawn | shared `M_LAMP + 0.5` |
| lobby | five long bays and the end portals | warm gold | dusk to dawn | shared `M_PAVILION + 0.75` |

By day and in rain: The pale east frames and glass separate the doors from the shaded reveals. Dark east-facing letters read against the limestone. At night the blue letters and warm glazing mark both entrances.

## Detail level and budget

L2, 2,894 triangles for both pavilions and the existing plaza decoration. The budget rises from 2,600 to 3,000 for the east names, boards and second posters. Review the westbound approach in Behind by day and night on both city paths, then the top and close views.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinths | fitted rectangular slabs | about 42 × 9 × 0.35 m above base | mapped pavilion footprints | dark granite | low continuous foot |
| bays | stone cheeks, square piers and pane grids | five bays per long face, 1.50 m recess | between the blind wall ends | warm limestone, framed M_PAVILION glass | pale east arcade and warm night glazing |
| portals | stone frame, pane grid and granite step | about 4.1 × 4.2 m | Aleje ends | limestone, iron, M_PAVILION | stair portal and LUZIK fascia on the east pavilion |
| cornices | projecting slab and stepped attic | 0.36 m projection and 0.22 m setback from wall line | around each roof | limestone and graphite grey | heavy overhang and shadow course |
| rooflights | shallow strip with dark sections | about 31 × 1.6 × 0.4 m per roof | on the flat grey decks | PAL_ROOF_GREY, PAL_ROOF_DARK | roof silhouette |
| letters | individual cut-metal faces on rails | 0.82 m Aleje and 0.90 m east capitals | above the portals and east arcades | M_STONE, M_LAMP | station name |
| beds and compass | ground fans | about 12 m per bed, about 10 m compass | plaza between the pavilions | M_STONE | existing plaza decoration |
