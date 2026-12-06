# Atrium Plaza

## 1. Identity

No. 29 is a pair of rose-beige office wings joined by a glazed bridge over the
access lane. The deeper avenue wing and its blue barrel roof face the square. Rounded blue-glass
bays flank the paved approaches. The narrower west wing sits at an angle to the avenue.
Savills describes ground-floor shops and six office levels.
[Leasing brief](https://search.savills.com/pl/pl/informacje-o-nieruchomosci/pl0001220),
[JMW renovation case study](https://jmwarchitekci.pl/upload/files/2021/12/jmw-atrium-plaza-obiekty.pdf#page=1)

## 2. Massing

Use the named 81 × 50 m Atrium Plaza ring. The model frame starts at (−1992, −550)
with east (0.968, −0.251) and north at negative v. Keep the sloping rear alignment, the west
wing’s narrower plan, and the lane open beneath the central link. Seven visible levels give
about 25.9 m. Use a 28.9 m main roof from the LoD2 band and the orbit proportions, with the
western stone eave at 25.4 m and a setback glazed floor above it.

3D check: refs/atrium_plaza/3dtiles/atrium_plaza_top.png 2026-12-01

`atrium_plaza_top.png`, all four face views and headings 240/300 are blank. The roof layout
comes from the four working obliques (000, 060, 120, 180), checked against the 1 m
LoD2 roof grid. The street corner and the arch are visible in the T41 image. The block
survey uses `python3 -I tools/massing_parts.py -2037,-601,-1940,-504 --heights`.
The supplied image metadata dates the capture to 2026-12-04.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Part at -1969, -526 | h 30.0 m (OSM tag only), 4 corners, 8 x 0 m, 2 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1995, -535 | h 30.0 m (OSM tag only), 4 corners, 12 x 0 m, 1 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -2000, -557 | h 30.0 m (OSM tag only), 4 corners, 14 x 0 m, 0 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1969, -548 | h 28.0 m (LoD2), 4 corners, 24 x 16 m, 385 m² | Blue barrel about 24 × 16 m, LoD2 rise about 6 m above the 29 m deck | fixed: curve to 34.4 m |
| Part at -1986, -548 | h 28.0 m (LoD2), 4 corners, 15 x 9 m, 135 m² | Broad pale equipment room next to the barrel | fixed: pale flat cap at 32.0 m |
| Part at -1969, -546 | h 25.0 m (LoD2), 20 corners, 48 x 49 m, 1647 m² | Seven levels on deep east block, pronounced south square face, charcoal roof | fixed: roof at 28.9 m |
| Part at -1989, -537 | h 25.0 m (OSM tag only), 4 corners, 1 x 0 m, 0 m² | No independent building volume in the view | fixed: represented by its parent mass |
| Part at -1997, -546 | h 25.0 m (OSM tag only), 4 corners, 25 x 13 m, 300 m² | Dark seven-level-height link spans the lane and its masonry arch, with shallow raised ends over each approach | fixed: open the passage and cap the link ends at 30.8 m |
| Part at -2017, -538 | h 25.0 m (OSM tag only), 4 corners, 34 x 20 m, 493 m² | Narrower angled west wing; glass top level steps back over punched stone | fixed: setback upper floor to 28.9 m |
| Part at -2000, -594 | h 24.1 m (LoD2), 97 corners, 21 x 72 m, 1073 m² | Long pale masonry frontage north of the rear lane, about eight apparent levels and a flat roof | not ours: north block |
| Part at -1952, -545 | h 21.0 m (OSM tag only), 15 corners, 6 x 5 m, 21 m² | Curved glazed volume at the south avenue corner, below the deck | match: retain rounded plan and lower top |
| Part at -1960, -574 | h 21.0 m (OSM tag only), 15 corners, 8 x 4 m, 22 m² | Curved glazed volume at the north avenue corner, below the deck | match: retain rounded plan and lower top |
| Part at -2014, -537 | h 21.0 m (OSM tag only), 8 corners, 35 x 20 m, 496 m² | Lower masonry part of the west wing, five punched rows over a service base | fixed: stone eave at 25.4 m |
| Part at -2018, -528 | h 21.0 m (OSM tag only), 14 corners, 7 x 3 m, 14 m² | Round glass bay facing the square on the west wing | match: retain rounded plan below the deck |
| Part at -2004, -507 | h 13.0 m (LoD2), 4 corners, 1 x 1 m, 2 m² | Tiny part inside the corner of the red-roof cluster | not ours: separate complex |
| Part at -2006, -506 | h 12.0 m (LoD2), 7 corners, 14 x 14 m, 207 m² | Low pitched red corner roof facing the plaza access road | not ours: south side of the square |
| Part at -1941, -516 | h 3.0 m (OSM tag only), 4 corners, 2 x 2 m, 3 m² | Small freestanding pavement element below the survey scale | not ours: outside the office envelope |
| West roof plant | LoD2 roof rises near −2008, −542 | Second pale equipment room west of the link | fixed: flat box on the dark deck to 32.1 m |
| Atrium Centrum | Separate named outline to the south | Long narrow block across the square with several roof lights | not ours: registered under atrium_centrum |
| Market roofs across the avenue | Across the avenue | Separate low halls and green stalls beyond the tram corridor | not ours: east side of the avenue |

## 3. Facade

On the square, plan five punched bays on either side of the full-height glass axis
(`[1,1,1,1,1,2,1,1,1,1,1]`). East toward the avenue, use an approximately seven-opening
stone run between the rounded glass corners (`[2,1,1,1,1,1,1,1,2]`). The northern frontage
reads as an eleven-opening group, a wide bridge, then seven on the angled wing
(`[1,1,1,1,1,1,1,1,1,1,1,3,1,1,1,1,1,1,1]`). At the west wing’s south end, five narrow
bays, a rounded glass bay and six punched bays (`[1,1,1,1,1,2,1,1,1,1,1,1]`) fit the visible
spacing. These are counts from the orbits and T41 street photo, with obscured end bays
estimated. Use five punched office rows over the retail base and let the glaze of the
uppermost floor sit back. Use `kit_curtain` on broad fields, `kit_casements` with `Bars.NONE`
on the square’s punched rows. Keep the bay rhythm on both street sides with lean panes. A dark
terracotta fascia over the retail, rose strips between selected square bays and a narrow upper
shade line reinforce the stone pattern.

## 4. Roof

The usable obliques show a charcoal flat roof with one broad north–south blue barrel,
24 × 16 m in plan and roughly 5.5 m above the deck. Use two pale box masses by the link,
one centred on the small 15 × 9 m mapped plant footprint and one beyond it on the west wing.
The glass link brings a small rounded upstand to each end of its flat deck.
Keep the glass upper floor of the west wing a narrow setback from the stone eave.

## 5. Colour and material

Rose-beige wall stone `#bda396`, brick-red accent `#865e58`, and dark blue-grey frames
`#434b55`. The dark grey deck `#555153` and roof glass `#4d627a` contrast with pale silver-grey
plant walls `#9a9ca0`. Masses share M_STONE. Use M_PANE on office glass and M_PAVILION at the lobby.

## 6. Ground

Keep the road passable under the arch, with solid collisions at its two flanks.
Set the main lobby on the square in the avenue wing. Recess the shops along the avenue
and retain the paved forecourt. Use fictional sign lettering if needed.

## 7. Night and hours

Night check: refs/atrium_plaza/night/atrium_plaza_night_1.jpg 2026-12-04

The T41 reference shows dusk. Its capture date and exact time are unknown. The avenue
ground floor is warm and the curved glass above largely mirrors the sky. Use the office
profile for later hours.

Family: office tower

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | avenue-wing entrance on the square | warm neutral | dusk to dawn | kit_lobby |
| lobby | glazed retail entries at the avenue and north return | soft amber | dusk and evening | kit_shopfront and kit_lobby with closes enabled |

By day and in rain: The south-west stone catches warm low sun. The curved glass stays blue at dusk, and lit shop glass reflects in the wet forecourt.

## 8. Detail level and budget

L2 triangle budget 2050. Pre-build estimate 1834, including the massing and roof allowance.
Take the isolated turntable and the volume comparison first. For the facade pass, take the day,
dusk, night and dead-of-night closeups.

```sh
python3 -I tools/facade_budget.py casement:132 panes:125 curtain:7:16 shopfront:10 shade:12 canopy:2 gateway:1 --base=390 --budget=2050
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| east | stepped stone prism | about 39 × 49 × 28.9 m | avenue wing | M_STONE | Deep block and two rounded corners |
| west | wedge prism with inset dark top floor | about 30 × 21 m, 25.4 / 28.9 m | west wing | M_STONE | Shallower oblique wing |
| link | office bridge over an arched opening | about 13 × 23 m, roof at 28.9 m | between wings | M_STONE | Lane stays visibly open |
| crown | glazed barrel and plant boxes | 24 × 16 m barrel, top at 34.4 m | east roof and link | M_STONE | Blue roof vault and pale plant |
| fronts | kit_casements, kit_curtain and kit_shopfront | seven levels | wings, corner bays and square | M_PANE and M_STONE | Punched stone and dark glazed fields |
| lobby | kit_lobby and kit_canopy | one ground level | square | M_PAVILION and M_STONE | Warm entrance |
