# Komuna Warszawa

## 1. Identity

Emilii Plater 31, the northern of two former schools by Jerzy Baumiller and Jan
Zdanowicz, became a theatre in 2020. Look for two offset red-brick classroom
wings, long pale window bands, a narrow crosspiece and the low hall beside the
open court. The smaller school at No. 29 belongs to the same ensemble.
[Warsaw Architecture Award](https://www.nagroda-architektoniczna.pl/winners/kwartal-spoleczno-kulturalny-emilii-plater-29-31/)
and [heritage listing](https://bip.mwkz.pl/uploads/images/obwieszczenia/2026/5/26/Warszawa_ukad_urbanistyczny_E._Plater_decyzja.pdf#page=8).

## 2. Massing

Use the named outline centred near (−1279, 787), plus the two attached west
outlines. Local u runs east-northeast along (0.946, −0.326). Local v is south
of that axis. Keep the two open recesses between the offset wings.

3D check: refs/komuna_warszawa/3dtiles/komuna_warszawa_top.png 2026-12-01

The supplied and refreshed 2026-12-04 Tiles views have a missing tile over
both schools. Dimensions are provisional from the survey and the elevated
daylight photo. Map survey `python3 -I tools/massing_parts.py -1338,728,-1212,846 --heights`.
The [elevated view from Nowogrodzka](https://fotopolska.eu/1798412,foto.html)
shows three exposed bands on the northern classroom wing, including the
lower level. Three exposed levels at about 3.7 m plus the base and roof
edge put the eave near 12.6 m, consistent with the LoD2 height bands.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 31 north classroom range at −1276, 787 | Part of named 29-corner, 874 m² outline, h 10.9 m, LoD2 deck about 13 m | Tiles obscured. Daylight photo shows three visible bands, brick end, a narrow full-height end recess and a shallow grey lid | fixed: 17.7 × 18.6 m north wing at 12.6 m eave and 13.8 m ridge |
| No. 31 south classroom range | Same outline, 19 × 18 m wing | Tiles obscured. Photos across the tennis court and the terrain survey show the other offset wing with matching window bands and a low roof | fixed: south wing offsets east, with a 12.6 m eave and 13.9 m ridge |
| Classroom connector | Same outline, about 5.4 m deep. LoD2 deck is flat at about 13 m | Tiles obscured. The daylight view shows a continuous band back from the courtyard and the LoD2 grid leaves two open angles | match: narrow section between the wings, level dark roof at 12.6 m |
| East entry projection | Small jog in the named outline, about 1.6 × 4.9 m | Tiles obscured. The LoD2 height drops at the nose of the projection | fixed: small lower block at 5.4 m |
| Low west link at −1301, 793 | 52 m², 4 corners, h 4.3 m, LoD2 mesh near 4 m above the local foot | Tiles obscured. The elevated photo shows a low link by the hall | fixed: one storey with a flat dark cap at 4.4 m |
| Former gym west of No. 31 at −1305, 804 | 262 m², 5 corners, h 4.3 m, LoD2 plane about 7° | Tiles obscured. Daylight photo shows a brick hall and shallow grey roof, below the main classroom eaves, with a high window strip | fixed: 23 × 12 m hall, grey mono-pitch from 6.0 m to 7.4 m |
| Emilii Plater 29 at −1263, 833 | 872 m², h 10.9 m, LoD2 about 14 m | Tiles obscured. Survey and courtyard photo indicate the independent twin school south of the open space | not ours: the southern twin stays the city's existing building |
| Part at −1267, 845 | 162 m², h 4.3 m, varied LoD2 heights | Tiles obscured. Low volumes beside the southern school, with survey overlap at its edge | not ours: south school yard structure |
| Part at −1285, 839 | 54 m², h 4.3 m, LoD2 about 5 m | Tiles obscured. Low block beside the southern school | not ours: annex for the southern school |
| Part at −1294, 742 | 31 m², h 3.0 m, OSM only | Its position is north of the classroom roofs. Images give no reliable above-ground height | not ours: separate small north boundary structure |
| Towers and eastern street frontage outside the survey | Centrum LIM and Chałubińskiego 8 have landmark entries. Roma Office Center has its own outline | Office and hotel towers frame the low school. Trees and the red court lie between the school and the buildings east of Emilii Plater | not ours: skyline sites, street frontage and sports court |

## 3. Facade

Use pale classroom window ribbons between red-brick end walls. In the
Nowogrodzka photo the long visible range reads as a wide bank, a slim pier
and another bank. Set its `kit_rhythm` to `[-1, 2, 2, 2, -0.5, 2, 2, 1]`,
grouping the white casements into banks with three visible horizontal bands.
On the short mural end, use two pairs of plain poster panels on the brick
fields and one recessed stair axis `[-0.6, 0.55, -0.6]`. The poster
panels use abstract colours from the street photograph. At the Emilii
Plater entrance use two wide banks, a short blind break, then a wide and
a narrow bank, `[2, 2, -0.4, 2, 1]`. Use grouped ribbons with low transoms
at the top storey and half-height transoms below, light horizontal shade
bands, and a small glazed entry under its canopy. The gym has four high
banks in a `[2, 2, -0.5, 2, 2]` rhythm,
one occupied level and a blind brick end. Plain courtyard panes continue
the classroom rows. Foliage obscures some end bays in the source photos.

## 4. Roof

The top PNG is obscured by the missing tile. The 1 m GUGiK height grid
and the oblique photograph show dark grey shallow roofs with pale edges.
The two classroom roofs pitch across their short axes, the crosspiece roof
is level, and the gym roof falls toward Nowogrodzka. Preserve the open
courtyard edges. Roof equipment counts are unconfirmed.

## 5. Colour and material

Use brick wall `#9d7060`, concrete accent `#c2bdb0`, warm white frames
`#e8e8dd` and cool grey glass `#6c7881`. Use a charcoal membrane
`#55585a` on the classroom roofs and grey-brown `#67635f` on the hall.
Use M_STONE for the solid surfaces, M_PANE for the classroom and scheduled
foyer glass, and M_LAMP for the garden letters.

## 6. Ground

The approach enters through the fenced garden from Emilii Plater. Keep the
walk to the recessed door clear and keep the open court at grade. Solid
collision follows the modeled walls. Use fictional venue lettering
`SCENA 31` in the garden rather than reproducing the existing artwork.

## 7. Night and hours

Night check: refs/komuna_warszawa/night/komuna_warszawa_night_1.jpg 2026-12-04

Family: neon and letters, screens and shop glass

Profile: public_dark

The Czech Centres dusk photo shows the red-orange garden neon above the
boundary wall. The theatre's catalogue also shows it against dark trees.
Use its red light for the fictional sign. The photograph does not establish
the foyer or stairwell hours, so those follow the public-building profile.
[Czech Centres photo](https://s3.eu-central-1.amazonaws.com/czechcentres.cz/statamic/downloads/newsletter_czech-centres_czpres.pdf#page=27)
and [theatre catalogue](https://komuna.warszawa.pl/wp-content/uploads/2025/04/KW_Wszystko-co-sie-moze-jeszcze-zdarzyc.pdf#page=67).

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | garden inside the Nowogrodzka and Emilii Plater corner, facing the pavement | warm red | all night | merged M_LAMP neon letters |
| lobby | recessed venue door reached from Emilii Plater | warm cream | dusk to 01:00 | kit_lobby |
| stairwells | narrow stair slot between brick fields | muted warm white | event evening, quiet late | kit_stair_strip with public_dark |

By day and in rain: Late sun reaches the brick returns and the white classroom strips. Wet entrance paving catches the lobby glow, with a red highlight near the street corner.

## 8. Detail level and budget

L2 triangle budget 1400, from 1272 planned triangles. Review the signed walls and roofs from the top and both oblique rings.
Review the facades at driving zoom by day, at dusk, in the evening and
after 01:00.

```sh
python3 -I tools/facade_budget.py casement_dressed:46 panes:56 ribbon:3:5 canopy:2 shopfront:2 lesenes:1:14 shade:16 letters:1:54 --base=350 --budget=1400
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| classroom_wings | stepped continuous prism with shallow roof ranges | 41 × 43 m envelope, 12.6 m eave | staggered about the connector | M_STONE brick and grey membrane | offset classroom wings and open courtyards |
| west_link | low flat prism | 6 × 9 m, 4.4 m tall | beside the north wing | M_STONE brick and membrane | low link to hall |
| hall | stubby volume with a single sloped roof plane | 23 × 12 m, 7.4 m high | west wing beyond the court | M_STONE brick and membrane | former gym volume |
| window_bands | grouped casements and ribbons | three rows on the exposed north wing | street and garden faces | M_STONE concrete and M_PANE | classroom strip windows and mural-end stair slot |
| entrance | recessed glass and canopy | about 3 m wide | end of access path from Emilii Plater | M_STONE and M_PAVILION | theatre foyer |
| sign | compact red lettering | about five metres across including the rail | inside the street corner | M_LAMP | fictional venue marker |
