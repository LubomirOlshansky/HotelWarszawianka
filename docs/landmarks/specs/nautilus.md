# Nautilus, Nowogrodzka 11

## 1. Identity

Kuryłowicz & Associates shaped the narrow end facing Nowogrodzka as a
silver prow, with dark bands of glass, a round service shaft and a
curved metal roof. A higher square charcoal block sits behind the prow
inside the street block. [Platan Group](https://www.platangroup.com.pl/en/portfolio_page/nautilus-en/),
[Kuryłowicz & Associates](https://www.apaka.com.pl/wp-content/uploads/pdf/budynek-biurowy-nautilus_594_pl.pdf)

## 2. Massing

3D check: refs/nautilus/3dtiles/nautilus_top.png 2026-12-01

Map survey with `python3 -I tools/massing_parts.py -480,420,-350,560 --heights`.
Use the 58-corner named Nautilus outline in `centrum.json`, near (−416, 484).
The local origin is its northwest corner (−439.1, 464.9), with u along
Nowogrodzka to the east-northeast and v into the block. The site rises
from street grade. The narrow lower wing, its shaft, and the square
rear block together cover the named outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Nautilus at −416, 484 | LoD2 37.3 m, 58 corners, 64 × 32 m envelope, 1,314 m² | Silver street wing, round shaft and charcoal rear tower, joined at a lower roof level | fixed: split the outline by roof level |
| Street prow | Survey roofs around −424, 481 at 23 m and −431, 472 at 25 m | Five office bands above a plinth (roughly 3.7 m per office floor), with an outward-raked street end and a grey rolled roof | fixed: lean the upper wall 1.35 m toward the street and roll the roof to 25.3 m, ending just past the shaft |
| Lower link and tower terrace | Survey patch around −415, 502, 278 m² near 20 m | Dark flat connector behind the prow and a pale terrace along the west and south of the tower | match: 20 m link and podium with the tower set back about 3 m on the west and south |
| Stair shaft | Rounded projection in the named outline | Full-height silver-grey cylinder with a raised rim and two short links into the street wing | match: round shaft with dark cap and pale rim at about 23 m, joined to the prow by two small bridges |
| Inner tower | Survey deck around −407, 504, 445 m² at 34 m | Square dark shaft, roughly nine floors at 3.7 m, with four rows above the terrace and a warm grey flat roof | match: 33.8 m wall top and warm grey deck |
| Tower roof plant | Survey patch around −411, 509, 97 m² at 37 m | Set-back pale service house, silver ducts and lower plant in separate groups | match: place the service house at 37.3 m on the rear half of the deck |
| part at −445, 510 | h 27.4 m (LoD2), 8 corners, 89 x 16 m, 1385 m2 | Long pale west range with repetitive stone bays | not ours: Krucza perimeter range |
| part at −450, 439 | h 27.4 m (LoD2), 13 corners, 37 x 16 m, 491 m2 | Older frontage west of the prow | not ours: separate frontage by Nowogrodzka |
| part at −365, 488 | h 24.1 m (LoD2), 69 corners, 43 x 29 m, 1026 m2 | Connected pink and green offices to the east | not ours: independent office range |
| part at −377, 530 | h 24.1 m (LoD2), 9 corners, 91 x 16 m, 1452 m2 | Long pale slab behind the tower | not ours: Wspólna perimeter range |
| part at −365, 444 | h 20.8 m (LoD2), 11 corners, 20 x 14 m, 267 m2 | Separate roof farther east on the block edge | not ours: east-side tenement |
| part at −435, 421 | h 20.8 m (LoD2), 47 corners, 37 x 19 m, 506 m2 | Tenement roof and courtyard across Nowogrodzka | not ours: north of the street |
| part at −382, 474 | h 17.5 m (LoD2), 25 corners, 41 x 11 m, 293 m2 | Narrow courtyard rear range | not ours: older building beside the site |
| part at −394, 463 | h 17.5 m (LoD2), 66 corners, 45 x 29 m, 766 m2 | Deep tenement with a dark yard | not ours: abutting tenement east of the prow |
| part at −362, 467 | h 4.3 m (LoD2), 6 corners, 12 x 6 m, 79 m2 | Small low yard structure | not ours: separate east yard |

## 3. Facade

The close views, including the Hamilton oblique, are listed in
`refs/nautilus/photos/SOURCES.md`. Keep a
darker stone plinth, a glazed strip at street level and a deep, projecting
glazed bay above it. The tall narrow panels above have cool grey
aluminium and graphite frames. Side office rows are horizontal.

| Face | Rhythm and vertical order |
| --- | --- |
| Nowogrodzka | Asymmetric six-pane grouping `[1.22, 0.9, 1, -0.68, 1, 0.9, 1.22]`. Four raked strips of windows above the projecting glass bay, the top strip shorter below the curved steel lid. Wider projecting glass bay over the ground glazing and one screened balcony at the west end |
| West and east sides of the prow | Five west bands grouped as `[1, 1, 1, 1, -0.7, 1, 1, 1, 1, -1.1, 1, 1, 1, 1, 1]`. On the east flank the shaft interrupts the rhythm `[1, 1, 1, 1, -2.4, 1, 1, 1, 1, 1]` |
| Inner tower | Four rows above the terrace and four on the lower walls. Rhythm `[1, 1, -0.24, 1, 1, 1, -0.24, 1, 1]` on the broader face and `[1, 1, 1, -0.38, 1, 1, 1]` on the short returns. Wider base glass at the entry in the yard |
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

L2 triangle budget 2500. Phase 2 pre-build estimate 2120. One site mesh with
six-triangle casements (Bars.NONE, no sill).
The plan reserves 690 triangles for massing, the profiled roof, the
shaft, roof details, portholes and the two lobby pockets.

```sh
python3 -I tools/facade_budget.py casement:130 panes:76 ribbon:15:4 ribbon:9:5 curtain:2:16 shop_band:1:7 shade:9 lesenes:1:6 canopy:2 oriel:1:1 stair_strip:1:4 balcony_run:1 --base=690 --budget=2500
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
