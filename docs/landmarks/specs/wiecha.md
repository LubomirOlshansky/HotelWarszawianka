# The shop pavilions of Pasaż Wiecha

## 1. Identity

Site `wiecha` in `game/scripts/landmarks/centre.gd`. The four footprints sit east
of the passage behind Domy Centrum. They are the Złota 11 shop row (−863, 179),
the freestanding pavilion by Chmielna (−826, 227), the link between the slabs
(−828, 183), and the Widok 26 podium near Aleje Jerozolimskie (−804, 317). The
shopfronts principally face west-southwest. The south end of the block appears
in `refs/slab4/street/map_1034407292275804.jpg`.

Dark glazed shopfronts, a horizontal upper ribbon, and low flat roofs distinguish
the pavilions from the housing above. Złota 11 is a narrow roof terrace and
Widok 26 is a broad mechanical roof.

## 2. Massing

3D check: refs/p1_marsz/3dtiles/p1_marsz_top.png, p1_marsz_h000.png and refs/p1_block/3dtiles/p1_block_h045.png, p1_block_h180.png 2026-12-26. Cross-checked against the GUGiK dt_pawilony orthophoto.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Złota 11 | 74 m L-shaped retail part, h 4.3 m | Long slim terrace with a short return at each end | differs: the street photo shows the upper glazed band below the housing. Retain the authored 7.2 m deck height |
| Chmielna pavilion | 16 × 10 m retail part, h 7.6 m | Small freestanding pavilion with one large rooflight | match: retain the authored 7.2 m deck and model the rooflight |
| Link behind Złota 11 | 43 × 15 m part, h 7.6 m | Crosswise roof between slabs with alternating dark and pale strips | fixed: reproduce the transverse rows on the retained deck |
| Widok 26 | Stepped 42 × 31 m podium, h 7.6 m | Broad charcoal deck and dense banks of silver plant under Widok 24 | fixed: replace the two generic boxes with the service yard and access strip |
| Edge and service structures | Decks only in the map | Low parapets, raised glass and service equipment | fixed: inner parapet faces, different deck surfaces and low plant per roof |
| Shops west of the passage and Scena Relax | Large shop and theatre masses of their own | Adjacent higher roofs and independent plant | not ours: Domy Centrum and the theatre own those roofs |
| Zodiak and Patelnia entrances | Distinct outlines and below-ground structures | Set-back pavilion room and curved entrance covers | not ours: Zodiak is documented in pavilions.md. The sunken site owns the entrance barrels |

## 3. Facade

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| Passage front | Pasaż Wiecha | 270 | refs/slab2/street/map_825999825002160.jpg, refs/slab3/street/map_564483238274903.jpg | yes | Continuous shop glazing, upper ribbon and cafés beneath the slab |
| Chmielna square | Pasaż Wiecha crossing | 0 | refs/slab3/street/map_335733381224568.jpg | yes | Low freestanding retail block and glass around the corner |
| Widok 26 south corner | Aleje Jerozolimskie and Widok | 0 | refs/slab4/street/map_1034407292275804.jpg | yes | Brown shop base under a broad pale fascia |
| Rear and northern returns | Service courts and Złota | 90 | none (parts are screened by the residential slabs and the theatre) | no | Pale upper band and the shorter return of the dark fascia |

Shop frames follow the established 2.2 m bay rhythm. The upper ribbon follows
the mapped sides and uses a 1.5 m frame pitch. The refit concentrates geometry
above the existing fascia and display lighting.

## 4. Roof

Złota 11 has pale gravel, a long paved strip, small condensers and a planter in
the wider end of the terrace. The freestanding pavilion has dark felt and a long
framed ridge light. The link has a dark deck with pale cross-ribs, low long
rooflights and one planted tray. The Widok podium has a service strip, two rows
of equipment and wide right-angle ducts. The four parapets have shaded inner
faces and pale coping.

## 5. Colour and material

| Part | Colour | Material |
| --- | --- | --- |
| Shop glass and front | #2b3035, #1b1d20, #3b2b24 at Widok | M_PAVILION and M_STONE |
| Upper band and parapet | #e9e8e3, pale coping | M_STONE |
| Upper strip windows | #3b4753 | M_PAVILION + 0.5 |
| Gravel and felt | #a3a19b, #5d6062, #595b60, #505359 | M_STONE |
| Equipment and metal | #9b9b94, #b0b4b3 | M_STONE |
| Rooflights and planting | Steel-blue glass and #67734e foliage | M_GLASS_ROOF and M_STONE |

## 6. Ground

The mapped pavilion outlines keep their collisions. Existing paving, furniture
and white Y-masts belong to the first-scene mesh and its lamp pools.

## 7. Night and hours

Night check: refs/dt_pawilony/1.jpg (project reference library) 2026-12-26

Family: screens and shop glass, neon and letters

Profile: retail_podium

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| screen | Shop displays and the kebab hatch above the serving counter | Warm amber with isolated cool panes | Evening trade, hatch through the night | Existing M_LAMP displays, 5 cm ahead of the glass |
| lobby | Shop glazing and upper ribbon | Warm below, subdued cool above | Dusk and night | M_PAVILION glass tones |
| letters | Existing fascia and blade words | Shop colours and orange at the hatch | Evening and night | Existing sign atlas |
| edges | Bulb strings above the café fronts | Warm white | Evening | Existing festoon meshes |

By day and in rain: west sun catches the pale roof edges while the dark roofs keep the rooftop plant legible. The wet passage picks up the shop displays and strings below the eaves.

## 8. Detail level and budget

L3, triangle budget 4215 (3512 measured, plus 20%). The added detail is concentrated on the flat decks.
Individual light and plant profiles share the building surface.

## 9. Parts table

| Id | Shape | Size | Position | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| shop | Glass perimeter with frames | 3.8 m to fascia | Four footprints | M_PAVILION and M_STONE | Dark shopfronts |
| ribbon | Glazed band | 4.9–6.1 m high | Upper storeys | M_PAVILION + 0.5 | Continuous window rhythm |
| terrace | Gravel, paved strip and planted tray | 53 m service strip | Złota 11 | M_STONE | Long exposed apron |
| rooflight | `kit_shed_lantern` | 8 m ridge light with smaller lights in the group | Chmielna pavilion and link | M_GLASS_ROOF and M_STONE | Glass from above |
| ducts | Footed L runs and box equipment | 0.65–1.18 m tall | Widok 26 | M_STONE | Mechanical yard |
| roof-edge | `kit_roof_parapet_ring` | 0.35 m high | Roof perimeters | M_STONE | Inner edge and coping |
| displays | Glazed quads, fascia and bulb strings | At shop-bay scale | Pavilion fronts | M_LAMP and existing sign atlas | Night activity |
