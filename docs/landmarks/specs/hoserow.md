# Kamienica Hoserów

## 1. Identity

The 1904–05 tenement at Aleje Jerozolimskie 51 has a richly dressed street front, a tall arched passage to the Fotoplastikon and a deep court with salmon-coloured inner walls. A raised central gable breaks the burgundy street pitch. Zinc-grey rear slopes and side wings surround the court. [Warsaw museum portal](https://muzea.waw.pl/muzea/fotoplastikon/) · [Warsaw State Archives, Kronika Warszawy](https://warszawa.ap.gov.pl/wp-content/uploads/2021/07/Kronika130.pdf#page=71)

## 2. Massing

Use the named U at `(-1050, 575)`. The front runs east-northeast from `(-1068.7, 565.3)` for 30 m. The arms run south about 29 m overall. The separate parcel to the south closes the rear view of the courtyard.

3D check: refs/hoserow/3dtiles/hoserow_top.png 2026-12-01

The reference manifest dates the captures to December 4. Map query: `python3 -I tools/massing_parts.py -1094,516,-1000,625 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Jerozolimskie street range | 32-corner named U, 667 m², h 17.5 m, LoD2 run 4946 at 26–28 m | Tall ground floor and four dressed levels below a steep street pitch, with a raised central gable. A broad zinc-grey rear slope faces the court | fixed: five principal levels at nominal 3.2 m with tall base and upper rooms, eaves 20.8 m and central crown about 28 m |
| West courtyard wing | Included in the named U | Narrow pink wing with a splayed court return and zinc roofs, slightly below the front ridge | fixed: roughly 6 m wide arm, 20.0 m eave, ridge about 24 m |
| East courtyard wing | Included in the named U | Straighter 7.5 m arm with a grey shallow hip, pink court wall and pale party wall | fixed: 20.4 m eave and 24.3 m ridge |
| Main court | Recess in the mapped U | Deep open yard. The rear crossbar belongs to the next roof parcel, with a second open court beyond | match: leave the recess open and preserve the neighbour's crossbar |
| East tenement at −1015, 591 | 1269 m², h 27.4 m, LoD2 29–34 m | Taller house with an extensive green roof and open courts | not ours: retain the existing street block |
| East wing at −1006, 565 | 141 m², h 27 m | Narrow section of the neighbouring east ranges | not ours: east lot context |
| Court at −1068, 610 | 899 m², h 24.1 m | Pale Pankiewicza mass with barrel roof and its own lightwell | not ours: separate WSA site |
| Rear ranges at −1040, 597 | 552 m², h 20.8 m, LoD2 21–27 m | Dark flat crossbar with a plant box at the south of the Hoserów court. Grey and red wings wrap the next court farther south | not ours: preserve the adjoining range and its own court |
| West infill at −1066, 586 | 117 m², h 20.8 m, LoD2 25–28 m | Narrow wing beyond the west party line, beside the glazed court | not ours: west courtyard context |
| West corner house at −1079, 583 | 700 m², h 20.8 m, LoD2 26–28 m | Pale corner façade with a grey and burgundy street roof and glass over its court | not ours: retain the existing corner house |
| Tiny northeast part at −1000, 541 | 6 m², h 20 m | At the edge of the reference, below readable scale | not ours: separate east context |
| Southeast part at −1002, 623 | 413 m², h 17.5 m, LoD2 23–25 m | Low grey courtyard roofs in the southeast background | not ours: separate perimeter building |
| Southeast wing at −1006, 610 | 264 m², h 17.5 m, LoD2 23–24 m | Irregular rear wings beyond the tall neighbour | not ours: separate east parcel |
| Small part at −1012, 600 | 38 m², h 17.5 m | Small structure hidden behind the east neighbour | not ours: inside the east lot |
| South part at −1033, 622 | 371 m², h 17.5 m, LoD2 about 23 m | Grey roofs across the next courtyard | not ours: south context |

## 3. Facade

Read Jerozolimskie as seven principal axes with a wider middle group. Use `kit_rhythm` weights `[0.9, 0.92, 1.35, 1.2, 1.35, 0.92, 0.9]`. Face161 shows the middle group and the stacked balconies. The street photos help locate the groups, and the pre-scaffold exterior documents their ornament. The two end groups remain partly covered in the straight-on capture. Four upper rows carry 28 openings, eight dressed as iron French balconies. The height and head shapes vary by row. The base has one arched passage and four shopfronts, framed by pale trim and bronze-brown framing. Keep the exposed party walls blind. The three court faces use 66 simple panes, with a short amber stair light on each landing of the inner east wing. Use `kit_night("flats_warm", eave)` and `kit_flat(6.0)`. [Pre-scaffold exterior](https://www.dioblina.eu/Kamienica_Braci_Hoserow) · [Municipal courtyard photo](https://muzea.waw.pl/muzea/fotoplastikon/)

## 4. Roof

From `refs/hoserow/3dtiles/hoserow_top.png`, the visible street roof has two burgundy flanks and a higher central span. A slightly warmer terracotta strip sits behind its ridge. The broad court slope is pale zinc, the west arm has an irregular court-side roof line and the east arm has a longer straight hip. Model the central street gable as roof massing. The seven visible chimney and vent groups can be reduced to simple stacks in Phase 2.

## 5. Colour and material

Daylight wall `#c9b49e` warm stone, accent `#67554b` dark bronze-brown, frames `#eee5d2` warm ivory. The court walls are salmon plaster `#b48b76`. Use shared `M_STONE` with muted burgundy `#784c45` and zinc grey `#818c98` roof colours.

## 6. Ground

The street base has a tall passage into the court, dark thresholds and shop glass. Preserve the pavement edge. If the later build uses an arcade sign, use “FOTO OKO” in place of tenant lettering.

## 7. Night and hours

Night check: no night photo (address and Fotoplastikon searches yielded exterior daylight or interior photographs), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | inner wing beside the gate | soft amber | all night | M_LAMP strip |
| lobby | arched gateway and court passage | warm cream | all night | kit_lobby |

By day and in rain: evening light warms the west edge of the Jerozolimskie stone, with the court in softer reflected light. The lit passage and a few warm flats carry into the wet boulevard. Keep the lamps brighter than the flats.

## 8. Detail level and budget

L2, triangle budget 1450. `facade_budget.py tenement_window:28 shopfront:4 gateway:1 panes:66 french_balcony:8 chimney:7 shade:3 --base=320 --budget=1450` estimates 1298 triangles. Keep the remainder for roof variations and lights. Review the top and orbits, then the four driving-zoom lighting rows after sign-off.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front_range | prism | 30 × 16 m, 20.8 m eave | Jerozolimskie | M_STONE | full street mass |
| court_wings | two offset arms with pitched roofs | 6–7.5 × 13 m beyond main range | either side of the court | M_STONE | open courtyard |
| main_roof | split-pitch roof with higher gabled centre | 30 × 16 m, about 28 m peak | above the street range | M_STONE | burgundy street pitch and zinc court slope |
| vents | kit_chimney | 7 groups | main and wing ridges | M_STONE | roof texture |
| street_openings | kit_tenement_window | 28 openings | upper street rows | M_STONE / M_PANE | alternating heads |
| balcony_runs | kit_french_balcony | eight fronts | central stacks | M_STONE / M_PANE | iron silhouettes |
| yard_openings | kit_panes | 66 openings | court-facing walls | M_PANE | quiet pink court |
| ground_openings | kit_gateway and kit_shopfront | 1 gate, 4 shops | main street | M_STONE / M_PANE | carriage entry |
| dark_edges | kit_shade | 3 lines | base and under the crown | M_STONE | shadow under projections |
| court_lights | M_LAMP strip and kit_lobby | stair and gate | inside the passage | M_LAMP / M_PAVILION | warm entrance |
