# Dyrekcja Wodociągów przy placu Starynkiewicza

## 1. Identity

The waterworks headquarters sits at plac Starynkiewicza 5 and Nowogrodzka,
a block north of the Filtry grounds. Its pale stone walls turn the
chamfered corner beneath a broad flat skyline. A deep dark canopy and
stone steps mark the entrance under a tall window group. The short
west return rises behind the Nowogrodzka front and the yard stays open.
[Operator's building and entrance photo](https://www.mpwik.com.pl/download.php?id=5352#page=1)

## 2. Massing

Use the named OSM outline centred at (−1961.34, 964.76) in game metres.
Preserve the chamfer, narrow courtyard bay and west return where the
plan steps up. The GUGiK run for that outline is centred at (−1966.20,
964.18), in the open yard. Include a 0.5 m half-width replacement square
at that point so both city paths remove the run. The adjoining tall
north range and the low yard ranges have separate mapped footprints and
LoD2 runs. Keep their city geometry.

3D check: refs/mpwik/3dtiles/mpwik_top.png 2026-12-01

The capture manifest dates the local files 2026-12-05. The top, orbits
and square-on faces are blurred at this block. They give street and yard
context. The heights and roof steps below use the GUGiK survey and the
visible street elevations in the Mapillary photographs. Survey command:
`python3 -I tools/massing_parts.py -2036,895,-1910,1010 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Headquarters street body and east arm at −1961, 965 | Named OSM shell, 20.8 m, 36 corners, 36 × 54 m, 1,213 m². LoD2 low roof deck is 21.25 m over the run's lowest base | Tiles blurred. Mapillary shows four office rows over an exposed basement. Allow 14.8 m for four storeys and about 6.5 m for raised base, generous entry and top wall | fixed: retain the chamfer and courtyard recess, cap the street mass with a dark flat deck at 21.25 m |
| Short west return | Same outline. LoD2 rises 2.2–2.8 m above the street deck | Tiles blurred. The westbound Nowogrodzka approach shows the pale return stepping above the long street wall | fixed: join the west return to the shell at 23.5 m with a shallow charcoal cap to 24.0 m |
| Courtyard saddle | Same outline. LoD2 shows a 22.6 m flat area around the inward elbow | Tiles blurred. The saddle sits behind the street wall in the survey | fixed: set the broad grey base of the stair head at 22.65 m |
| Stair head | Same outline. LoD2 peaks at 24.9 m over the inward elbow | Tiles blurred. The street approach shows a setback pale roof head above the parapet | fixed: add the compact upper prism at 24.9 m |
| East roof upstand | Same outline. LoD2 shows a narrow flat bench at 22.25 m along the east deck | Tiles do not resolve it. The survey places it well back from the square | fixed: add the 21 × 2.9 m grey roof strip |
| South roof upstand | Same outline. LoD2 shows a 22.25 m band and a small higher fixture behind the Nowogrodzka parapet | Tiles do not resolve it. The survey places it diagonally across the deck behind the street wall | fixed: add the low 19 × 2.8 m grey roof strip |
| Northwest apartment block at −2008, 923 | 24.1 m tag, 52 × 32 m, 1,592 m². LoD2 roofs at about 20–28 m | Separate courtyard rectangle in the survey. Mapillary shows the taller housing beyond the west return | not ours: the apartment building across the narrow yard |
| Southwest apartment wing at −2034, 996 | 24.1 m tag, 44 × 11 m, 489 m². Separate surveyed roof around 22–25 m | Tiles blur the roof. The wing sits across Nowogrodzka in the map and survey | not ours: building across the street |
| Northeast range at −1950, 918 | 20.8 m tag, 43 × 17 m, 551 m². Its survey run continues north to z 868 with roof bands around 25–27 m | Tiles blend this with the headquarters. The survey shows a separate pitched range along the square, starting at the headquarters' north wall | not ours: retain the separate north range and its city roof |
| North yard shed at −1963, 904 | 8 m OSM tag, 6 × 6 m, 35 m² | Tiles merge it into the yard. No separately resolved roof on the survey | not ours: separate yard outline |
| East yard range at −1964, 925 | 6 m tag, 51 × 11 m, 403 m². Survey roof 6–7 m | Tiles blurred. The survey shows a narrow low bar along the east edge of the court | not ours: separate yard range carried by the northern surveyed group |
| West outbuilding at −2022, 949 | 6 m tag, 27 × 11 m, 282 m². Survey roof about 8 m | Tiles blurred. The survey shows a detached grey roof beyond the headquarters' west return | not ours: separate outbuilding beyond the office wing |
| West yard range at −1984, 932 | 5 m tag, 52 × 12 m, 399 m². Survey roof about 6 m | Tiles blurred. The survey shows the second low bar running parallel to the first | not ours: separate yard range carried by the northern surveyed group |
| Small west yard structure at −2011, 967 | 5 m OSM tag, 6 × 2 m, 12 m² | Tiles and LoD2 do not resolve a separate roof | not ours: mapped outside the headquarters' footprint |

## 3. Facade

Phase 2 uses the square and Nowogrodzka approaches in the street photo
set under `refs/mpwik/photos/`. The square approach
`map_1460651644950445.jpg` shows the office rows and
`map_1283155196498662.jpg` shows the steps, canopy and lift. The
opposing Nowogrodzka view `map_311619803955675.jpg` shows the base and
window returns. The five central axes of each main straight section are visible.
Trees, perspective and parked cars obscure the ends. The two end bays
on each side are a working count to confirm in a square-on photo.

- **Nowogrodzka, west to corner**. Use `kit_rhythm([0.85, 1, 1, 1, 1, 1, -0.30, 1])`.
  Start with the stone basement to +1.8 m. Four office rows use sills
  near +2.15, +6.85, +10.70 and +14.55 m. The narrow ends and the five
  central bays sit on their respective wall planes. Break the rustication before
  the tall piers at the entrance. Carry the narrow string course above
  the tall ground openings and the shadow below the stepped roof edge.
- **Plac Starynkiewicza, corner to north**. Use
  `kit_rhythm([0.9, 1, 1, 1, 1, -0.35, 1, 1.05])`. Use the same four
  levels with white two-leaf frames and a transom (`Bars.CROSS`).
  Separate the five window axes from the short north end with a blind
  pier. Keep the upper wall broad and plain.
- **Chamfer**. Use `kit_rhythm([1, 1.25, 1])`. Three upright bays flank
  the recessed entrance and carry two rows of lean casements above.
  One five-module ribbon replaces the usual top row. Keep the broad,
  shallow upper fascia and the tall piers either side of the centre.
- **Courtyard and west return**. Use a restrained pane grid on four
  levels with up to twelve openings per level. Keep the rear stair
  head blind in this pass. No residential balconies.

## 4. Roof

The local top frame `refs/mpwik/3dtiles/mpwik_top.png` does not resolve
roof details. The GUGiK roof grid and street silhouette show a mostly
flat deck, a higher, shallow roof over the short west return, and a
set-back service head over the inward elbow. Build the west roof with
a 0.5 m rise. Add two low upstands roughly 21 × 2.9 m along the east
roof and 19 × 2.8 m one bay behind the south parapet. Place the compact
stair head in two steps above the elbow. Use warm charcoal membrane
with a slightly lighter finish on the service roofs. Exact roof
finishes and small fixtures await a sharper aerial photograph.

## 5. Colour and material

Use photographed warm grey stone `#b4b2a8` as the wall, blue-grey stone
`#676b6d` as the one accent on the base and entrance canopy, and
warm off-white `#e4e4dc` for frames. Use `#6c6a66` for the main deck
and `#747572` for the service roofs. Use shared M_STONE for the shell
and trim, and M_PANE for the office glass and the closing lobby.

## 6. Ground

The corner entrance has shallow stone steps, a broad metal canopy and
a recessed glass door. Reserve about 5 m for the steps in the middle
opening, a canopy about 8 m wide with roughly 1.8 m of cover at +5 m,
and a narrow lift recess beside the door. The civic sign reads “Woda
dla miasta” in unlit letters. The wall collision follows the named
building walls and the step nosings fit under the canopy.

## 7. Night and hours

Night check: no night photo (owner and photo archive searches yielded daylight exterior views), family default

Family: office tower

Profile: office_rows

Use neutral warm-white panes by floor at dusk and in the evening, and
leave one low cleaner band late.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed corner vestibule below the canopy | warm ivory | dusk and evening, off late | kit_lobby with closes=true |

By day and in rain: The west return and the Nowogrodzka stone pick up
the late sun. Glazing along the square reflects the cool sky. At night
the wet pavement directly under the opening picks up its warm light.

## 8. Detail level and budget

L2, triangle budget 1450. The pre-build estimate is 1316, including a
360-triangle allowance for roof masses, shell and entry and light geometry.

```sh
python3 -I tools/facade_budget.py casement_dressed:65 panes:48 ribbon:1:5 shade:6 joints:2:7 lesenes:2:3 canopy:1 --base=360 --budget=1450
```

Review Phase 1 with top and low-orbit turntable pairs. Phase 2 uses
the day, dusk, night and dead-of-night closeups.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street body | prism over simplified named ring | 36 × 54 m bounding rectangle, 21.25 m high | east arm and the two street fronts of the headquarters | M_STONE warm grey | chamfer and open yard |
| west return | raised shell with shallow roof | about 12 × 35 m, 23.5 m eave and 24.0 m top | west end along Nowogrodzka | M_STONE warm grey and charcoal | roofline step |
| stair head | stacked shallow prisms | roughly 14 × 12 m enclosure, top at 24.9 m | set back over the elbow beside the yard | M_STONE grey | low rooftop silhouette |
| roof upstands | low rectangular strips | roughly 21 × 2.9 m and 19 × 2.8 m, top at about 22.25 m | east roof and behind south parapet | M_STONE charcoal | two long raised lines on the deck |
| street windows | kit_rhythm and kit_casements Bars.CROSS | 64 dressed openings, about 1.2–1.8 m wide | square, Nowogrodzka and chamfer | pale frames and M_PANE | four tall office rows |
| upper corner glazing | kit_ribbon | five modules across about 6 m | top row of the chamfer | M_PANE and dark fascia | broad window over entrance |
| courtyard windows | kit_panes | up to 48 openings of about 1.1 × 2 m | yard and west return | M_PANE | simpler rear elevations |
| base order | kit_lesenes, kit_panes and kit_shade | low plinth with fourteen dark basement openings, seven course breaks per street run and tall piers at the entry | along both street fronts and entrance | M_STONE and M_PANE | exposed basement and rusticated first storey |
| entrance | kit_canopy, stone steps and kit_lobby | 8 × 1.8 m canopy, about 5 m steps and 3 m door glass | centre of the chamfer | M_STONE accent and scheduled warm-ivory M_PANE | recessed corner door |
