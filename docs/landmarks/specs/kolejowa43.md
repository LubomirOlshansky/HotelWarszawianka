# Kolejowa 43 (19. Dzielnica, southern wing, site `kolejowa43`)

## 1. Identity

Kolejowa 43 is the prominent southern street wing of the 19. Dzielnica residential estate on ul.
Kolejowa in Wola (2020s, 8 storeys, 27.4 m at its west parapet). It is the pilot house for a
per-house rebuild of the estate, replacing the generic estate generator's cream-and-rust box with
its real architecture: a thin cream-stone lattice whose every bay is a deep loggia (warm stone
reveals, floor-to-ceiling glazing in pale grey frames, clear glass balustrades with a thin pale
rail), with merged 2-bay wide loggias staggered floor to floor, a split-height skyline with a tall west stone attic parapet and a 2-bay central
7th-floor roof terrace notch, a completely blank tiled east end wall, and a cantilevered ground-floor
shop arcade with flush west-central piers. Site key `kolejowa43`, built in
`game/scripts/landmarks/wola.gd`.

## 2. Massing

3D check: refs/kolejowa43/3dtiles/kolejowa43_top.png 2026-12-20

Local frame anchored at the SW corner `(-2980.0, 924.4)`, u running ENE along ul. Kolejowa toward
the SE corner `(-2937.1, 909.1)` (`axis = (0.9419, -0.3359)`, length `45.55 m`), v pointing SSE
outward into ul. Kolejowa (`out = (0.3359, 0.9419)`, building spans `v = -16.28` to `+0.12`).
The ground-floor footprint is offset 12 cm proud of the estate's shared podium (`11995`, built by
`d19` to `h = 4.3 m`) on outward edges so both solo renders and the live city render cleanly with
no coplanar z-fighting. Heights are counted from Street View `h301` and `h003` (ground floor
`4.2 m` + 7 residential storeys × `3.0 m` = `25.2 m`; east parapet `+0.6 m` = `25.8 m`; west
attic parapet `+2.2 m` = `27.4 m`; central 2-bay terrace floor at `22.2 m`).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -2963, 908 (idx 11992) | h 27.4 m (OSM tag only), mh 3.3 m, 24 corners, 50 x 16 m, 769 m2 | trapezoidal 8-storey wing (45.55 m south front, 16.07 m blank east wall, 16.73 m angled SW face, 49.88 m north wall); east half is 25.8 m (low parapet) with a 2-bay 7th-floor terrace notch in the middle (`u = 19.96..26.35`, floor 22.2 m), west half rises to 27.4 m | fixed: split into ground commercial arcade (`0..4.2 m`), east 6-bay mass (`4.2..25.8 m`), middle 2-bay notch (`4.2..22.2 m` at south, `25.8 m` behind `v = -3.4`), and west 6-bay mass (`4.2..27.4 m`) |
| part at -2972, 912 (idx 12863) | h 27.4 m (OSM tag only), mh 26.4 m, 13 corners, 22 x 23 m, 358 m2 | the west 6-bay section (`u = 0..19.96`), whose tall solid cream-stone parapet rises ~2.2 m above the 7th residential floor (27.4 m vs east 25.8 m) enclosing a recessed roof deck and HVAC plant | fixed: built as the west wing's tall attic parapet (`25.2..27.4 m`) over a recessed roof deck at `25.5 m` with lift/HVAC boxes |
| part at -2986, 904 (idx 11986) | h 17.5 m (OSM tag only), mh 3.3 m, 6 corners, 19 x 13 m, 176 m2 | 5-storey connector block continuing NW along the same `-125°` SW line from `(-2989.6, 910.7)` | not ours: inside `D19_ESTATE`, left untouched in the generic `d19` estate site per the pilot brief |
| part at -3009, 872 (idx 11987) | h 24.1 m (OSM tag only), mh 3.3 m, 30 corners, 71 x 16 m, 1108 m2 | neighbouring west wing of the courtyard block beyond `11986` | not ours: inside `D19_ESTATE`, left untouched in the generic `d19` estate site |
| part at -2959, 869 (idx 11994) | h 24.1 m (OSM tag only), mh 3.3 m, 21 corners, 39 x 17 m, 640 m2 | separate courtyard wing north of Kolejowa 43 | not ours: inside `D19_ESTATE`, left untouched in the generic `d19` estate site |
| part at -2952, 870 (idx 11993) | h 20.8 m (OSM tag only), mh 3.3 m, 4 corners, 6 x 1 m, 7 m2 | small terrace projection on `11994` | not ours: inside `D19_ESTATE`, left untouched in the generic `d19` estate site |
| part at -2986, 869 (idx 11995) | h 4.3 m (OSM tag only), 152 corners, 102 x 65 m, 3314 m2 | shared ground-floor commercial podium running under the entire courtyard block | not ours: shared podium built by `d19`; `kolejowa43` builds its own ground floor 12 cm proud of `11995` so solo and full-city renders both sit solid without z-fighting |
| part at -2976, 878 (idx 8801) | h 4.3 m (OSM tag only), 38 corners, 67 x 32 m, 1504 m2 | inner courtyard garden deck north of `11992` | not ours: courtyard podium built by `d19` |
| part at -2925, 929 (idx 8176) | h 4.3 m (LoD2), 11 corners, 30 x 11 m, 231 m2 | low commercial/workshop shed across ul. Kolejowa to the SE | not ours: across ul. Kolejowa, dressed by the city builder |
| part at -2950, 934 (idx 8181) | h 4.3 m (LoD2), 6 corners, 7 x 6 m, 46 m2 | small outbuilding across ul. Kolejowa to the south | not ours: across ul. Kolejowa, dressed by the city builder |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south | ul. Kolejowa (driving street) | 0 | refs/kolejowa43/streetview/UM8SUyhcWyXsxlCE0cUgzQ_h301.jpg, refs/kolejowa43/streetview/5o4lZ4wEpQunFAyl4-Up2w_h003.jpg | yes | 14-module cream stone lattice over 7 residential storeys, every module a deep loggia (warm stone reveal, floor-to-ceiling glazing in pale grey frames, clear glass balustrade with a pale top rail), merged 2-bay wide loggias staggered floor to floor, 2-bay central 7th-floor roof terrace, tall blank west attic parapet, cantilevered east 6-bay shop arcade (`KOTERYNARZ`), flush west-central shop piers with 2 recessed entrance niches and SW corner cantilever (`STRZYŻ`) |
| east | landscaped passage toward neighbouring block | 90 | refs/kolejowa43/streetview/UM8SUyhcWyXsxlCE0cUgzQ_h301.jpg | yes | completely blank, windowless wall clad in large smooth cream-beige limestone panels with fine horizontal and vertical joints, rising to 25.8 m with the SE ground arcade notch at the south corner |
| southwest | green lawn and pedestrian path west of Kolejowa | 315 | refs/kolejowa43/streetview/5o4lZ4wEpQunFAyl4-Up2w_h003.jpg | yes | 5 bays across 16.73 m wrapping the identical cream stone lattice of deep loggias with clear glass balustrades around the acute SW corner up to the 27.4 m west parapet, over a cantilevered ground-floor shop arcade (`KAWA`) |
| north | inner estate courtyard | 180 | none (courtyard, no public photo) | no | plain pale cream residential courtyard wall observed only in 3D Tiles (`kolejowa43_top.png`, `d19_estate_h180.png`), dressed with bare `kit_panes` in the 7-storey rhythm east of `11986` and upper 2 storeys above `11986` |

- **Base (ground floor, `y = 0.0..4.2 m`)**:
  - **South East 6 bays (`u = 26.35..45.55`)**: 3.0 m deep cantilevered shop arcade under the upper
    floors (soffit at `y = 3.9 m`), recessed shop wall at `v = -2.85` behind 7 cream stone gallery
    piers (`kit_pier_slots`), 6 tall dark-framed glazed shop bays (`kit_display_window`, half of
    them brightly lit after dusk), and a small green parody fascia sign `KOTERYNARZ` (`kit_letters`)
    matching the real veterinary clinic position.
  - **South West-central 7 bays (`u = 3.2..26.35`)**: flush cream stone piers at `v = +0.12`
    framing 5 recessed shopfront display bays (`kit_display_window`) with pale grey lintel roller
    boxes and parody fascia sign `STRZYŻ`, plus two deeper recessed residential entrance lobbies at
    `u = 13.6..16.0` and `u = 20.0..22.3` (`kit_lobby`, warm amber night glow).
  - **SW corner and SW angled face (`u = 0..3.2` and `16.73 m` SW wall)**: cantilevered shop arcade
    recessed `2.85 m`, backed by 5 dark-framed shop display bays (`kit_display_window`) between
    cream stone piers (`kit_pier_slots`), with parody café sign `KAWA`.
- **Middle (7 residential storeys, `y = 4.2..25.2 m`, storey height `3.0 m`)**:
  - **South front (`45.55 m`, 14 structural bays)**: base rhythm `kit_rhythm(0.35, 45.20, [1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1])` (`3.20 m` centre-to-centre, `0.48 m` stone piers between openings, `0.47 m` slab bands). Every module is an opening: `kit_lattice_loggia` (round 2, 2026-12-20), `hw = 1.36 m`, `h = 2.55 m`, 0.3 m reveal cheeks, a soffit band of 0.18 h, 2 leaves; adjacent modules merge into 2-bay wide loggias (`hw = 2.96 m`, 4 leaves). No module is solid stone on either photo; the stone is the lattice, the corners and the attic. Merges as counted on Street View `h301` (east modules 10 to 13 checked on an enlarged crop) and `h003`:
    - Floor 1 (`y = 4.35`): single `0..3, 6..11`, double `[4+5, 12+13]`
    - Floor 2 (`y = 7.35`): single `0..7, 10..13`, double `[8+9]`
    - Floor 3 (`y = 10.35`): single `0..2, 5..9, 12..13`, double `[3+4, 10+11]`
    - Floor 4 (`y = 13.35`): single `0..11`, double `[12+13]`
    - Floor 5 (`y = 16.35`): single `0..3, 6..13`, double `[4+5]`
    - Floor 6 (`y = 19.35`): single `0..5, 8..11`, double `[6+7, 12+13]`
    - Floor 7 (`y = 22.35`): single `0..2, 5, 8..13`, double `[3+4]`, open roof terrace across `[6+7]`
  - **SW angled face (`16.73 m`, 5 structural bays)**: `kit_rhythm(0.35, 16.38, [1, 1, 1, 1, 1])` across 7 residential storeys, the same `kit_lattice_loggia` lattice, with 2-bay wide loggias on Floors 2 (`[1+2]`), 4 (`[2+3]`), and 6 (`[1+2]`), inferred from the 3D orbit views (`kolejowa43_h045.png`, `kolejowa43_h135.png`): the tree in `h003` hides this face above Floor 4.
  - **East blank wall (`16.07 m`)**: windowless cream stone, the same colour as the front (`K43_STONE`), with the fine panel grid counted on `h301` (`kit_joints`, `du = 1.35 m`, `dy = 0.755 m`: four courses a storey, stack bond). Under the fixed Day look (sun from the SSW) this ENE face is in shade and renders blue-grey; under the game clock's morning sun it renders cream as in the photo.
  - **North courtyard face (`49.88 m`)**: plain by design (no public photo; the 3D tiles show an ordinary window rhythm and resolve no loggias): the same cream stone with plain `kit_panes` in the 7-storey rhythm east of `11986` (`10` bays × `7` floors) and above `11986`'s `17.5 m` roof (`5` bays × `2` floors).
- **Top (`y = 22.2..27.4 m`)**:
  - Central 2-bay terrace notch (`u = 19.96..26.35`): open terrace floor at `22.2 m` with flush frosted glass balustrade (`kit_balcony_run` `Rail.GLASS` at `y = 22.25`, shallow depth `0.25 m`) and recessed 7th-floor wall (`v = -3.4`) behind it with two panes.
  - East 6 bays (`u = 26.35..45.55`): crisp low cream-stone parapet (`25.2..25.8 m`) with `kit_shade` under the coping edge.
  - West 6 bays (`u = 0.0..19.96` and SW face): continuous tall blank cream-stone attic parapet (`25.2..27.4 m`), forming the distinctive stepped skyline seen in `h301` and `h003`.

## 4. Roof

Read from `refs/kolejowa43/3dtiles/kolejowa43_top.png` and orbit views `kolejowa43_h000.png`,
`kolejowa43_h045.png`, `kolejowa43_h315.png`:
- **West roof (`u = 0..19.96`, `v = -16.16..0.0`)**: recessed warm-grey gravel/membrane deck at
  `25.5 m` enclosed by the `27.4 m` tall cream-stone parapet with pale coping. Houses a central
  rectangular light-grey lift/stair bulkhead and HVAC screen (`u = 4.5..14.0`, `v = -12.5..-6.0`,
  top `27.6 m`) and a smaller mechanical box (`u = 15.8..18.2`, `v = -11.5..-6.5`, top `27.2 m`).
- **East roof (`u = 19.96..45.55`, `v = -16.16..0.0`, notched at south middle `u = 19.96..26.35, v = -3.4..0.0`)**:
  flat warm-grey gravel/membrane deck at `25.2 m` inside a `0.6 m` cream-stone parapet (`25.8 m`).
  Houses an L-shaped grey lift bulkhead + mechanical duct cluster (`u = 24.5..34.5`, `v = -12.2..-5.5`,
  top `27.4 m`) and two compact square ventilation units near the east end (`u = 39.0..42.4, v = -10.5..-7.0`,
  top `26.5 m`, and `u = 36.8..39.0, v = -13.2..-11.2`, top `26.3 m`).

## 5. Colour and material

Sampled from daylight Street View `UM8SUyhcWyXsxlCE0cUgzQ_h301.jpg` and
`5o4lZ4wEpQunFAyl4-Up2w_h003.jpg` and calmed to the art bible's palette. Three clearly separated
colours (wall, accent, frame):

- **Wall (outer limestone panels)**: warm pale cream-beige `#dcd4c5` (`K43_STONE`, `M_STONE`);
  coping `#e5dfd2`.
- **Accent (loggia reveals & clear glass rails)**: a slightly darker warm stone for the loggia
  cheeks `#c6baa5` (`K43_REVEAL`, `M_STONE`; soffit band 16% darker), not honey-tan; clear glass
  balustrades read pale grey-green over the room `#b7c2be` (`K43_RAIL`, `M_STONE`) with
  `PAL_ALUMINIUM` top rails.
- **Frames & glazing**: pale grey loggia frames and mullions `#d3d6d4` (`K43_FRAME`, `M_STONE`; no
  orange or tan anywhere at the frame scale), loggia glass `#8a9998` (`K43_LOGGIA_GLASS`, `M_PANE`:
  the pane shader keeps it darker by day), dark ground-floor shopfront frames (`PAL_DARK_STEEL`),
  shop and courtyard glazing `#44524f` (`K43_GLASS`, `M_PANE`).
- **Roof & plant**: warm grey membrane `#8e8a84` (`K43_ROOF`, `M_STONE`), grey plant boxes
  `#a4a39e` (`K43_PLANT`, `M_STONE`).
- **Signs**: muted emerald green `#3c8a5e` (`KOTERYNARZ`), warm cream `#e8dfc8` (`STRZYŻ`, `KAWA`)
  in `M_LAMP` (subtle warm shop fascia signage).
- Everything merges into the city's single shared building surface (`M_STONE`, `M_PANE`,
  `M_PAVILION`, `M_LAMP`): zero new materials, lights, or draw calls.

## 6. Ground

The house stands on the paved ul. Kolejowa forecourt with kerbside parallel parking on the south
and a grass lawn with mature street trees along the SW angled face (street, kerb and trees belong
to the city map bake). Cars collide with the house's ground-floor footprint (`_collide` on the
ground ring plus corner pier zone) matching how the mapped parts stopped cars. No private ground
slab or street furniture is added outside the building footprint.

## 7. Night and hours

Night check: no night photo (Street View and 3D Tiles are daylight only; F's estate photos are not on this Mac), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

As a modern Wola apartment block over ground-floor street retail, the residential floors above
follow `flats_warm` grouped per apartment (`kit_flat(6.5)` so adjacent bays of the same flat light
up together in warm amber tones and thin out in the dead of night), while the ground-floor shop
arcade and two recessed residential entrance lobbies anchor the street edge with warm golden
display glazing and subtle fascia lettering.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | two recessed residential entrance niches on the south front (`u = 13.6..16.0` and `u = 20.0..22.3`) and selected ground-floor shop bays along the south and SW arcades | warm amber `#d9b578` | dusk to 01:00 (shops), all night (residential lobbies) | kit_lobby, kit_display_window(..., display := true) |
| letters | small parody shop fascia signs (`KOTERYNARZ` in east arcade, `STRZYŻ` on west-central front, `KAWA` on SW arcade) | muted green `#5ad48e` and warm white `#f2e4c4` | all night | kit_letters(..., M_LAMP) |

By day and in rain: The low afternoon sun warms the SW angled face and south limestone piers to
pale gold while the warm stone loggia soffits fall into shade under each slab; at night in
rain the wet asphalt of ul. Kolejowa reflects the warm golden strip of ground-floor shop windows
and staggered residential loggia lights above.

## 8. Detail level and budget

L2, triangle budget 2950 (within the 3000 L2 cap, no exception). Planned with
`tools/facade_budget.py` before the build, using `kit_lattice_loggia` (`12 + 2 * (panes - 1)`
triangles per loggia: 14 tris for 1-bay, 18 tris for 2-bay wide), `kit_pier_slots` + `kit_display_window`
for the ground-floor shop arcades, `kit_joints` on the blank east stone wall, and `kit_panes` on the
unphotographed north courtyard face.

```sh
python3 -I tools/facade_budget.py deep_loggia:103:1 deep_loggia:14:3 balcony_run:1 display_window:17 letters:1:65 joints:1:53 panes:80 shade:10 --base=560 --budget=2950
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ground_body | recessed ground prism + soffits (`_prism`, `_quad`) | 45.55 x 16.4 m footprint notched for E and SW arcades, h 4.2 m | `u = -4.5..45.67, v = -16.28..+0.12`, `y = -0.3..4.2` | M_STONE `K43_STONE` | cantilevered E/SW arcades and flush W ground base |
| east_wing | main prism (`_prism`) + low parapet (`kit_roof_parapet`) | 25.6 x 16.4 m, h 21.6 m (top 25.8 m), notched 2-bay terrace at `u = 19.96..26.35` | `u = 19.96..45.67, v = -16.28..+0.12`, `y = 4.2..25.8` | M_STONE `K43_STONE`, `K43_ROOF` | east 6-bay mass and central 7th-floor terrace notch |
| west_wing | trapezoidal prism (`_prism`) + tall attic parapet (`kit_roof_parapet`) | 20.0 x 16.4 m (SW angled), h 23.2 m (top 27.4 m) | `u = -4.5..19.96, v = -16.28..+0.12`, `y = 4.2..27.4` | M_STONE `K43_STONE`, `K43_ROOF` | tall west attic parapet (`12863`) and acute SW corner |
| roof_plant | four mechanical/lift boxes (`_lbox`) | west 9.5x6.5x2.1, 2.4x5.0x1.7; east 10.0x6.7x2.2, 3.4x3.5x1.3, 2.2x2.0x1.1 | recessed on west (`25.5 m`) and east (`25.2 m`) decks | M_STONE `K43_PLANT` | rooftop lift bulkheads and HVAC boxes from top view |
| south_loggias | `kit_lattice_loggia` (74 single + 11 double) + terrace glass rail | 1-bay 2.72x2.55 m, 2-bay 5.92x2.55 m, 7 storeys | south front `u = 0.45..45.22, v = +0.12`, `y = 4.40..25.1` | M_STONE `K43_REVEAL`, `K43_RAIL`, `K43_FRAME`; M_PANE `K43_LOGGIA_GLASS` | signature lattice of deep loggias, wide bays staggered, clear glass balustrades |
| sw_loggias | `kit_lattice_loggia` (29 single + 3 double) | 1-bay 2.72x2.55 m, 2-bay 5.92x2.55 m, 7 storeys | SW angled face `16.99 m`, `y = 4.40..25.1` | M_STONE `K43_REVEAL`, `K43_RAIL`, `K43_FRAME`; M_PANE `K43_LOGGIA_GLASS` | the lattice wrapped round the SW corner |
| east_joints | `kit_joints` | 1.35 x 0.755 m stone panel grid (4 courses a storey) | east blank wall `16.07 m`, `y = 4.2..25.5` | M_STONE `K43_STONE` | smooth limestone panel joints on blank east wall |
| north_panes | `kit_panes` (80 panes) | 1.9 x 2.1 m, 10 bays x 7 floors + 5 bays x 2 floors | north courtyard face `v = -16.28`, `y = 4.6..24.8` | M_PANE `K43_GLASS` | plain courtyard elevation from 3D view |
| shop_arcades | `kit_pier_slots`, `kit_display_window`, `kit_lobby`, `kit_letters` | 12 arcade piers, 17 shop windows, 2 lobbies, 3 parody signs (`KOTERYNARZ`, `STRZYŻ`, `KAWA`) | south E arcade (`v = -2.85`), south W flush base (`v = +0.12`), SW arcade (`2.85 m` recess), `y = 0.1..3.8` | M_STONE `K43_STONE`, `K43_SHOP_FRAME`; M_PAVILION `K43_GLASS`; M_LAMP signs | street-level commercial arcades, lobbies and night retail glow |
