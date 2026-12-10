# Prima Court

## 1. Identity

WADECO's 1997 office at Nowogrodzka 68 has a pale stone frame around blue-green
office glazing, projecting upper bays over a recessed entrance and a narrow
curved return at the rear. The developer records eight floors above the street.
[Von der Heyden Group](https://vonderheydengroup.com/projects/prima-court/)

## 2. Massing

3D check: refs/prima_court/3dtiles/prima_court_top.png 2026-12-01

The supplied and retried 2026-12-04 top and orbit images resolve to coarse
triangles at this address. The model uses the 3D GUGiK roof levels and July
2025 Mapillary street photos. The flat roof tones and exact deck boundaries
remain provisional. The plan origin at the west end of the street face is
(−1804.3, 924.6). The long axis runs east-northeast along (0.936, −0.351).

Survey: `python3 -I tools/massing_parts.py -1830,865,-1745,945 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main Prima Court body | Named 21-corner outline at −1793, 905, 35 × 21 m, 597 m², tag 24.1 m. GUGiK lower deck at 26 m over 335 m² | Tiles coarse. Street photos show a recessed ground floor below projecting office floors. Eight levels at 3.7 m give 29.6 m at the high part | fixed: recessed ground level to 4.1 m, stepped flat shaft to 26.2 m |
| Central upper deck | Same outline, 29 m GUGiK band over 204 m² near −1791, 913 | Tiles coarse. GUGiK shows a higher central section extending to the street plane, with clear shoulders either side | fixed: central top to 29.5 m and lower flanking shoulders |
| Low curved rear end | Same outline, 13 m GUGiK band over 57 m² near −1785, 897 | Tiles coarse. Map and GUGiK agree that the curved tip is lower than the main shaft | fixed: retain the bowed corner and its 13.3 m flat top |
| Part at −1777, 885 | 8 corners, h 14.2 m, 133 m², GUGiK about 14 m | Tiles coarse. Different map outline and GUGiK run at the north seam | not ours: separate rear building |
| Part at −1771, 878 | 5 corners, h 6 m, 58 m², GUGiK about 5 m | Tiles coarse. A low service roof continues the separate rear group | not ours: rear service structure |
| Part at −1756, 932 | 4 corners, h 5 m, 114 m², GUGiK about 3 m | Tiles coarse. Narrow garage across the street | not ours: far side of Nowogrodzka |
| Part at −1777, 941 | 4 corners, h 5 m, 178 m², GUGiK about 5 m | Tiles coarse. Second longer garage across the street | not ours: far side of Nowogrodzka |
| Buildings west and north of the office | Adjacent LoD2 at −1839, 922 and separate Rostkowski landmark farther north | Mapillary shows the older stone façade directly west and distinct blind returns deeper in the block | not ours: keep the older block and Rostkowski site |

## 3. Facade

The Nowogrodzka photos show a tall glazed entry recess below alternating
pale stone piers and long green window groups. Along the street use a
`kit_rhythm` of `[1, 1.1, 1.1, -0.45, 1.6, 1.6, -0.45, 1.05, 1.05]`
west to east. The wide central bays take tighter teal mullions, using
`kit_curtain` above the entrance. The stepped side planes take
`kit_ribbon` with pale spandrels and dark frames. The tallest middle
section carries the eighth row. Allow a provisional east return grouping
`[-0.6, 1.15, 1.15, 1.15, -0.45, 1.1, 1.1]` where the angles and trees
obscure the joins. Use sparse panes and flat sections of service wall on the
rear. Confirm the east return count when the face captures resolve.

## 4. Roof

The GUGiK survey gives a broad lower flat deck, a central flat upper crown
flush with part of the street plane and an independently capped low rear
bow. Use medium cool grey membrane on the deck, slightly lighter at the
crown and lower wing. The top capture supplies no readable plant or
skylight count. Leave these off pending a clearer aerial.

## 5. Colour and material

Use light grey limestone wall `#b8b7ad`, muted green-blue glazing accent
`#4d777b` and charcoal aluminium frames `#303c40`. The roof is medium
cool grey `#666d71`. Stone and membrane use M_STONE and office glass
uses M_PANE. The entrance uses M_PAVILION.

## 6. Ground

Pull the ground plane back about 0.7 m at the street for the sheltered
entry. Preserve the vehicle recess at the east end and keep the pavement
clear. The illuminated oval sign becomes an original fictional
`PRIMO BIURA` sign using the shared lettering kit.

## 7. Night and hours

Night check: no night photo (available name and address results show the office in daylight), family default

Family: office tower, neon and letters

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazed recess on Nowogrodzka | warm neutral | dusk to dawn | kit_lobby |
| letters | street entry, above the doors | pale gold | dusk to dawn | shared neon letters |
| edges | narrow light band inside the entrance soffit | warm white | dusk to dawn | kit_edge_line with M_LAMP |

By day and in rain: The southwest-facing stone warms late in the day and the green glass reflects the trees. In rain the vestibule and warm letters reflect immediately below the recess.

## 8. Detail level and budget

L2 triangle budget 1375. Before build, the estimated facade and massing total
is 1232 including canopy, shade and signage. Check top and orbit views
before the facade, then the four driving views at the prescribed hours.

```sh
python3 -I tools/facade_budget.py curtain:8:18 ribbon:15:12 panes:36 canopy:2 shade:12 letters:1:52 --base=280 --budget=1375
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | stepped polygonal body | 35.3 m street axis, decks to 26.2 m | Nowogrodzka | M_STONE grey limestone | Set-back ground behind projecting office floor |
| crown | offset flat prism | about 205 m², to 29.5 m | centre of main deck | M_STONE cool grey | Eighth floor and lower side shoulders |
| bow | faceted low prism | 13.3 m high | north end | M_STONE limestone and grey lid | Curved return against the service yard |
| office | kit_curtain and kit_ribbon | seven to eight levels | both street-facing returns | M_PANE, M_STONE dark frames | Green-blue glass |
| lobby | kit_lobby, kit_canopy and lettering | one entrance level | recessed street bay | M_PAVILION and M_LAMP | Golden oval entry sign |
