# Warszawa Wschodnia (podmiejski)

## 1. Identity

The suburban passenger hall of Warszawa Wschodnia at Lubelska 24 opened as part of the 1969 station designed by Arseniusz Romanowicz and Piotr Szymaniak. Nine corrugated concrete roof bays project over a recessed glazed front, diagonal columns and broad steps. Flat rear service roofs back onto the rail cutting. [PKP passenger information](https://www.pkp.pl/pl/dworce/warszawa-wschodnia-informacje-dla-podroznych), [SARP architectural record](https://obiekty.architektsarp.pl/pdf/karta,69)

## 2. Massing

Use the named suburban hall outline at (1966.5, −1867.0) and its small attached rear projection. The local origin at the west end of the rear wall is (1946.3, −1866.7). Along the rails the hall points east-northeast (0.8913, −0.4534), and its Lubelska front faces south-southeast (0.4534, 0.8913). The site is well south of the map's north-east cut, which starts at z = −2045.62. The existing Kijowska hall and platform roofs are across the tracks.

3D check: refs/wschodnia_podm/3dtiles/wschodnia_podm_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py 1900,-1930,2020,-1820 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Suburban concourse and street steps | Named 15-corner shell, 39 × 19 m envelope, 650 m², h 4.3 m. LoD2 bands near 5 and 6 m include the hall and service bar | One tall passenger level over the forecourt steps. Front wall inset under a wide cantilever, with squat side returns | fixed: separate the 4.8 m hall eave from the street steps and the lower rear roofs |
| Nine-bay folded canopy | No separate outline. LoD2 represents the named building without its pronounced repeating peaks and street overhang | Nine deep tapered folds, each with one small triangular daylight face toward Lubelska. Sandy-grey canopy narrows from about 33 m at the rear to 27 m at the projecting street edge | fixed: build nine bays and 7.1 m peaks on the tapered roof, with a deep eave past the glazed wall |
| Rear service bar and east shoulder | The back of the named polygon, including the northeast step beside the tracks | Flat grey strip across the rear, with a separate lower rusty-grey rectangular lid at the east end | fixed: use 4.3 m and 3.8 m roof levels, stepping the rear end |
| Rear projection at (1955, −1875) | Unnamed attached 6-corner part, 7 × 7 m, 46 m², h 4.3 m, incidental LoD2 at the shared edge | Dark flat rectangle projecting trackward at the west end of the rear strip | fixed: include the attached volume at 3.4 m |
| Service roof plant | Within the named footprint, unmapped separately | Short rectangular curbs and housings, including a rust-topped group near the west end and small grey units near the east | fixed: use low grouped blocks left and right of the clear midsection |
| Koleje Mazowieckie at (1927, −1854) | Separate 16-corner office, 36 × 13 m, 412 m², h 14.2 m. LoD2 main roof about 15 m | Pale four-level office immediately west with dark flat roof | not ours: retain its own LoD2 run and shell |
| Platform access and platform roofs | Raised platform polygons on the rail side, outside the hall survey box | Separate roofed stair structures and long rust-coloured roofs between tracks | not ours: existing railway and platform geometry |
| Bus-terminal shed | Beyond the survey box on the Lubelska side | Pale multi-span shed beyond the forecourt | not ours: independent bus terminal |
| Kijowska hall | Existing `wschodnia` site beyond the tracks | Much larger long-distance passenger hall to the northwest | not ours: existing railway landmark |

## 3. Facade

The Lubelska front is a full-height curtain recessed under the folded canopy. The 2021 Mapillary entrance views show narrow upright panes, wider pairs at the central doors and a single horizontal transom. Use nine groups from `kit_rhythm` with `[1, 1, 1, 1.2, 1.35, 1.2, 1, 1, 1]`. Use five divisions in each outer group and four in each of the three wider central groups. Pair charcoal steel diagonals ahead of the glass. A low opaque apron follows the bottom of the ribbon. The station name stands in small white capitals on the thin roof edge.

Each return has eight tall panes above a light stone apron, represented with `kit_curtain`. Use `[1, 1, 1, 1, 1, 1, 1, 1, -2]` from Lubelska toward the tracks. The solid east shoulder reads as horizontal limestone courses. The rail side reads as a service wall, and the returned glass carries the same subdued interior colour as the front.

## 4. Roof

`refs/wschodnia_podm/3dtiles/wschodnia_podm_top.png` shows a folded canopy about 19.5 m deep, narrowing from 33 m at the rear to 27 m at the street. Nine tapered folds run across its depth, with the ridge break around two-thirds of the way from the tracks to the front. Keep an almost level leading edge, a shallow fore-slope, taller rail-side peaks, and triangular daylight faces at the break. The flat rear service strip is asphalt grey. The east lid and one roof housing have a muted oxidised-red tone.

## 5. Colour and material

Use warm limestone `#b8ada0` on solid walls, a charcoal steel accent `#4b4842` at the canopy edge and diagonal supports, and grey-green mullions `#777e68` against muted slate glazing. The folded concrete is `#8c867a`, the flat membrane `#6e6863` and the east lid `#807268`. Use M_STONE for massing and M_PAVILION and M_PANE for glass and night fittings.

## 6. Ground

Three broad stair bands on the Lubelska side bring the forecourt to the hall's raised threshold. The outer roof edge covers the top of the stair and projects beyond the glass line. Use car collision along the occupied footprint. Keep the open forecourt and the grass strip between the roof and the running tracks clear.

## 7. Night and hours

Night check: no night photo (the two Commons Lubelska night images could not be downloaded), family default

The Commons metadata places the September 2026 pre-dawn camera on Lubelska. The image could be checked in phase 2 if the file becomes available. [November 2025 Lubelska photo](https://commons.wikimedia.org/wiki/File:Dworzec_Kolejowy_Warszawa_Wschodnia.jpg), [September 2026 Lubelska photo](https://commons.wikimedia.org/wiki/File:Warszawa_Wschodnia.jpg)

Family: screens and shop glass, neon and letters

Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | continuous glazed concourse behind Lubelska steps | warm neutral | dusk while open to 00:40, reopening at 03:30 | kit_lobby |
| edges | front soffit lip of the entrance canopy, aligned with the doors | warm white | dusk to dawn | kit_edge_line |
| letters | station name on Lubelska roof edge | soft white | dusk to dawn | M_LAMP lettering |

By day and in rain: Low southwest sun picks out the folded concrete and west return. The glass reflects the forecourt and sky. Wet steps catch the canopy light and warm hall glazing, with the sign above them.

## 8. Detail level and budget

L2 triangle budget 780. The pre-build estimate is 698 triangles including the folds, service roofs, stairs, steel supports, letters and night allowance.

```sh
python3 -I tools/facade_budget.py curtain:1:45 curtain:2:16 shade:4 --base=530 --budget=780
```

The built allocation uses the lobby glass field with its measured mullion groups, paired struts and merged sign strokes, plus the two kit curtain returns. The working estimate is 741 triangles within the original limit.

```sh
python3 -I tools/facade_budget.py curtain:2:16 shade:4 --base=665 --budget=780
```

The review uses top and orbit turntables and day, dusk, evening and late-night closeups.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hall | recessed prism | about 29 × 10 m, to 4.8 m eave | Lubelska end of outline | M_STONE massing and M_PANE glazing | One high passenger level |
| folded_roof | nine asymmetric concrete folds | 33 m rear to 27 m front, 19.5 m deep, 7.1 m high point | cantilevered toward Lubelska | M_STONE sandy-grey concrete | Tapered ridges and continuous straight eave |
| service | flat service bar, east shoulder and rear projection | three tops at 4.3, 3.8 and 3.4 m | track side | M_STONE grey and oxidised membrane | Low rear silhouette |
| roof_plant | low rectangular housings | two compact groups | flat rear roofs | M_STONE grey and dull red | Scale and roof relief |
| stair | three shallow step bands | about 29 m wide | beneath the overhang | M_STONE stone | Elevated station entry |
| glazing | curtain wall and diagonal supports | nine structural groups | Lubelska and short returns | M_PAVILION, M_PANE and M_STONE | Deep glazed entrance and dark steel frame |
| sign | station letters | one run | front roof edge | M_LAMP neutral white | Station name after dark |
