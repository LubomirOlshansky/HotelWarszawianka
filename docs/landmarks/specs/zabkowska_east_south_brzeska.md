# Ząbkowska 18 at Brzeska

## 1. Identity

A blue and sage street wall meets Brzeska at a chamfered corner with a tall
ochre-framed glazed stack. A deep U encloses the south court. The slate crown rises
in interruptions along Ząbkowska and drops over both returns.

[Corner building and the ground-floor premises](https://fotopolska.eu/Warszawa/b50415%2CZabkowska_18.html)

## 2. Massing

3D check: refs/zabkowska_east/3dtiles/zabkowska_east_h180.png 2026-12-04, with refs/zabkowska_east/3dtiles/additional/zabkowska_east_top.png

Map survey: `python3 -I tools/massing_parts.py 1143,-2164,1210,-2116 --heights`.
h000, h045, h090, h135, h225 and h270 show the three sides of the U and the adjacent houses.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ząbkowska 18 (1197, -2144) | h 24.1 m, LoD2, 13 corners, 1331 m² | U-shaped block with 7 visible street levels and a roof above. Heights 26–31 m in LoD2 | fixed: keep the U and give the three limbs their own roof shapes |
| Main street range | Long street side of the outline | Slate and dark sage pitched crown, two darker raised heads, blue west and sage east. Higher flat ground floor | fixed: 23.0 m wall, pitches to 28.2 m with two eave breaks |
| Brzeska return and chamfer | Short west leg of the U on the map | Corner upper street stack stands a little proud and return slopes down toward the adjoining house | fixed: 22.6 m eave, 26.6 m return ridge and 27.4 m street hip at the chamfer |
| East court return | Short east leg at the drive | Six to seven levels on the warm plaster wing with a brown-grey crown. Gap to 22/24/26 stays open | fixed: eave 22.0 m, ridge 26.1 m and a warmer roof value |
| Brzeska 20 (1201, -2118) | h 20.8 m, LoD2, 35 corners, 503 m² | Separate rear-facing range against the west leg. Roof is lower and of a different material | not ours: the separate Brzeska address keeps its existing model |

## 3. Facade

Read public fronts west to east, with returns away from the junction.
Street reference: refs/zabkowska_east/streetview/ and refs/zabkowska_east/photos/
The rhythms use one entry per opening or blind stair position. Read the upper storeys separately
from shop and passage openings. Trees and changes in setback hide some end bays.

| street face | upper rows | kit_rhythm | ground and accents |
| --- | --- | --- | --- |
| Ząbkowska west | 6 | [1.4, 1, 1, 1.2, 1.4, 1, 0.95] | Grey-blue wall, narrow gilt glazed stack and broad ochre shop frames. |
| Ząbkowska sage | 6 | [1.15, 1, 1.12, 0.92, 1.15, 1, 1.18, 0.95, 1.35] | Pairs of windows and the wide passage below the central bay, visible in h150. |
| Ząbkowska east end | 6 | [1.1, 1.3, 0.9, 1.05] | Warmer plaster and the short return toward the drive. |
| Brzeska return and chamfer | 6 | [1.45, 1, 1, 1.5, 1, 0.95, 1.2] and [1] | Ochre mullions, glass-walled corner stair and the pale cap at the chamfer. |

## 4. Roof

The east top and h000/h180/h270 show the slate street roof, the lighter Brzeska leg and the warmer east court return. Three raised interruptions break the long street slope. The adjoining Brzeska 20 has its own roof.

## 5. Colour and material

Wall #8a9aa2 on the western section and #91a096 on the longer street section. The east yard return uses warm plaster #b5a08a.
Accent #b18e55 for corner mullions and fascia, window frames #deded4. Slate roof
#555b65 on the street and #746660 on the east yard wing. Dark ground volume #677779 where the glazed base recesses.
Use shared M_STONE for the mass and M_PANE for ordinary glazing. The warm shop display uses the closing M_PANE mode from kit_lobby.

## 6. Ground

Leave the drive east of the corner block and the south court open. The projected
map yard finder did not report the south court as enclosed. The direct street photo
yZk h150 shows the real open passage in the sage front. Plan kit_gateway and shopfronts
across the existing street base.
Use generic Polish shop labels with English glosses in the data if signs are needed in phase 2.

## 7. Night and hours

Night check: no night photo (the searched night views show the works or the older block west of Brzeska), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Brzeska corner stack | pale warm amber | all night | kit_stair_strip with glass_lantern |
| lobby | One shop on the blue Ząbkowska frontage | warm white | dusk to closing | closing kit_lobby in one kit_shopfront |

By day and in rain: The corner glazing takes a low western reflection while the blue wall stays cool. Wet setts mirror the ground-floor shops and stair lights.

## 8. Detail level and budget

L2 triangle budget 2100. Phase 2 pre-build estimate 1948 triangles within the fixed phase 1 cap.
Use dress on street-level and identity bays, plain casements on repeated upper axes, and panes
on the rear. The massing allowance includes the dormers where visible, the fixed roof geometry and small light strips.

`python3 -I tools/facade_budget.py casement:122 casement_dressed:42 panes:48 balcony_run:8 gateway:1 shopfront:10 stair_strip:2:6 shade:13 chimney:5 --base=230 --budget=2100`

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street body | roofed U with separate blue and sage volumes | 21.7–28.2 m | Ząbkowska and both return legs | M_STONE | chamfered block and open court |
| raised roof | hipped strip and two interruptions | up to 28.2 m | main street crown | M_STONE slate | broken silhouette |
| street fronts | kit_rhythm, kit_casements, kit_balcony_run | per street rhythm | both public facades | M_PANE and M_STONE | upper steps and wide glazed stacks |
| ground and night | kit_gateway, kit_shopfront, kit_stair_strip, kit_lobby | ground level and six upper rows | sage passage and blue corner | M_PANE (including the closing shop display) | recessed passage and shops |
