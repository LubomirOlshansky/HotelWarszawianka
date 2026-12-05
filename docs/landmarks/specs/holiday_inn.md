# Holiday Inn Warsaw City Centre

## 1. Identity

The Twarda 52 hotel takes up a small triangular plot. Its light,
vertically striped shaft ends in a rounded nose, with two tall steps back
from Sienna and a charcoal ground level. UBM describes the New York
Flatiron as the inspiration. [UBM project](https://www.ubm-development.com/projects/holiday-inn-warschau-city-center/)

## 2. Massing

3D check: refs/holiday_inn/3dtiles/holiday_inn_top.png 2026-12-05

Use the named hotel outline centred at (−2017, 488). Align the main
western wall along (0.361, 0.933), starting at (−2033.2, 477.4).
The two north setbacks are at 30.7 and 47.2 m and the south nose
stays rounded above the dark base.
Survey: `python3 -I tools/massing_parts.py -2085,420,-1945,560 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Hotel ownership outline | Named 27-point ring, 33 × 42 m envelope | One isolated triangular hotel plot | match: use this ring for replacement |
| Main shaft at −2015, 493 | 20 corners, 305 m², h 57.1 m | About 16 upper hotel levels using a compact average near 3.2 m, over the charcoal ground floor. The front stays vertical, the back steps | match: top deck at 57.1 m |
| Rounded nose at −2018, 504 | 17 corners, 71 m², h 57.1 m, starts at 6.6 m | Continuous convex tip all the way to the roof. The frontage under it sits back | match: keep the curved end on all three tiers over a recessed base |
| Rear west shoulder at −2023, 479 | 5 corners, 51 m², h 47.2 m | White north-west terrace below the top block | match: second step to 47.2 m |
| Rear east shoulder at −2006, 478 | 5 corners, 32 m², h 47.2 m | Small matching wedge at the opposite corner of the second step | match: keep its wedge in the middle tier |
| Edge at −2031, 482 | 4 corners, 5 m², h 47.2 m | Thin return of middle tier along the west flank | fixed: join it to the middle tier |
| First rear band at −2024, 475 | 5 corners, 50 m², h 30.7 m | First of two exposed north deck bands | match: preserve the 30.7 m terrace |
| First east shoulder at −2012, 476 | 6 corners, 17 m², h 30.7 m | Smaller ledge across the central notch | match: preserve the east fragment of the lower tier |
| First west edge at −2032, 479 | 4 corners, 5 m², h 30.7 m | Tiny outer return of the first step | fixed: join it to that tier |
| Rear core at −2016, 474 | 6 corners, 19 m², h 10.9 m | Low stair/service projection in the north notch | match: keep the small lower projection |
| Rear part at −2020, 470 | 8 corners, 27 m², h 4.3 m | Low grey service box facing the gap to Sienna Center | match: one-storey service box |
| Mechanical core at −2015, 485 | 15 corners, 177 m², h 60.4 m | Central grey plant room above the flat roof, with two fan banks to the east and a long silver run to the west | fixed: split the plant into its main ridge and smaller units |
| Sienna Center at −2014, 420 | 11 corners, h 27.4 m, LoD2 bands 28–34 m | Broad and separate office directly north | not ours: existing Sienna Center site across the service gap |
| Krongold tenement at −1997, 555 | 10 corners, h 20.8 m, LoD2 roof 23–27 m | Historic corner south of the hotel | not ours: existing Krongold site across the road |
| Housing at −2069, 530 | 31 corners, h 40.6 m, LoD2 roof 37–39 m | Flat-topped apartment slab west of Żelazna | not ours: apartment slab across the street |
| Low part at −2053, 539 | 11 corners, h 4.3 m | Low part at the foot of the west slab | not ours: apartment grounds |
| Low part at −2059, 546 | 6 corners, h 4.3 m, LoD2 roof about 5 m | Low west-side service structure | not ours: west of the road |
| Low part at −2069, 552 | 10 corners, h 4.3 m, LoD2 roof about 5 m | Separate roof beyond the west corner of the junction | not ours: west-side grounds |
| Low part at −1950, 546 | 4 corners, h 4.3 m | Small structure by the far side of the junction | not ours: south-east neighbour |

## 3. Facade

The Żelazna and Twarda faces have offset ribbons of narrow, dark room
slots in broad pale metal fields. Count each run from the rounded nose.
Use `kit_rhythm` of `[0.75,1,1.1,1,1,1.12,1,1.1,1.3]` on Żelazna
and `[0.75,1,1,1.08,0.95,1.1,1.1,1.15,1.05]` on Twarda. The nose
itself has three narrow slot axes turned along the arc. At the two
north setbacks, shorten the pattern from the rear end by one bay
each. The north wall has broad blind panels and narrow paired slots
around the steps, `[-2,0.7,-2,0.7,-2]`. Start the slots above a charcoal
plinth, with larger glazed fields at the Twarda lobby and darker
service wall by Sienna. Use lean frame and shade for selected lower
street slots, and simple grouped panes on the upper shaft.

## 4. Roof

The top view shows a blade-like grey membrane along the rounded nose.
Set a grey raised central room back from the parapet, with a long
silver service strip on the Żelazna side, two square fan groups
toward Twarda and a blue-grey equipment cover near the broad end.
The two northern terraces have dark flat caps.

## 5. Colour and material

Use a cool warm-white wall `#dce0e0`, graphite plinth accent `#4d5051`
and dark blue-grey window frames `#23303b`. The roof is slate
`#555a60`, with paler grey machinery. Use M_STONE, M_PANE and
M_PAVILION. Keep the graphic contrast between the bands and the slots.

## 6. Ground

Keep the recessed lobby on Twarda and the tight pedestrian edge around
the pointed end. Put collision on the dark base, with the open pavement
between the hotel and Sienna Center clear. Signage uses the parody name
VISTULA STOP.

## 7. Night and hours

Night check: no night photo (published night views are visible in search but the image hosts block local download), family default

Family: neon and letters, screens and shop glass

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Twarda entrance and return under the tower | warm neutral | dusk to dawn | kit_lobby |
| letters | upper Twarda corner and entrance fascia | green-cyan | dusk to dawn | kit_letters with M_LAMP |
| aviation | above mechanical plant | steady red | dusk to dawn | kit_aviation |

By day and in rain: Angled sun picks up the pale Twarda fins. Wet paving catches the green-cyan lettering and warm ground-floor glass. [Published night view](https://eurobuildcee.com/en/news/23402-holiday-inn-warsaw-city-centre-opens)

## 8. Detail level and budget

L2 triangle budget 2450. Pre-build estimate 2166, including two aviation
points in the 514-triangle base and light allowance. Check the north
steps on the turntable and the shaft and lobby on the later facade sheet.

```sh
python3 -I tools/facade_budget.py casement:182 panes:142 shade:18 shopfront:12 letters:2:30 --base=514 --budget=2450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| base | inset wedge | 6.6 m high | street plinth | M_STONE graphite | dark base under the pale shaft |
| shaft | tapered prisms with rounded tip | 57.1 m shaft, setbacks at 30.7 and 47.2 m | entire plot | M_STONE light grey | flatiron outline |
| service | two stepped boxes | 4.3 m and 10.9 m | Sienna recess | M_STONE graphite | ground-level service silhouette |
| roof | flat decks and plant | 60.4 m to plant enclosure | crown and north ledges | M_STONE slate and silver | busy rooftop, grey terraces |
| slots | dark narrow room openings | three stacked runs | long fronts and rounded tip | M_PANE | phase 2 offset window bands |
| lighting | lobby glass, letters and two lamps | ground and roof | Twarda and crown | M_PAVILION and M_LAMP | phase 2 night silhouette |
