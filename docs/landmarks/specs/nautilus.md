# Nautilus, Nowogrodzka 11

## 1. Identity

Kuryłowicz & Associates shaped the narrow end facing Nowogrodzka as a
silver prow, with dark bands of glass, a round service shaft and a
curved metal roof. A higher square charcoal block sits behind the prow
inside the street block. [Platan Group](https://www.platangroup.com.pl/en/portfolio_page/nautilus-en/),
[Kuryłowicz & Associates](https://www.apaka.com.pl/wp-content/uploads/pdf/budynek-biurowy-nautilus_594_pl.pdf)

## 2. Massing

3D check: refs/nautilus/3dtiles/nautilus_top.png 2026-11-30

Map survey with `python3 -I tools/massing_parts.py -480,420,-350,560 --heights`.
Use the 58-corner named Nautilus outline in `centrum.json`, near (−416, 484).
The local origin is its northwest corner (−439.1, 464.9), with u along
Nowogrodzka to the east-northeast and v into the block. The site rises
from street grade. The narrow lower wing, its shaft, and the square
rear block together cover the named outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nautilus outline | LoD2 37.3 m, 58 corners, 64 × 32 m local axes, 1,314 m² | Two distinct grey bodies with an intermediate low link | fixed: rebuild the three levels within the named footprint |
| Nowogrodzka prow | Survey roof at 23 m around −424, 481 and 25 m around −431, 472 | Narrow silver street wing, a taller curved roof from the street edge back to the stair shaft, then a low roof | fixed: five visible office rows above the plinth, a curved crown to 25.3 m, and a lower 20 m link |
| Lower link and terrace | Survey patch around −415, 502, 278 m² near 20 m | Low dark connector behind the curved hull, with a narrow flat terrace around the high tower | match: 20 m link and podium, with the tower recessed along the west and south edges |
| Stair shaft | Rounded 30-corner bulge along the east edge of the street wing | Exposed steel cylinder with a shallow silver rim | match: rounded cap and full-height shaft at the mapped east projection |
| Inner tower | Roof groups around −407, 504 at 34 m and −411, 509 at 37 m | Dark square shaft with an eight-to-nine storey scale, flat parchment-grey deck and set-back service enclosures | match: 33.8 m wall top, 37.3 m plant enclosure |
| Pale arcaded slabs at −445, 510 and −377, 530 | Separate 27.4 and 24.1 m LoD2 outlines, each about 90 × 16 m | Long street ranges with repetitive stone bays on Krucza and Wspólna | not ours: separate perimeter ranges |
| Part at −450, 439 | 27.4 m LoD2, 491 m² | Older building across Nowogrodzka towards the west | not ours: opposite frontage |
| Part at −435, 421 | 20.8 m LoD2, 506 m² | Opposite tenement range and its courtyard | not ours: north of the street |
| Parts at −394, 463 and −382, 474 | 17.5 m LoD2, 766 and 293 m² | Older tenements and backs between Nowogrodzka and the internal yard | not ours: neighbouring courtyard walls |
| Parts at −365, 488, −365, 444 and −362, 467 | 24.1, 20.8 and 4.3 m LoD2 parts | Blocks farther east, including a composite pink and green office range and a small yard structure | not ours: separate east buildings |

## 3. Facade

The close views are listed in `refs/nautilus/photos/SOURCES.md`. Keep a
darker stone plinth, a glazed strip at street level and a deep, projecting
glazed bay above it. The tall narrow panels above have cool grey
aluminium and graphite frames. Side office rows are horizontal.

| Face | Rhythm and vertical order |
| --- | --- |
| Nowogrodzka | Asymmetric six-pane grouping `[1, 1, 1, -0.68, 1, 1, 1]`. Four main bands and a dark upper row below the curved steel lid. Wider projecting glass bay over the ground glazing and one screened balcony at the west end |
| West and east sides of the prow | Five full bands, with groups of four, four and five narrow modules on the long west elevation. The east side is split by the service shaft into two runs of four and five modules |
| Inner tower | Seven grouped openings on broad faces and six on the short returns. Four rows above the terrace and four on the exposed lower walls. Wider base glass at the entry in the yard. Small paired frames against the rain-dark panels |
| Stair shaft and court link | Slim slit in the rounded shaft. Shadowed garage and service glazing on the low link, below the internal tower |

## 4. Roof

Read `refs/nautilus/3dtiles/nautilus_top.png`. A grey barrel roof hooks
down over the narrow street end, with three small roof lights. A silver
ring caps the round shaft. The west zinc face has three circular portholes and two vertical slits. At the other end the square tower roof has a
warm grey deck, a pale plant enclosure and four duct and plant groups. The
intermediate roof is low, very dark, and set below the curve of the prow.

## 5. Colour and material

Prow cladding `#aeb6ba`, rear tower charcoal `#687079`, and warm grey
plinth `#77716a`. Frames are blue-black `#28353e`. Finish the curved
roof in dark zinc `#667580`, and the tower roof in warm grey `#a6a094`.
Use M_STONE, M_PANE and M_PAVILION in the shared mesh.

## 6. Ground

A warm glazed entrance on Nowogrodzka sits under the glazed projection.
The tower has a second entrance off the side yard. Keep the adjacent
passages open. Use short box sections along solid walls and the shaft.

## 7. Night and hours

Night check: no night photo (Polish and English searches found daylight galleries and unrelated street lighting), family default

Family: office tower

Profile: `office_rows`

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Nowogrodzka entrance and the recessed tower entrance | Warm white | all night | kit_lobby |

By day and in rain: low sun catches the silver prow and the dark glazed corner reflects the sky. Wet paving beneath the overhang picks up the warm entrance light.

## 8. Detail level and budget

L2 triangle budget 2500. Pre-build estimate 2242. One site mesh.
The plan reserves 750 triangles for massing, the profiled roof, the
shaft, and roof details.

```sh
python3 -I tools/facade_budget.py casement:154 panes:82 ribbon:8:9 curtain:5:13 lesenes:1:14 shade:16 canopy:2 --base=750 --budget=2500
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hull | Silver prism and short dark link | 11.5 m wide, 39 m deep including link | From Nowogrodzka to the rear tower | M_STONE | Narrow street wing |
| roof | Curved profile and recessed roof lights | To 25.3 m | Nowogrodzka end | M_STONE, dark zinc | Rolled prow |
| shaft | Rounded polygon and silver rim | About 5 × 8 m, 23 m tall | East side of the hull | M_STONE | Round service shaft |
| tower | Rectangular prism and plant cluster | About 31 × 27 m, to 37.3 m | Interior of the block | M_STONE, charcoal | Dark rear tower |
| elevations | kit_rhythm, kit_casements, kit_ribbon, kit_curtain, kit_lesenes, kit_shade and kit_balcony_run | Office rows behind the plinth | Prow, flank and tower | M_PANE and blue-black frames | Silver bands and graphite window grid |
| entries | kit_canopy and kit_lobby | Two warm pockets | Nowogrodzka and side yard | M_PAVILION and M_STONE | Bright ground-floor glass |
