# Polski Instytut Ekonomiczny · Aleje Jerozolimskie 87

## 1. Identity

A seven-level masonry office stands end-on to the avenue. Four tall window
fields, double horizontal stringcourses, a deep crown and a lower single-bay
link distinguish its short north frontage. The link stands above the passage
next to No. 85. The institute lists its seat at No. 87.
[Polski Instytut Ekonomiczny](https://pie.net.pl/polityka-prywatnosci/).

## 2. Massing

3D check: refs/kemal3/3dtiles/kemal3_top.png 2026-12-03

The December 3 block survey returned no ground sample in three runs. Use the
mapped outline, the roof bands and Mapillary alongside Street View.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Office at (−1625, 779) | 47 × 16 m stepped outline, 692 m². LoD2 deck about 27 m | Tiles blurry here. LoD2 roof levels + street photos show the full-height office, with the upper outline legible in the May 2026 street frames | match with a flat deck, a small set-back service cap and the west recess |
| Link at (−1617, 762) | Raised 6-corner outline, 12 × 6 m. LoD2 roof about 22 m above the street when referenced to the main office's grade | Tiles blurry here. LoD2 roof levels + Street View context and Mapillary show a lower one-bay range above the passage | fixed with a clear carriageway below |
| No. 85 and rear | Adjoining named footprint above a separate carriage entrance | Tiles blurry here. LoD2 samples + street photos distinguish the palazzo from the grey stone link | not ours, preserve its separate outline |
| No. 89 and WKD | The long slab and the station have separate sites | Tiles blurry here. LoD2 roof levels + Street View establish the gap and the cutting | not ours, keep both sites and the existing shop |

## 3. Facade

From the east the avenue rhythm is one wide link bay and four near-equal
main bays, `[1.6, 1, 1, 1, 1]`. Run the four main bays on their own
plane with `kit_rhythm` `[1, 1, 1, 1]`. The link has five upper rows and
the main front six. Broad pale stone uprights span the middle rows, with
a stringcourse above the first upper row and between the lower and upper
groups. Use pale cross-barred casements. The west flank has a projecting three-bay middle section with an arched
court entrance. Use `[1, 1, 1, 1, -0.5]` on the avenue end,
`[1, 1.14, 1]` in the projecting section and `[1, 1, 1, 1, 1, 1, 1]`
on the far end. The negative bay gives the blank return before the
projection. The oblique photographs compress the far end substantially.
Use quieter rows on the east and rear.
The first upper row is lower. There are no projecting residential balconies.

## 4. Roof

Dark charcoal flat roof with an edged crown and a low plant upstand near
mid-depth, from the 27 m LoD2 band and its isolated higher cells. The
short connector has its own lower deck and a pale rail on the front.

## 5. Colour and material

Use warm grey limestone `#bab7ac`, charcoal granite `#625b53` and
light grey frames `#d9ddda`. Use cooler blue-grey panes and dark frames
on the ground floor.

## 6. Ground

Four tall square shop openings along the avenue sit above a dark sill and
granite foot. The entrance occupies a dedicated glazed bay with a modest
institute plaque. Leave the east passage clear beneath the link. Capture
the grid and subdued tenant panels of the 2026 photo. The 2019 red
restaurant fascia records an earlier tenancy.
[Entrance reference](https://commons.wikimedia.org/wiki/File:Polski_Instytut_Ekonomiczny_wej%C5%9Bcie.jpg).

## 7. Night and hours

Night check: no night photo (the available dashcam passes have strong lamp glare and do not resolve the institute lobby or office rows), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed avenue entrance | muted warm white | all night | kit_lobby |
| stairwells | rear elevation at the end of the west corridor | neutral white | with the offices | kit_stair_strip |

By day and in rain: The grey stone catches a warm edge at dusk and the
blue-grey glazing reflects sky. The doorway is the nearest source of warm
light to the wet pavement.

## 8. Detail level and budget

L2 triangle budget 2650, fixed before build from a 2416-triangle plan.

```sh
python3 -I tools/facade_budget.py casement_dressed:112 casement:24 panes:220 shopfront:8 shade:24 --base=360 --budget=2650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | stepped prism | 47 × 16 × 27 m | main footprint | M_STONE | light stone and raised charcoal crown |
| link | raised prism and kit_casements | 6 × 12 m | east flank at the avenue | M_STONE, M_PANE | single window bay over the driveway |
| front | kit_rhythm, kit_casements, kit_ledge | four fields and six rows | north end | M_STONE, M_PANE | wide frames and two stringcourses |
| pavement | kit_shopfront and kit_lobby | four bays | north foot | M_STONE, M_PAVILION | glazed base and institute entry |
