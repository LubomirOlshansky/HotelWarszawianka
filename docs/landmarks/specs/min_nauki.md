# Ministerstwo Nauki i Szkolnictwa Wyższego

## 1. Identity

Wspólna 1/3 is a long, pale-beige ministry with two square arms framing the open Hoża forecourt. Its shallow central projection, flat grey decks and pale rooftop service channels read from above. The guest entrance is on Hoża 20 and Wspólna has two secondary entrances. [Ministry accessibility statement](https://www.gov.pl/web/nauka/informacja-dla-osob-majacych-trudnosci-w-poruszaniu-sie)

## 2. Massing

Use the named OSM outline, centred near (−257, 678). In plan take the Wspólna long axis from (−306.0, 675.7) along (0.9589, −0.2838). The forecourt opens south. The main range is 92 m long and 12.8 m deep, widening to 15.7 m at the centre. Both arms are about 14 m wide and extend to 32.5 m from Wspólna. Use 25.7 m at the eaves, measured from the lowest mapped ground. The ground and five full office levels imply 6 × 3.7 = 22.2 m. The shallow service level and deep head account for the remaining height, consistent with the LoD2 section.

3D check: refs/min_nauki/3dtiles/min_nauki_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -319,645,-201,715 --heights`. The local capture was regenerated on 2026-12-03.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Wspólna range | Named 67-point outline, 92 × 34 m, 1847 m², tagged 20.8 m. LoD2 26 m over 1083 m² and 28 m over 689 m² | Six full levels below the short top row. Long and straight along Wspólna with a 3 m central step toward Hoża. Flat warm-grey roof | fixed: 25.7 m eaves and a shallow centre projection |
| West arm | Same outline, about 14 × 32.5 m | Same eaves as the spine, pale wall with a short upper band and a flat grey roof. Ends at the forecourt drive | match |
| East arm | Same outline, about 14 × 32.5 m | Same eaves as the west arm. Slim grey deck and distinct pale roof channel | match |
| Hoża entry projection | The centre risalit is mapped. Its lower entrance roof is absent from the plan | Low, wide ochre lid, about one office level up, projecting about 3 m into the open U | fixed: add the entrance roof at 4.6 m |
| Wspólna rooftop channel | Upper band in LoD2 | Continuous dark-grey strip with pale edges and two bends into the wings | fixed: model the raised rims and dark channel as flat volumes |
| West and east roof channels | Upper band in LoD2 | Long narrow pale-sided runs down both arms, inside the roof edge | fixed: low equipment strips to about 27.5 m |
| West headhouse | LoD2 high point about 30.3 m | Squarish light-grey room at the west shoulder of the main range | fixed: raised box to 30.0 m |
| East headhouse | LoD2 about 28.7 m | Smaller room near the east shoulder with a pale grey cover | fixed: raised box to 28.7 m |
| Part at −307, 709 | h 4.3 m, 51 m², LoD2 about 4 m | Low roof near the west drive, physically separate from the arm | not ours: separate service building beside the west drive |
| Part at −315, 654 | h 3 m, 13 m², OSM only | Small detached object toward Wspólna, with no connection to the ministry roof | not ours: separate structure west of the ministry grounds |
| Larger blocks across Wspólna and Hoża and to the east | Their centres fall beyond the survey box | Massed, closed-court ministry across Wspólna, pink residential slab across Hoża and the separate court building to the east | not ours: intervening streets and drives separate their footprints |

## 3. Facade

Count the paired openings as one bay with a central mullion where the kit budget allows. `min_nauki_face163.png` shows 17 paired axes in the Wspólna centre and four on each shoulder. The rhythm in the centre is `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`, bounded by the solid steps in the wall, with `[-0.55, 1, 1, 1, 1, -0.38]` on each shoulder. The ground-floor doors sit near the two shoulders. The short top row and four taller upper rows sit above the base.

From `min_nauki_face073.png` and `min_nauki_face253.png`, use an eight- and nine-pair rhythm on the outer west and east wings, with solid margins `[-0.65, 1, 1, 1, 1, 1, 1, 1, 1, -0.70]` on the west and one more paired bay on the east. The Hoża wing ends use `[-0.42, 1, 1, 1, 1, -0.45]`. `min_nauki_h343.png` shows five pairs on each of the three Hoża ranges. Use `[1, 1, 1, 1, 1]` on the two recessed ranges and `[1, 1, 1.2, 1, 1]` on the projecting one. Draw simple panes in the two inner arms, six grouped axes per side. Bring the sill lines and stone divisions through the central projection. The Hoża entrance is a five-opening square portico with a row of pale supports under the signed ochre roof and warm glass behind it.

## 4. Roof

`refs/min_nauki/3dtiles/min_nauki_top.png` shows three joined grey decks, a dark longitudinal roof channel and raised pale shoulders, two long lines in the wings, a taller room on the west shoulder and a shorter room to the east. The centre entry cap is light ochre. The small individual vents can be resolved during facade review.

## 5. Colour and material

Wall sandstone `#c6baa5`, accent and entry cap `#a18a6b`, window frames `#e9e7dc`, dark blue-grey glazing `#65727b`. Roof deck `#777577`, channel `#50535b` and the raised equipment surrounds `#b0adb0`. Use M_STONE for the opaque massing and M_PANE for the eventual windows.

## 6. Ground

The paved Hoża forecourt is open between the arms, with a drive along the street edge and two lawn rectangles by the main range. Ground follows the existing city grade. Preserve the volume's wall collision and the access space between its arms. The main entrance sits back beneath a low roof at the centre of the U.

## 7. Night and hours

Night check: refs/min_nauki/night/min_nauki_night_1.jpg 2018-08-04

Family: floodlit stone

Profile: public_dark

The Hoża view shows a small amber pool low on the west side and largely dark upper windows. The game keeps the forecourt glazing and side portico bays dark, with the west lamp and warm central vestibule visible. The image records one night and leaves the usual hours open. [Mapillary night view](https://www.mapillary.com/app/?pKey=4167045543376438)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | low wall lamp near the west forecourt approach | amber `#ffc283` | dusk to dawn | short M_LAMP strip |
| lobby | recessed Hoża main doors below the centre projection | soft warm white `#d9b794` | dusk to dawn | kit_lobby |

By day and in rain: Low southwest sun warms the beige Hoża stone and catches the pale roof edges. Wet paving picks up a small warm pool by the west approach and the entry glass.

## 8. Detail level and budget

L2 triangle budget 3000. The pre-build estimate was 2726. The face-view count was estimated at 2766 including the allowance for paired mullions, supports, the shell and lighting. The final mesh measures 2823 triangles after adding mullions at the shoulders and recessed Hoża bays.

```sh
python3 -I tools/facade_budget.py casement:322 panes:136 arcade:1:5 lesenes:1:24 shade:25 --base=430 --budget=3000
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | U-shaped prism | 92 × 32.5 m, eaves 25.7 m | Wspólna and two wings toward Hoża | M_STONE sandstone | Open forecourt |
| entry_roof | low flat slab | about 20 × 3 m, top 4.6 m | centred on Hoża risalit | M_STONE ochre | Guest entry projection |
| roof_channels | slim raised boxes and headhouses | strips to 27.5 m, rooms to 30.0 m | back spine and both wing decks | M_STONE grey | Pale tracks around the dark deck |
| office_rows | kit_rhythm and kit_casements | ground, four tall rows and short head row | street elevations and courts | M_STONE and M_PANE | Regular stone office grid |
| masonry | kit_lesenes, kit_shade and kit_arcade | shallow divides and five entry bays | elevation breaks and Hoża entry | M_STONE sandstone | Centre portico and deep eaves |
| night | kit_lobby and M_LAMP strip | entry-width glass and single low lamp | Hoża | M_PAVILION and M_LAMP | Low warm light on the forecourt |
