# The Eastern Wall housing slabs

## 1. Identity

Site `slabs` in `game/scripts/landmarks/centre.gd`. Four residential blocks east of
Domy Centrum, with their long fronts roughly parallel to Marszałkowska. From north
to south the map identifies Złota 6 (−862, 86), Złota 11 (−853, 190), the courtyard
slab by Chmielna (−813, 207, street number unconfirmed), and Widok 24 (−778, 308).
The passage fronts face west-southwest. Widok 24's end and the adjoining podium
appear together in `refs/slab4/street/map_4436440186631524.jpg`.

The group reads as tall pale-plaster walls, deep repeating loggias, cream ends
with small windows, and low service structures on flat roofs. Widok 24 carries
the long billboard above the west edge.

## 2. Massing

3D check: refs/p1_marsz/3dtiles/p1_marsz_top.png, p1_marsz_h000.png, p1_marsz_h090.png, p1_marsz_h270.png and refs/p1_block/3dtiles/p1_block_h045.png, p1_block_h180.png 2026-12-26. The GUGiK dt_pawilony orthophoto covers Złota 6 beyond the top crop.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Złota 6 | Stepped 41 m bar, h 37.3 m | Straight passage face, stepped courtyard perimeter and flat roof | match: retain the mapped steps and roof level |
| Złota 11 | 66 × 9 m bar, h 37.3 m | Long shallow slab over the pavilion strip | match: retain the shaft and adjoining low roof |
| Chmielna courtyard slab | 43 × 11 m bar, h 37.3 m | Free-standing bar east of Złota 11, pale continuous balcony bands on the west side | match: retain the shaft and shape the balcony run |
| Widok 24 | 42 × 14 m stepped bar, h 37.3 m | Straight billboard side above the broad southern podium, stepped rear | match: retain the shaft and rear offsets |
| Stair heads and vents | Within the slab outlines | Different low caps and taller stair heads, small aerials and vent groups | fixed: roof rim and separate service layout for each block |
| Widok billboard | No separate part | Long, dark-backed scaffold on the west roof at the south end of the group | fixed: move the existing parody from the Złota 11 roof to Widok 24 |
| Pavilions and shop roofs | Low attached or freestanding outlines | Roofs step down around the residential blocks | not ours: Wiecha roofs are built by their own site. The large shop roofs belong to Domy Centrum |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Passage and Marszałkowska | West-southwest | 270 | refs/slab2/street/map_825999825002160.jpg, refs/slab4/street/map_2196386657798411.jpg | yes | Repeated loggia openings, pale piers, ochre or rose parapets and a darker base |
| Chmielna square | South-southeast | 0 | refs/slab3/street/map_182885427038962.jpg | yes | Tight horizontal balcony rhythm and taller low-level glazing |
| Widok and Aleje Jerozolimskie | South-southeast | 0 | refs/slab4/street/map_4436440186631524.jpg | yes | Narrow cream ends with rows of small windows above a much lower podium |
| Rear yards | East-northeast | 90 | refs/slab4/street/map_1323869073009022.jpg | no | Punched windows in pale walls, with the eastern face in partial view |
| North ends | Złota and inner courts | 180 | none (open reference coverage favours the passage and south ends) | no | Short cream faces with the setback read from the roof outline |

The west-front rhythm is 8, 15, 9 and 9 stacks over eleven residential rows with
a 2.8 m pitch. Złota 11 has alternating adjacent panes beside the recessed
glazing. The Chmielna slab has pale horizontal balcony runs with the glass
behind them. The courtyard faces carry small repeated panes, following the
breaks in the mapped outline. The cream ends have short window groups where
visible. Lit door glazing sits at the foot of the eligible south ends.

## 4. Roof

Flat grey membranes with cream upstands. Złota 6 and Złota 11 have the larger
roof heads. Chmielna has two lower heads and a line of small vents. The billboard
stands on the west side of Widok 24 with a low stair head behind it. Short aerials
break the roof line. The accessible-looking terrace bands are on the lower
pavilion roofs.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| Front plaster and grid | #ece4d5, pale concrete edges | M_STONE |
| Cream ends | #e2d3b7 | M_STONE |
| Loggia parapets, north to south | #c19e71, #ba8875, #c1bab0, #be9273 | M_STONE |
| Glass and entrance frames | #465159 and dark steel | M_PANE and M_PAVILION |
| Roof decks | #65666a, #77777a, #838487, #61636a | M_STONE |
| Billboard | Charcoal backing and amber word | M_STONE and existing sign atlas |

## 6. Ground

Mapped collision footprints protect the four slabs. The sites below them own the
pavilion shopfronts and passage paving.

## 7. Night and hours

Night check: refs/dt_pawilony/1.jpg (project reference library) 2026-12-26

Family: residential grid, neon and letters

Profile: panel_estate

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| lobby | Glazed entries at the eligible cream ends | Muted warm white behind dark steel | Dusk to dawn | `kit_display_window` |
| letters | Existing ORANŻADA parody on the west roof edge of Widok 24 | Amber | Day and night | Existing sign atlas on the billboard frame |

The residential panes use `kit_night` and `kit_flat` on the stacked loggia fronts.
Warm windows light by flat and thin out through the night. The rear and end
panes use the same residential hours.

By day and in rain: low west sun warms the pale plaster and catches the balcony edges. Wet paving picks up the warmer entries and sign where the passage opens out.

## 8. Detail level and budget

L3, triangle budget 4797 (3997 measured, plus 20%). Geometry goes to the west loggia depth and roof read at
60–230 m.

## 9. Parts table

| Id | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shell | Mapped bar and returns | 37.3 m tall | Four residential outlines | M_STONE | Cream end walls and flat silhouette |
| loggias | `kit_panel_loggias` | 0.95 m deep, 11 storeys | Three passage fronts | M_STONE and M_PANE | Coloured balcony stacks |
| balcony-run | `kit_balcony_flush` | 0.95 m deep, 11 runs | West of Chmielna slab | M_STONE | Continuous pale bands |
| yard-and-end-glass | `kit_panes` | 1.14 m or 1.10 m high | Courtyard faces and cream ends | M_PANE | Flat window rhythm |
| upstands | `kit_roof_parapet_ring` | 0.32 m high | Four roof outlines | M_STONE | Pale rim above membrane |
| equipment | Roof heads, `kit_chimney`, aerials | 0.45–1.85 m high | Inboard of roof edges | M_STONE | Roof silhouette |
| sign | Steel scaffold and panel | 35 m wide × 4.3 m high | Widok 24 west roof | M_STONE and sign atlas | ORANŻADA |
