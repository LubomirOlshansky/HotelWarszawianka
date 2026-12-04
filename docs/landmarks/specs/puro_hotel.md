# PURO Warszawa Stare Miasto

## 1. Identity

The hotel at Canaletta 4 is one street behind Plac Teatralny, near the west side of Teatr Wielki. Two connected guest-room volumes and a low pavilion wrap a small patio. Light, finely ribbed precast concrete frames large square windows. The entrance fronts Canaletta and the MUND UP terrace sits above the guest rooms. [Kikowski Architekci](https://kikowski.pl/projekty/hotel-puro-canaletta/), [facade manufacturer Betard](https://betard.pl/realizacje/puro-hotel-warszawa-stare-miasto), [hotel rooftop](https://purohotels.com/pl/warszawa-miasto/warszawa-stare-miasto/restauracje/mund-up-warsaw)

## 2. Massing

Use the named 12-point outline. In a frame from (−1116.3, −1005.8) toward (−1088.5, −992.6), u runs along Canaletta and negative v points inland from Canaletta. Keep the open east-facing notch between the two guest-room volumes.

3D check: refs/puro_hotel/3dtiles/puro_hotel_top.png 2026-12-01

The prepared views were captured on 2026-12-03, but the imagery at this location predates construction. The two 2018 LoD2 runs and 2020 Mapillary views show the fenced redevelopment site beside the old office fabric. For the completed hotel, use the mapped footprint, the published two-segment description and the construction report's eight above-ground levels and steel rooftop structure. Roof positions, setbacks and dimensions are provisional pending a current aerial photograph. The map survey used `python3 -I tools/massing_parts.py -1125,-1052,-1042,-982 --heights`. [Construction report](https://obiektykomercyjne.muratorplus.pl/aktualnosci/w-miejscu-biurowca-z-prl-u-hotel-puro-nad-zabudowa-placu-teatralnego-wyrasta-juz-betonowa-konstrukcja-zdjecia-aa-3b9Q-L1Hn-pCvW.html), [completed building and site plan description](https://sztuka-architektury.pl/article/18437/hotel-puro-canaletta-skandynawska-oaza-w-sercu-warszawy-od-kikowski-studio)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Canaletta hotel wing at −1094, −1018 | Named hotel polygon, 31 × 39 m envelope and 1001 m², tagged 14 m | The old low black-roofed deck occupies part of the street wing plot. Published hotel views show a tall pale room volume and a glazed ground level | differs: build the hotel at about 26.8 m to the parapet, estimated from a tall ground floor and seven room floors around 3.2 m |
| North hotel wing and connecting spine | Behind the mapped patio notch on the same polygon | The former flat-roofed office slab dominates the historic orbit. The completed building has two joined segments and square openings | differs: continue the main hotel mass at 26.8 m and retain the mapped notch and west connection |
| Patio pavilion | No separate mapped height | The old single- to two-storey glass deck in the 3D view is office-era. The published hotel description shows a distinct low pavilion around the open patio | differs: use a one-storey, 4.4 m volume at the inner corner of the mapped patio and keep the rest open |
| Setback rooftop bar and terrace | No hotel rooftop part. Older LoD2 bands at 26 m and 28 m over the former office | Old office has a white plant room on a black roof. The operator confirms an eighth-floor bar and usable open terrace facing the skyline | differs: reserve an inset rooftop room to 30.5 m, leaving the street edge as a terrace. Its exact plan is provisional |
| Urząd Miasta Stołecznego Warszawy at −1063, −1000 | Separate 27 × 13 m, 345 m² outline, 14.2 m tag, 17 m LoD2 roof | Lower flat-roofed block beside the office-era deck, across a visible open seam | not ours: Canaletta 2 |
| Kamienica Petyskusa at −1115, −1047 | Separate named polygon. Roof bands at 17–19 m | The curving green roof encloses the north edge of the view, with a small silver annex | not ours: occupies the northern frontage and is built as its own site |
| Kamienica Dmuszewskiego and Teatr Wielki | Separate outside the survey box | Green and grey pitched ranges behind and east of the Canaletta parcel | not ours: existing frontage and opera grounds |

## 3. Facade

Carry a taller glazed ground floor below large square rooms in pale ribbed precast surrounds. Keep slim dark bronze frames, neutral grey-green glass and the shadow under the lintel. The `kit_rhythm` from the west end of Canaletta is `[1, 1, 1, 1.1, 1.1, 1, 1, 1]`, with more transparent bays around the entrance. From Canaletta the west return has `[1, 1]` before the small jog, then `[1, -0.45, 1, 1, 1, 1, 1, 1]`. The shorter east-facing ends use `[1, 1, 1, 1]` per wing. Use `[1, 1]` on the short north return and `[1, 1, 1, 1, 1, 1]` on the longer north run. The published photos confirm the square modules and ground-floor glazing. The bay counts are estimates from published views and mapped widths. The supplied 3D faces show the predecessor office.

Use slim `kit_casements` at seven room levels and a slightly deeper `kit_curtain` or `kit_shopfront` at the base, with the café door along Canaletta. Keep the courtyard fronts simpler, with a small, transparent pavilion facing the patio. Use one facade shade line at each major change of plane and a slim dark plinth at grade.

## 4. Roof

The supplied `puro_hotel_top.png` locates the older office plot and the seam to Canaletta 2. The modern hotel has flat decks and a recessed steel rooftop enclosure. Use a warm grey membrane, a pale parapet and a wood-toned deck on the Canaletta side of the rooftop room. Its dimensions and roof plant require a current top view.

## 5. Colour and material

Use pale cream-grey precast concrete `#d7d3c5`, muted brown-grey plinth and recessed fields `#a09786` and grey-bronze frames `#55514b`. Roofs are grey `#737675` with warm grey-brown terrace decking `#928579`. Use M_STONE for the mass and parapets, M_PAVILION for the all-night lobby, and M_PANE for room windows and closing-hours glass. The letters use M_LAMP.

## 6. Ground

Keep the pavement clear along the south elevation. A low glazed ground floor fronts the street and opens to a green patio inside the notch. Place collision along the solid room-volume and pavilion feet, leaving the open part of the patio outside the building.

## 7. Night and hours

Night check: no night photo (searches yielded daytime exterior views and interior and rooftop photographs), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main entrance on Canaletta | warm white | all night | kit_lobby |
| lobby | MUND restaurant at street level by the entrance | warm amber | dusk through evening | kit_lobby with closes enabled |
| crown | setback MUND UP room facing the terrace | low warm white | dusk through evening | kit_lobby with closes enabled, positioned at terrace level |
| letters | small PIURE sign above the hotel entry | soft white | dusk to dawn | kit_edge_line strokes in M_LAMP |

By day and in rain: Low sun picks out the concrete ribs, while the south glazing reflects the sky. On a wet street the lobby and restaurant are the strongest warm reflections. Room lights stay scattered above them.

## 8. Detail level and budget

L2 triangle budget 2200. The signed massing plan estimated 1982 triangles. The Phase 2 plan allocates 2176 triangles for seven rows of lean casements, glazed street level, trim and lighting.

```sh
python3 -I tools/facade_budget.py casement:175 casement_dressed:56 shopfront:8 panes:63 shade:22 lesenes:1:37 --base=130 --budget=2200
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| hotel wings and spine | C-shaped prism, two wings with west connection | 31 × 39 m overall, main parapet 26.8 m | within the Canaletta 4 outline | M_STONE precast concrete | Frames the open patio notch |
| patio pavilion | flat prism | about 6 × 5 m, roof 4.4 m high | inner part of the court | M_STONE and M_PANE | Low volume beside the tall hotel walls |
| terrace and bar | setback prism and deck | bar top 30.5 m | roof of the Canaletta wing | M_STONE and M_PANE | Smaller rooftop volume with open terrace |
| room bays | kit_casements in square fields | seven room levels | both wings | M_PANE | Rhythm of square bronze-framed windows |
| street base | kit_shopfront and kit_lobby | one tall storey | Canaletta | M_PAVILION, M_PANE and M_STONE | Lit entrance and restaurant |
| entry sign | shared illuminated letters | one short word over entrance | Canaletta | shared sign material | Local entrance marker |
