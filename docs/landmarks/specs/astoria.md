# Astoria

## 1. Identity

The office at Przeskok 2 follows a narrow wedge from the rounded Zgoda corner to
the lower stone-framed end on Szpitalna. The western glass wraps around a small
open roof crown. White fins and deep horizontal bands carry the curved street
front into the straight Brokla elevation. Epstein designed the building for
STRABAG Real Estate. [Architect’s project photographs](https://www.epsteinglobal.com/projects/astoria-premium-offices) · [Developer’s project and evening views](https://www.strabag-real-estate.com/pl-PL/projekt/astoria-premium-offices-warszawa/)

## 2. Massing

Use the named outline, about 101 × 31 m along the local axes. The long axis runs
from (−747.4, 90.9) east-northeast along (0.9475, −0.3198). Keep the rounded
west nose and the deep southwest bulge, then narrow the plan at the inward
corner 39.1 m along the axis. The central and east roof edges remain straight.
Claim the office's block model `306124863` and the mapped shells under the
named footprint, including the café base.

3D check: refs/astoria/3dtiles/astoria_top.png 2026-12-01

The lane’s reference date is above. The local top and orbit captures were regenerated
on 2026-12-05. Survey `python3 -I tools/massing_parts.py -753,50,-647,115 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| West office body | h 37.3 m (OSM tag only), 61 corners, 31 x 44 m, 1069 m² | Tall curved street corner and bowed southwest wall. Ground plus nine office levels, flat brown-green roof | match: model the west deck at 37.3 m |
| Central office bar | h 30.7 m (OSM tag only), 25 corners, 37 x 24 m, 878 m² | Angular middle range with eight upper levels and ground. Flat planted edges around a plant deck | fixed: use 32.4 m to the deck and leave both terrace edges open |
| East office bar | h 27.4 m (OSM tag only), 26 corners, 24 x 20 m, 422 m² | Straight lower end at Szpitalna, roughly eight levels including ground. Broad green roof with a red-brown patio | fixed: use 28.2 m and keep the east terrace clear of plant |
| Administrative court across Brokla | h 20.8 m (LoD2), 25 corners, 88 x 20 m, 1410 m² | Long tan flat roof with two pale plant sheds and a lower street edge | not ours: the court across Brokla has its own LoD2 run |
| Court canopy at −741, 72 | h 9.2 m (OSM tag only), 11 corners, 21 x 2 m, 50 m² | Thin ledge below the court block on the north pavement | not ours: belongs to the court frontage |
| Court support at −733, 70 | h 7.6 m (OSM tag only), 4 corners, 2 x 1 m, 2 m² | Support along the opposite curb, below the court mass | not ours: belongs to the court frontage |
| Court support at −751, 76 | h 7.6 m (OSM tag only), 4 corners, 2 x 1 m, 2 m² | Small support at the west end of the opposite pavement | not ours: belongs to the court frontage |
| Corner café shell | h 5.9 m (OSM tag only), 37 corners, 11 x 10 m, 87 m² | A glazed foot within the rounded west nose | fixed: absorb into the continuous recessed 5.0 m ground level |
| Base support at -657, 85 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -664, 87 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -672, 90 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -680, 92 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Long ground-level shell | h 5.9 m (OSM tag only), 96 corners, 22 x 74 m, 1558 m² | Recessed glazed ground level runs under the long office frontage | fixed: join the west café base at 5.0 m |
| Base support at -688, 95 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -695, 98 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -702, 108 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -703, 100 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -708, 110 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -711, 103 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -715, 112 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -718, 105 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -724, 111 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -729, 100 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -730, 108 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -731, 94 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -733, 86 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -736, 103 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -736, 106 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -739, 97 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -741, 89 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Base support at -742, 103 | h 5.9 m (OSM tag only), 4 corners, 1 x 1 m, 1 m² | Point-sized part under the office overhang | fixed: represented within the ground-level mass |
| Open west crown | Within the 37.3 m mapped west part | Short round grey wall at the point of the curved terrace, open from above | fixed: a roughly 10 m diameter open ring to 40.2 m |
| West plant enclosure | No individual volume in the survey | Broad chamfered mechanical screen with silver equipment and a brown south-east panel, set back from the rounded western edge | fixed: put the enclosure up to 40.8 m and group equipment to 41.4 m |
| Central plant and link | No individual volumes in the survey | Rectangular grey plant enclosure at the middle-east roof and smaller link step toward the west | fixed: 34.5 m link and 35.8 m equipment enclosure |
| South red-roof court and pale end slab | Across the southeast lane, outside survey centres | Terracotta U-shaped ranges opposite the straight bar and a taller grey-roof block at the west end of that parcel | not ours: separate south parcel and court |
| North setback blocks | Over Brokla and behind the court, outside survey centres | Long mixed stone and glass buildings with flat roofs behind the lower courthouse | not ours: north side of Brokla |

## 3. Facade

Keep the wider paired fields in the curve and the shadows under the three
main horizontal breaks. The north and south runs have two kinds of glazed bay.
Use `kit_curtain` and narrow pale `kit_lesenes` for the western glass, then
barless `kit_casement` and darker sashes where the stone piers dominate the
middle and Szpitalna end. Recess the ground glass under the overhang, and use
`kit_shopfront` in the footprint of the café and the lower retail bays.
The bay group boundaries follow the three mapped massing parts.

| street face | kit_rhythm widths | treatment |
| --- | --- | --- |
| Brokla, west nose to east end | `[1.2, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]` / `[-0.6, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -0.6]` / `[1, 1, 1, 1, 1, 1]` | Tall paired panes within each tier, with a separate dark band on the high west body |
| Zgoda and Przeskok, round nose and bow | `[1.15, 1.1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 0.8]` | Wrap the dark panes and narrower pale fins through the change in direction |
| Szpitalna | `[-0.45, 1, 1, 1.25, 0.9, 1, 1, 1, -0.45]` | Straight stone-faced end with seven glazed fields and small blind ends |

The low Przeskok service return can use regular simple panes. Use darker opaque
spandrels at the paired-floor breaks and `kit_shade` over the ground glass.
The obliques provide group counts for the long runs. The eastern street view
shows the different pane widths and the recessed shop line. [Mapillary, Szpitalna](https://www.mapillary.com/app/?pKey=1194892397619119)

## 4. Roof

The north-up `astoria_top.png` shows the brown-green upper terrace around the
open west crown, an irregular west mechanical screen, the smaller middle link,
and a big rectangular mechanical screen with green strips at the centre.
Use two subdued equipment banks in the west enclosure and a lighter group in
the central enclosure. Colour the clear east terrace muted planted green, with
one broad reddish terrace pad. Keep the parapet rims small against the three
plain flat decks.

## 5. Colour and material

M_STONE on the massing. The west wall and central spandrels are slate
`#4c5861` and the east wall field is steel grey `#626a71` behind warm grey
stone fins. The accent is muted bronze
`#a5885f` at the bands, and the frames are dark graphite `#252f37`. Use pale
stone fins `#c8c4b7` and blue-grey M_PANE glazing when the facades are built.
Roof colours are dusty brown planting `#817861`, olive sedum `#748354` and
cold grey metal `#737d84`.

## 6. Ground

Keep the overhang and inset dark ground shell over the whole footprint. Use the
inset ring for collision and preserve the pavements on Brokla and the curved end.
The corner café takes a generic sign and the office entrance a recessed glass bay
along Przeskok. Match the deep dark entrance in the blue-hour street view.

## 7. Night and hours

Night check: refs/astoria/night/astoria_night_1.jpg 2021-06-20

Family: office tower, neon and letters

Profile: office_rows

The 23:12 local-time blue-hour frame shows warm light behind the east ground glass.
Use the developer's west evening gallery for the placement of the crown letters.
The complete night view’s image host denied downloads. [Local photo source](https://www.mapillary.com/app/?pKey=179742100690786) · [Developer’s gallery](https://www.strabag-real-estate.com/pl-PL/projekt/astoria-premium-offices-warszawa/)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | west round crown, facing the junction | warm white | dusk to dawn | kit_letters with M_LAMP and parody copy |
| lobby | recessed Przeskok entry and shop corner | warm neutral | dusk to dawn | kit_lobby with M_PAVILION |

By day and in rain: Late sun catches the curve and its bronze bands. Wet paving reflects the warm recessed glass below the dimmer office rows.

## 8. Detail level and budget

L2 triangle budget 3000. Pre-build estimate 2710, including 530 for massing
and a combined reserve for the ground glow and crown sign. Use turntable and
top comparison in phase 1, then facade closeups after massing approval.

```sh
python3 -I tools/facade_budget.py curtain:6:45 curtain:5:38 casement:98 panes:92 shopfront:15 shade:18 lesenes:5:12 letters:1:80 --base=530 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | inset prism | 5.0 m high | continuous under the three office ranges | M_STONE graphite | Shadowed ground-floor setback |
| west | rounded prism and open crown | 37.3 m deck, 40.2 m crown | Zgoda corner and full bow | M_STONE slate and dusty brown | Tall sweep and open round top |
| middle and east | stepped prisms | 32.4 m and 28.2 m decks | along Brokla toward Szpitalna | M_STONE grey stone and olive sedum | Lower planted terraces |
| plant | two enclosures and link | about 3.5 m over their terraces | inset west and central decks | M_STONE cold grey metal | Two equipment groups divided by planted roof |
| fronts | kit_curtain, kit_lesenes, kit_casement | ten to eight visible levels | glass west, stone east | M_PANE glass and M_STONE fins | Paired window fields change at the setbacks |
| foot and lettering | kit_shopfront, kit_lobby and kit_letters | ground glass and one crown sign | Przeskok and west roof | M_PAVILION and M_LAMP | Warm entrance and generic illuminated name |
