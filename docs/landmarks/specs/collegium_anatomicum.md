# Collegium Anatomicum and Forensic Medicine

## 1. Identity

The medical campus at Chałubińskiego 5 and Oczki 1 has two distinct
buildings across Oczki. Collegium Anatomicum presents a long ochre-beige
L with a bevelled street corner. Forensic Medicine has a lower cream
neoclassical facade, a raised central entrance and a rear hall behind two
service courts. WUM names both institutions and attributes the 1929
forensic building to Tadeusz Zieliński. [Campus directory](https://bip.wum.edu.pl/attachments/5064/download#page=58), [WUM building history](https://teatranatomiczny.wum.edu.pl/anatomia-na-wum/medycyna-sadowa/)

## 2. Massing

3D check: refs/collegium_anatomicum/3dtiles/collegium_anatomicum_top.png 2026-12-01

The 2026-12-05 captures reproduce the coarse tile reported in queue 34.
The individual roof planes and courts come from the GUGiK survey. The
street photos supply visible levels, colour, entrances and street edges.
Keep Oczki clear between the two separate replacement polygons.

Survey: `python3 -I tools/massing_parts.py -1575,930,-1408,1100 --heights`.
The Collegium frame starts at (−1492.7, 1028.1) along (0.937, −0.349).
The two main teaching ranges run about 83 m and 72 m, with three main
window rows over a raised plinth. Use 18.9 m at the high cornice and
20.4 m on the shallow ridges. Forensic Medicine has two tall academic
rows over a low plinth, a 10.5–11.5 m street roof and a tall rear
assembly ridge near 18.5 m.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at -1452, 1044 | h 24.1 m (LoD2), 7 corners, 51 x 27 m, 896 m2 | Masonry L across the street and east of the forensic building. | not ours: independent neighbour across the junction |
| part at -1409, 1033 | h 20.8 m (LoD2), 7 corners, 29 x 24 m, 527 m2 | Separate higher masonry corner in the local block. | not ours: separate east corner |
| Collegium Anatomicum at -1449, 985 | h 14.2 m (LoD2), 56 corners, 83 x 72 m, 2816 m2 | Beige two-wing school with a bevel at the street corner. Three main visible rows above the plinth and tall cornice. GUGiK supports a 19 m eave and 20 m shallow ridge. | fixed: retain both shallow hips and the chamfered junction |
| Dom Medyków at -1558, 1081 | h 14.2 m (LoD2), 15 corners, 36 x 14 m, 484 m2 | Independent shorter building to the west. | not ours: Dom Medyków |
| part at -1559, 1039 | h 14.2 m (LoD2), 14 corners, 30 x 17 m, 498 m2 | Higher range against the west side of the WUM offices. | not ours: the west range outside both named plans |
| Katedra i Zakład Medycyny Sądowej at -1509, 1067 | h 10.9 m (LoD2), 52 corners, 47 x 47 m, 1609 m2 | Two-storey pale frontage with raised central portico. GUGiK resolves lower side passages and two open inner courts. | fixed: split into the main range, courtyard wings and taller hall |
| Kancelaria WUM at -1538, 1026 | h 7.6 m (LoD2), 12 corners, 44 x 28 m, 1067 m2 | Low gold-toned building at the west end of the street photo. | not ours: Kancelaria WUM has its own model |
| part at -1505, 994 | h 7.6 m (LoD2), 6 corners, 12 x 4 m, 51 m2 | Small structure in the campus yard. Tile detail is missing. | not ours: separate yard part |
| part at -1508, 999 | h 7.6 m (LoD2), 9 corners, 27 x 7 m, 185 m2 | Detached short yard range. Tile detail is missing. | not ours: separated by the yard |
| part at -1463, 1096 | h 6.0 m (OSM tag only), 7 corners, 13 x 13 m, 94 m2 | Small structure east of the forensic grounds. Tile detail is missing. | not ours: separate east yard outline |
| part at -1574, 1004 | h 5.0 m (OSM tag only), 4 corners, 8 x 4 m, 34 m2 | Small west-side structure. Tile detail is missing. | not ours: across the campus lane |
| part at -1420, 1099 | h 4.3 m (OSM tag only), 4 corners, 54 x 31 m, 1656 m2 | Open block interior with near-ground LoD2 coverage. | not ours: outside both school footprints |
| part at -1435, 1070 | h 4.3 m (LoD2), 5 corners, 36 x 15 m, 521 m2 | Low deck outside the east edge of the forensic grounds. | not ours: across the lane |
| part at -1490, 937 | h 4.3 m (OSM tag only), 8 corners, 26 x 9 m, 234 m2 | Short separate northwest hospital yard outline. Tile detail is missing. | not ours: across the hospital yard |
| part at -1496, 988 | h 4.3 m (LoD2), 4 corners, 9 x 6 m, 55 m2 | Small detached hospital yard roof. | not ours: west of the school wing |
| part at -1514, 1006 | h 4.3 m (LoD2), 5 corners, 14 x 3 m, 43 m2 | Near-ground yard part west of Collegium. | not ours: outside the institutional outline |
| part at -1534, 972 | h 4.0 m (LoD2), 11 corners, 26 x 10 m, 253 m2 | Separate small flat-roof range inside the hospital yard. | not ours: independent yard range |
| part at -1524, 995 | h 2.5 m (OSM tag only), 4 corners, 3 x 1 m, 4 m2 | Small yard fixture. Tile detail is missing. | not ours: northwest of the school wing |
| Collegium north head | Part of the 56-point outline, with local roof heights to 24.5 m. | A short raised head with shallow grey hips in GUGiK. The tile roof is blurred. | fixed: distinguish the higher northern head from the long street wing |
| Collegium courtyard return | Inside the 56-point outline and behind the north range. | Stepped wings turn into the hospital grounds. GUGiK shows a lower roof at the inner corner and the higher short back wall. | fixed: retain the two bends with a low-pitched continuous roof |
| Forensic side and rear ranges | Low 7 and 11 m roof bands in the forensic outline. | The street photo shows the lower outer wings. GUGiK shows grey shallow hips round two inner voids. | fixed: keep the two courts open between the low wings and the hall axis |
| Forensic hall and connector | Local 14 and 17 m roof bands, with a peak near 18.7 m. | The tall rear ridge appears in the GUGiK roof survey behind the lower street frontage. | fixed: link the rear hall on the centre axis, hipped roof to 18.5 m |

## 3. Facade

The Collegium occupies two streets. On Chałubińskiego, follow the grouped
rhythm `[1, 1, 1, 1, 1, 1.25, -0.6, 1, 1, 1, 1, 1, 1, 1.25]` across
the two straight fields. At the bevel set a shorter wide group. On Oczki
use `[1, 1, 1, 1, 1.25, 1, 1, -0.5, 1, 1, 1.25, 1, 1, 1, 1]`.
Use taller mullioned first-floor sashes, smaller top sashes and a dark
slit at the raised ground line. The modern additions inside the hospital
grounds have simpler casements.

On the forensic street front use
`[1, 1, 1, 1.15, -0.5, 1.6, 1.6, 1.6, -0.5, 1.15, 1, 1, 1]`.
The projecting entrance marks the middle of the cream facade. Use tall
dressed casements within the pilaster fields. The west return steps down
to the lower vestibule. The two street rhythms use the visible groupings
in oblique photographs. Individual sash counts inside the shallow bevel
remain approximate. [Forensic entrance](https://www.mapillary.com/app/?pKey=479648376816795), [Collegium avenue](https://www.mapillary.com/app/?pKey=799995864747876)

## 4. Roof

The GUGiK roof survey shows zinc-grey shallow hips over the Collegium
ranges, a separate chamfered corner cap, and a higher short north head
rising to roughly 24 m. The forensic street roof is grey with a central
raised upper deck. Follow the lower side hips, open courts and pitched
rear hall on the axis. Set a handful of low grey chimneys and housings along
the visible high lines. Roof finishes and equipment counts are provisional
with the coarse 3D Tiles top.

## 5. Colour and material

Collegium wall is ochre beige `#b5aa93`. Forensic wall is warm cream
`#d5cbb8`. Accent is grey limestone `#8d8170`. Collegium's upper sash
frames are off-white `#e1ddd0` and the forensic frames and the
Collegium's basement grilles are dark brown-grey `#47443e`. Both have
muted blue-grey glazing. Roofs are zinc and grey-brown
`#64686a` and `#6a6661`. Walls use M_STONE and the windows use M_PANE.

## 6. Ground

The Collegium entrance follows the avenue wall and raised ground line.
Forensic doors sit behind the middle portico on Oczki. Keep both
pavements and the gap to Dom Medyków clear. Collide along each solid
building perimeter and keep the small courts open from above.

## 7. Night and hours

Night check: refs/collegium_anatomicum/night/collegium_anatomicum_night_1.jpg 2020-01-18

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | forensic central vestibule on Oczki | warm white | dusk to late evening | kit_lobby |
| lobby | Collegium avenue doorway | muted warm white | dusk to late evening | kit_lobby |

By day and in rain: Low sunlight warms the Collegium avenue wall. The night view shows dark upper windows and modest spill from street lamps. Wet paving catches that light and a narrow warm trace at the two doors.

The photograph shows the Collegium avenue front. The forensic vestibule is
a low-intensity design choice for the unphotographed side.

## 8. Detail level and budget

L2 triangle budget 3000. The combined estimate is 2678 with the campus
shape and roof allowance. Review the two volumes together and check the
street and court directions independently before the facade sheet.

```sh
python3 -I tools/facade_budget.py casement_dressed:115 tenement_window:24 panes:85 lesenes:1:16 shade:22 gateway:3 chimney:8 --base=440 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| collegiate wings | L plan and shallow hips | 83 × 72 m envelope | north of Oczki | M_STONE ochre and zinc | Chamfered corner and long cornice |
| north head | raised hipped returns | ridge about 24 m | end of the avenue wing | M_STONE | Raised inner roof |
| forensic frontage | low institutional range | 46 × 13 m | south of Oczki | M_STONE cream | Central portico mass between shorter ranges |
| forensic courts | side links and rear wings | 7–12 m high | behind the frontage | M_STONE cream and grey | Two kept-open court voids |
| forensic hall | rear grey hip and central link | ridge 18.5 m | centre axis | M_STONE zinc | High rear mass behind the entry |
