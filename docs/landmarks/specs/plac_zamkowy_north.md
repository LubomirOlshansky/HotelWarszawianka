# Plac Zamkowy north

## 1. Identity

The group between St John's Archcathedral and the Royal Castle's north wing has three faces around a treed court. The Świętojańska row is narrow and tall with red tile roofs, Dwór Dziekana Kapituły has a lower pitched main range and return, and the café yard faces a stepped charcoal deck over tan walls. Across the narrow passage, the Plebania and the adjoining unnamed house carry the red roofs round toward the castle.

## 2. Massing

Use the named Dwór Dziekana Kapituły outline and individual OSM building parts from `centrum.json`. Own the two Świętojańska outlines down to the Mansjonaria party wall, the three café outlines, and the lane-side range up to and including the two Plebania wings. Use individual LoD2 bounds centres where they fall outside the outlines. Keep the courtyard and the lane open, with a passage under the raised link. The Mansjonaria model closes the southeast tip of the block in the city.

3D check: refs/plac_zamkowy_north/3dtiles/plac_zamkowy_north_top.png 2026-12-01

Survey with `python3 -I tools/massing_parts.py -725,-1655,-605,-1592 --heights`, extended to z −1668 and −1575 for the full wings and the adjoining Mansjonaria. Roof bands are relative to the lowest sampled terrain or mesh vertex and are approximate on the slope. The capture metadata records the supplied images on 2026-12-04.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Świętojańska long outline at −713, −1600 | 245 m², h 14.2 m, LoD2 bands 17–19 m | A pale grey four-level house beside the bell tower and a smaller stone-toned house below, both with steep tiled slopes | fixed as two widths with eaves at 13.8 and 12.7 m and staggered ridges |
| Świętojańska house at −702, −1585 | Four-corner outline, h 14.2 m, LoD2 ridge about 20 m above ground | Narrow pale ochre front at the southern end of the row with its own ridge and attic | fixed with a 13.5 m eave and pitched roof at about 19.5 m |
| Dwór Dziekana Kapituły, main range | Named 477 m² L-shaped outline, h 7.6 m, LoD2 bands 11–13 m | Low pale range across the head of the tree court, with red slopes and mixed dormers | fixed with a three-storey main range to 9.3 m at the eave, with a 4.9 m rise |
| Dwór Dziekana Kapituły, lane return | Eastern leg of the named outline | Squarer three-storey end under a red hipped roof | fixed with a separate hip and a slightly higher eave at 10.2 m |
| Raised link at −668, −1643 and approach at −666, −1644 | h 7.6 m and mapped minimum height 3.3 m at the span, LoD2 high band around 16 m | Short enclosed tiled link over the lane | fixed as a raised connector with a clear passage beneath |
| Main café range at −670, −1594 | 311 m², h 10.9 m, LoD2 bands about 12 m | Three visible tiers toward the umbrellas, long charcoal flat deck with pale edges and a lower irregular back | fixed as a 10.6 m flat main volume with two lower court-side pieces |
| Café end at −661, −1609 | 126 m², h 10.9 m, LoD2 band 10 m | Separate tan end with a lower charcoal cap | match with an 8.1 m flat end and a visible seam |
| Café joint at −682, −1585 | 120 m², h 7.6 m, separate LoD2 run with two roof levels | Small stepped link from the café deck to the Mansjonaria's tiled roof | fixed with 6.4 and 8.4 m flat caps |
| Yard piece at −660, −1618 | 23 m², h 4.3 m, no useful roof band | Small low shelter behind the café end, beside the lane | fixed as a 3.3 m dark cap and pale service walls |
| House east of Dziekania at −646, −1635 | 436 m², h 7.6 m, roof bands 11–16 m | Long cream lane front, steep orange tiles and dormers, with an offset at the south hip | fixed as two roof runs with eaves near 11 m and separate ridges |
| Plebania lane wing at −663, −1654 and sliver at −660, −1648 | Main 202 m² outline, h 10.9 m, roof bands 17–19 m from downhill ground | Tall pale yellow street wing at the bend, with red tile and a hip toward the lane | fixed as a four-level wing, with the sliver folded into its roof junction |
| Plebania garden wing at −646, −1662 | 131 m², h 14.2 m, separate LoD2 run | Transverse tiled wing downhill toward the trees | fixed with its own paler walls, 12.8 m eave and shorter ridge |
| Court and café terrace | Open ground inside the ranges and beside the castle's north wing, with three mapped tree crowns in the court | Dense tree canopy in the open court, and a narrow line of pale umbrellas in the smaller yard | match, keep the mapped trees and place café sets along the deck frontage |
| Archikatedra and its bell tower | 2019 m² cathedral outline, nave roof bands up to 41 m, overlapping part at −709, −1630 and tower base at −718, −1609 | Giant copper nave and red hip on the pale tower at its southwest end | not ours, cathedral LoD2 and its existing landmark façade |
| Cathedral wall parts | Small outlines at −697/−702/−708/−714/−722 and −725/−724/−723 around the cathedral, h 3.5–17.4 m | Buttresses and wall details beside the cathedral silhouette | not ours, the church owns these parts |
| Pałac Ślubów | Three OSM parts at −636, −1615, −623, −1617 and −633, −1626, one LoD2 run | Pale transition into the Royal Castle's Saxon range | not ours, the palace beyond the lane house's south party wall |
| Castle north wing, turret and terrace parts | Parts around −618 to −606, z −1606 to −1598, with main outline farther south | Deep tiled castle wing, terrace edges and corner turret | not ours, Royal Castle and arcades |
| Mansjonaria and west side of Świętojańska | Named Mansjonaria south of the survey box, library and other tenements across the street | Buttressed hipped corner and a separate row on the opposite pavement | not ours, retain the existing Mansjonaria landmark and street blocks |
| Kanonia 8 and the Jesuit church | Separate buildings north and west of the survey box | Tiled row beyond the Plebania, and church with a copper dome and tower | not ours, outside the lane range |

## 3. Facade

The orbit views support visible grouping, with some ground and rear openings hidden by roofs or trees. Use these rhythms in facade order, with negative weights for blind margins.

- Świętojańska from the bell tower toward the square has groups `[1, 1, 1, 1]`, `[1, 1, 1]`, and `[1, 1, 1]`. Use three rows of pale crossbar sashes, a lower opening row and an inset entrance at each house. The uppermost sashes are shorter. On the court use plain punched panes in the corresponding four-, three- and three-bay groups.
- The Dwór looks into the court with `[1, 1, 1, 1, 1, 1]` and `[1, 1, 1]` on its return. Its Dziekania end has a short three-bay front, and its cathedral flank has narrower plain windows. Use three levels, with the top row close beneath the eave.
- The café front facing the castle yard reads as `[1, 1]`, then `[1, 1, 1, 1, 1, 1, 1]` across the main flat range, then `[-1, 1, -1]` on the lower end. Use square upper sashes with muted heads, and larger café glazing at ground level. The back is plainer.
- The east lane faces have a narrower `[1, 1, 1]` group and a longer `[1, 1, 1, 1, 1, 1]` group. The Plebania bends from `[1, 1, 1, 1]` to `[1, 1, 1, 1]` on the garden wing. Use a pale base with darker doorways. Keep these deep masonry fronts without balcony projections.

Use casements, masonry gateways, shopfronts, shade at the eaves, ledges at the plinth, and plain court panes. The road-side taller openings use transom sashes on a shaded reveal. Use shorter single-mullion sashes at the top.

## 4. Roof

Read the supplied `plac_zamkowy_north_top.png` first. Use individual terracotta roof pitches and staggered ridges on Świętojańska, tiled hips over the Dwór and east lane ranges, and smaller muted grey or tile dormers. Use pale stacks mostly on or just off the ridges. The model carries 16 dormers and 18 pale stacks, grouped along the slopes and party lines visible in the orbits. Small skylights and patchwork tile repairs are simplified. The café has a charcoal membrane with stepped roof heights and two low service boxes.

## 5. Colour and material

Świętojańska wall colours step from warm grey `#b7aea0` to pale parchment `#d3c5a9` and limestone ochre `#c5ac84`. The Dwór uses grey cream `#c6bcaa` and `#d3c8b3`. East lane plaster runs from pale stone to light ochre. Use dark stone plinths near `#80756a` as the accent, and chalk sashes `#ede6d7` over charcoal blue glass. The café's muted tan `#b7a38c` has a charcoal deck `#505563`; tiles vary from `#a85840` to `#bf6d50`. Use shared M_STONE and M_PANE, including the closing café entrance glaze.

## 6. Ground

Keep the mapped trees in the open court and retain the existing ground. Use eight cream umbrellas in two short staggered rows in the café yard. Put collision on the house footprints and keep passage headroom under the Dwór link.

## 7. Night and hours

Night check: no night photo (photo hosts unavailable in this container and supplied 3D Tiles are daylight), family default

Family: residential grid, screens and shop glass

Profile: flats_warm for the tenements, public_dark for the Plebania and retail_podium for the café fronts

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | café entrance in the main charcoal-roofed range, facing the terrace | warm cream | dusk to 01:00 | kit_lobby with closing enabled |
| stairwells | café's short eastern return beside the lane | muted warm white | evening, fewer panes late | kit_stair_strip with flats_warm |

By day and in rain: Low west light warms the Świętojańska plaster and red ridges. In wet weather the cafe glaze picks out the terrace beneath the dark eaves, with isolated warm panes higher up.

## 8. Detail level and budget

L2 triangle budget 5000, from a pre-build estimate of 4534. L2 aggregate exception for the several independent houses, connected wings, roofs and eight café sets in this one site. The rear faces use shallow punched panes.

```sh
python3 -I tools/facade_budget.py casement_dressed:183 casement:36 panes:112 shade:25 gateway:8 shopfront:8 stair_strip:1:3 chimney:22 --base=1400 --budget=5000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street_row | three prisms with pitched roofs and dressed bays | 13–14 m eaves, roofs near 20 m | Świętojańska edge | M_STONE, M_PANE | Staggered town houses and party lines |
| deanery | two pitched ranges and a raised link | 9–10 m eaves, clear passage underneath the link | head and northeast corner of the court | M_STONE, M_PANE | Dwór's lower-scaled L and tiled link |
| east_lane | pitched and hipped ranges | 11–13 m eaves | east side of Dziekania and the Plebania bend | M_STONE, M_PANE | Descending lane, stepped roofs |
| cafe | flat prisms with parapets and services | 3–11 m tall | castle-side edge of the court | M_STONE, M_PANE | Dark deck and larger base glass |
| terrace | octagonal umbrella canopies and tables | eight sets, about 2.6 m tall | between café front and castle | M_STONE | Pale umbrellas visible above the yard |
