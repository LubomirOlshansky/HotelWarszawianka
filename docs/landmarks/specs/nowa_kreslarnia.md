# Nowa Kreślarnia

## 1. Identity

Tadeusz Zieliński's 1923–25 drawing school at Koszykowa 75 has two historic ranges bent around a large round stair with a low cap. A short dark glazed link connects a lower 2015 teaching wing to the southeast end. The original has classical pale masonry and the later wing has ash-grey stone cladding and tall glass slots. [Politechnika Warszawska campus guide](https://www.pw.edu.pl/kampus/gmach-nowej-kreslarni) · [2015 wing completion](https://www.skanska.com/pl/pl/komunikaty-prasowe/2015/skanska-zakoczya-budow-nowej-krelarni-w-warszawie)

## 2. Massing

3D check: refs/nowa_kreslarnia/3dtiles/nowa_kreslarnia_top.png 2026-12-01

The requested top capture is missing. The 4 December h000 orbit shows the historic roof, stair and link with the outer portion of the annex cut by the frame. Use the local GUGiK height plan over the named outline and the campus-side Mapillary frames to check the annex. Run `python3 -I tools/massing_parts.py -1145,1230,-1035,1341 --heights`. The historic wall has the three original levels and a later raised level. The revised wing has five levels in the university's project description. [University project bulletin](https://www.biuletyn.pw.edu.pl/Wydarzenia/Rozbudowa-Wydzialu-Transportu-Politechniki-Warszawskiej)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Historic north-west and south-east ranges at −1088, 1289 | Named 33-corner outline, 82 × 28 m envelope, 1410 m², tagged 14.2 m. LoD2 roof band about 23 m over 1396 m² | Two shallow charcoal pitched roofs with a bend in alignment. The historic high-ceilinged building has an added top level (4 × 3.7 m plus a deeper section and roof) | fixed: keep the kink, set a 21.8 m eave and shallow 23.2 m roof ridges |
| Circular stair at the elbow | Curved indentation and projection in the historic outline; no separate height tag | A roughly 12 m low round lid on the courtyard-side arc is the distinct roof landmark | fixed: keep the rounded projection and add the muted round cap, ending at 23.2 m |
| Wing link at −1072, 1319 | 9 corners, 6 × 7 m, 41 m², tag 14.2 m, OSM only | Dark blue-grey seam between the pale end wall and the detached wing. It reads as a lower glazed bridge | fixed: small raised link with roof at 16.5 m |
| 2015 wing at −1091, 1329 | 75 corners, 18 × 36 m, 597 m², tag 14.2 m, OSM only | Stone rectangular academic volume with a flat grey roof, a recessed top edge and a long rooftop plant bank. The orbit cuts the far end. The campus photos show dark vertical glass between stone fields | fixed: include the documented wing at 18.2 m (five levels × 3.7 m) and a 19.6 m rooftop spine. Simplify the repeated facade teeth at this stage |
| Part at −1108, 1248 | 10 corners, 7 × 8 m, 56 m², tag 4.3 m, LoD2 about 5 m | Low standalone gate building by the north approach | not ours: campus gate shell is outside the historic range |
| Part at −1105, 1248 | 5 corners, 4 × 2 m, 6 m², tag 4.3 m | Small portion alongside the gate building | not ours: separate gate element |
| Part at −1131, 1242 | 5 corners, 3 × 3 m, 6 m², tag 4.3 m | Tiny street-side structure west of the gate | not ours: outside the named footprint |
| La Viet at −1054, 1255 | 4 corners, 10 × 6 m, 61 m², tag 4.3 m, OSM only | Small building beyond the street-side junction | not ours: unrelated street shell |
| Nobu frontage, Gmach Chemii and university buildings to the west | Separate mapped volumes across Koszykowa and beyond the campus lanes | Terraced glazed hotel and larger academic buildings show up around the site | not ours: separate city buildings |

## 3. Facade

The Koszykowa side of the original reads as two arms with an emphatic entrance bay. Plan `[1,1,1,1,1,1,1]` for the northwest run and `[1,1,1,1,1,1,1,1]` for the southeast run, with `[1.2,1.4,1.2]` at the pilastered entrance. On the end facing Noakowskiego use `[1,1,1]`. On the campus side keep a narrow blind join on each side of the rounded stair axis, `[-0.5,1.25,1.25,1.25,-0.5]`, and regular punched casements in the adjacent wings. The historic street counts are provisional behind trees and need a clear square-on view. Use damped cream lintels, `Bars.CROSS` in warm grey frames and an accent plinth. The 2015 wing reads as tall pale fields with vertical blue-grey openings. On its campus approach the obliques suggest `[1,-0.65,1,-0.65,1,-0.65,1,-0.65,1]`, with `[1.2,-0.8,1.2]` at the short end. Use `kit_curtain` for its deep vertical slots and the connector. There are no balcony stacks.

## 4. Roof

In the h000 orbit and GUGiK height plan, the two older ridges are low behind charcoal margins. The stair cap is a round grey disc with a shallow rise, wider than the interior stair opening. The southeast annex has a charcoal flat deck and a line of plant boxes along a narrow raised spine. Keep the link roof below the historic cornice.

## 5. Colour and material

Use pale warm lime plaster `#d4c8b4`, darker plinth stone `#8e887b`, and muted grey-brown window frames `#575a59`. The historic roof is `#626770`, the later wing is ash limestone `#aeada4` with a cool dark roof `#525961`, and the glazed joint is blue-grey `#58686e`. Use M_STONE for the solids and M_PANE for facade glazing, the stair, and the closing lobby and link.

## 6. Ground

The northern fence and campus drive stay open. Add wall collision to the two historic ranges and the annex, with ground clearance under the raised link. The old stone entrance has a plain plaque. The annex uses a dark base band and a shallow canopy over its accessible entry.

## 7. Night and hours

Night check: no night photo (the Koszykowa Mapillary night frames show street lights and leave the school's facade in shadow), family default

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | 2015 wing's recessed entrance | warm neutral | dusk to the 22:00 Evening to Late transition | closing M_PANE |
| stairwells | short vertical stack in the round historic stair | warm cream | dusk to dawn | kit_lesenes and fixed M_PANE stack |
| lobby | short glazed link at the southeast join | muted neutral white | dusk to the 22:00 Evening to Late transition | closing M_PANE |

By day and in rain: The southwest campus walls pick up the late sun. Annex glass mirrors the cool sky, and the recessed door puts a modest glow on wet pavement.

## 8. Detail level and budget

L2 triangle budget 2550. Pre-build plan 2308 triangles, including 430 for the bent shell, round cap and linked wing. Review the massing turntable before the facade closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:126 panes:96 curtain:2:27 stair_strip:1:4 gateway:1 shade:20 --base=430 --budget=2550
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic | bent prism and two shallow roof hips | 82 m envelope, 21.8 m to eave | Koszykowa and Noakowskiego corner | M_STONE | Historic teaching ranges with a bend |
| stair | curved projection and broad round cap | roughly 12 m across | court-side elbow | M_STONE | Circular stair silhouette |
| wing | long prism and rooftop plant spine | 18 × 36 × 18.2 m | southwest of the historic southeast end | M_STONE limestone | Lower 2015 range |
| link | raised prism | 6 × 7 m, top 16.5 m | southeast join | M_STONE and scheduled M_PANE | Dark break between the two buildings |
| faces | dressed casements, entrance and vertical glazing | four historic levels, five annex levels | street and campus approaches | M_STONE, M_PANE and M_PAVILION | Lime masonry against blue-grey slots |
