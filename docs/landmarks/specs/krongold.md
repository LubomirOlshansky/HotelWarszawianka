# Kamienica Wolfa Krongolda

## 1. Identity

The restored rental house at Złota 83 turns the Żelazna junction with a
chamfered corner, a raised 1899 attic and a long dark pitched roof.
Cream plaster, deep window surrounds and stacked iron balconies mark
the historic fronts. The current building combines the historic
ranges, a covered court and a contemporary flat-roof end.
[Fundacja Warszawa 1939](https://www.warszawa1939.pl/obiekt/zelazna-zlota)
[AFI Poland opening](https://pl.linkedin.com/posts/afi-europe-poland_afihome-afieurope-z%C5%82ota83-activity-7064160031528603649-lOGq)

## 2. Massing

3D check: refs/krongold/3dtiles/krongold_top.png 2026-12-01

The local retry was captured on 2026-12-03. The top resolves the northern
roof and terrace. The southern half is coarse, so the rear geometry
uses the GUGiK roof plan and the renovation account and needs a sharper
capture. Orbits 135°, 180° and 225° resolve the pitched street range,
the corner and the modern setback. Dimensions use the named footprint
and `python3 -I tools/massing_parts.py -2040,515,-1947,607 --heights`.
The LoD2 run at (−1991.71, 560.71) and the OSM vertex mean at
(−1997.32, 554.68) both lie in the named outline.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named historic shell | 10 corners, 43 × 36 m, 1478 m², h 20.8 m. GUGiK reaches 27.9 m on this run | Ground plus five upper rows. Roof ranges turn at the chamfer, beside a modern flat-roof end | fixed: build within the named perimeter with separate pitched and flat volumes |
| Złota/Twarda range | North leg of the named shell | Long dark street slope is visible in the top and the 180° orbit | fixed: 21 m eave and 26 m main ridge |
| Żelazna range | West leg of the named shell | Roof turns at the corner. The tile boundary interrupts its southern length | fixed: 21 m eave and a 25.6 m dark hip |
| Chamfer attic | Part of the named shell | Taller skyline crest at the street junction rises above the cornice and the adjacent ridge | fixed: a stepped stone attic reaching 27 m on the chamfer |
| Modern end | Part of the same named shell at the short end of the north range | Light end wall and level terrace | fixed: flat end at 22 m |
| Modern roof room | Rooftop volume within the named shell | An inset light upper room with a flat cap and a small overrun rises behind the terrace | fixed: roof room to 25.4 m with a small overrun |
| Court cover | The baked OSM ring fills the court. GUGiK shows an inner gap | North edge of the inner roof is visible. The renovation account identifies the glazed courtyard cover | fixed: retain the court well above a recessed cool-grey cover |
| Rear range | South leg of the named shell. GUGiK shows a lower inner roof band | The southern range falls in the coarse section of the capture | fixed: use a 23.8 m rear ridge based on the GUGiK roof |
| Long eastern part at −1965, 570 | 13 corners, 531 m², h 27.4 m, LoD2 roofs 26–28 m | Separate elongated range past the end of the terrace on the top and oblique views | not ours: the separate east-side LoD2 run at −1968.72, 565.03 |
| South part at −1980, 597 | 7 corners, 857 m², h 20.8 m, several low LoD2 bands at 8–13 m | Coarse tiles obscure the low roofs behind the house | not ours: mapped and GUGiK runs sit south of the named property |
| Southwest block at −2023, 605 | 19 corners, 343 m², h 20.8 m, roof about 23 m | Opposite frontage beyond Żelazna | not ours: across the street and outside the replacement outline |
| Northeast part at −1950, 546 | 4 corners, 36 m², h 4.3 m, OSM only | Low ground-level structure beyond the long eastern block | not ours: separate small footprint |
| Southwest part at −2036, 595 | 4 corners, 12 m², h 4.3 m | Small ground structure across Żelazna, indistinct in the orbits | not ours: detached structure on the opposite pavement |

## 3. Facade

Use Mapillary frames 432724008941182, 3187321448264381 and
1007465009934431 in `refs/krongold/photos/`. Złota/Twarda has ten
historic axes grouped around the wide gate and the fuller end bays
`[1, 1, 1, 1.25, 1, 1, 1.2, 1, 1, 1]`. The chamfer uses
`[1, 1.25, 1]` around the central opening. On Żelazna use the nine
visible historic axes `[1, 1, 1.2, 1, 1, 1.25, 1, 1, 1]`.
The contemporary end has a single north-facing field between blind
piers `[-1.2, 1, -0.38]` and four grouped fields on the east face
`[-0.65, 1, 1.25, 1.25, 1.4, -0.55]`. The court and back use
small plain panes.

Set five upper rows above the stone shop base. Use ivory casements
on the simpler floors, stone heads on the main decorated row,
iron balconies at the end groups and the street corner, and
`kit_shade` below the cornice and balcony lines. Preserve the dark
arched entry between shopfronts. Group residential lighting by flat
with `kit_flat(6.0)` and `kit_night("flats_warm")`. Ground-floor
shop panes use the sparser `industrial` profile to follow the night photo.

## 4. Roof

In the top view the historic street range reads as charcoal folded
metal with close-spaced raised elements. The visible hips turn toward
Żelazna. A flat grey inset roof room sits above the modern end and
its open terrace. Use a cooler, subdued cover at the court well
based on the documented glazing. The 3D crop cannot confirm the
rear ridge or vent positions. The north range has six small stacks
along its ridge. A sharper top is needed to place the remaining vents.

## 5. Colour and material

Warm grey-cream plaster `#c6bdae`, dark taupe street plinth
`#84796c`, and ivory painted timber frames `#f3f1ea`. Use pale grey
`#d1cfc8` on the newer end, graphite-grey roof `#585b60`, and cooler
slate on its flat roof and the court cover. Use M_STONE and M_PANE.
Use M_PAVILION for the vestibule.

## 6. Ground

Keep the chamfer and both pavements clear. Align collision to the
named shell. Ground-floor shop glass is arched, and the plinth
breaks at the dark Żelazna entrance.

## 7. Night and hours

Night check: refs/krongold/night/krongold_night_1.jpg 2025-12-08

Family: residential grid, floodlit stone

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | selected stone window heads, piers and the cornice on Żelazna and the chamfer | restrained warm white | dusk to dawn in the kit. Switch-off time unverified | kit_flood(FLOOD_CREAM) |
| edges | sparse uplight sources under the main street cornice and above selected ground openings | warm white | dusk to dawn in the kit. Switch-off time unverified | kit_edge_line, short M_LAMP strips |
| lobby | recessed street vestibule | soft amber | dusk to dawn, design assumption | kit_lobby |

By day and in rain: Low west sun picks out the corner and Żelazna relief. In the December photo the wet crossings reflect warm wall lights and brighter traffic and street lamps.

## 8. Detail level and budget

L2 triangle budget 2850. Pre-build estimate 2585. The base allowance
includes roof planes, the corner silhouette and lighting geometry.
Use the six-triangle casement for the quieter street rows.

```sh
python3 -I tools/facade_budget.py tenement_window:46 casement:64 panes:112 balcony_run:16 shopfront:11 gateway:2 shade:26 chimney:8 --base=455 --budget=2850
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic | chamfered ranges around court | 21 m eave, 26 m ridge | north and west street edges | M_STONE plaster and graphite roof | Pitched silhouette around the corner |
| attic | stepped stone volume | 27 m peak | above the chamfer | M_STONE cream stone | Restored corner crest |
| modern | flat end and inset roof room | 22 m terrace, 25.4 m room | east end of the named plot | M_STONE pale concrete and grey roof | Recessed contemporary roofline |
| courtyard | recessed cover and return roofs | about 16 × 20 m cover | middle of the site | cool slate M_STONE | Break in the roof centre |
| street | paired bays, stone heads and balconies | five upper rows | both historic street arms and chamfer | M_STONE and M_PANE | Restored tenement rhythm |
| entry | arched gate and shop glass | ground level | historic frontage | M_STONE, M_PANE, M_PAVILION | Pavement-scale entrance |
