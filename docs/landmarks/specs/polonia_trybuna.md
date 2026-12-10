# Trybuna Kamienna, Konwiktorska 6

## 1. Identity

The historic east stand of the stadium opened in 1928. From above it is a thin charcoal canopy over a long pale stone rake. Four steel floodlight masts bracket the open ground. Low terraces follow the curves behind the goals. Across the pitch, the larger, lighter-roofed west stand belongs to the existing city model. [Stadium history and stand names](https://en.wikipedia.org/wiki/General_Kazimierz_Sosnkowski_Municipal_Stadium)

## 2. Massing

3D check: refs/polonia_trybuna/3dtiles/polonia_trybuna_top.png 2026-12-04

The supplied top PNG, four face PNGs and headings 240° and 300° contain attribution over a blank frame. The four usable 3D orbits are 000°, 060°, 120° and 180°. Use their views of the roof and seating in conjunction with the measured OSM plan, the mapped pitch and grass oval, and the LoD2 height survey. The roof proportions and mast heights are visual estimates. Twenty Mapillary frames confirm the approach and trees along the site, with the stone stand screened from the road. Wikimedia, press aerial and orthophoto downloads were refused by the network proxy.

Map survey: `python3 -I tools/massing_parts.py -1659,-2519,-1320,-2270 --heights`. The local u-axis runs from the north end of the named outline toward Konwiktorska. Positive v runs toward the pitch. Use the open pitch surface as the height datum. Replacement covers the named outline only, including its OSM shell and any LoD2 run centred there.

The plan origin is (−1525.9, −2459.6), with u along (0.541, 0.841). The stone starts 3.3 m toward the pitch from the origin line and reaches v = 20.7 m at its toe. The 0.30 m canopy rises from 6.65 m on its rear edge to 7.05 m at the pitch eave. The mast feet are at approximate local positions (−8, 14), (119, 15), (−8, 108) and (119, 109).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| East-side apartment block at −1403, −2363 | 24.1 m OSM only, 59 × 29 m | Large multi-storey residential mass beyond the training side. The older orbit is partly screened by the treeline | not ours: separate residential outline |
| Trybuna Kamienna at −1499, −2411 | 14 m OSM only, 110 × 10 m | Open stone stand, about eight coarse seating levels visible head-on. The roof covers the back of the rake and is well below the mast heads | fixed: about 4.6 m at the rear of the stepped stone, canopy about 7 m above the pitch |
| Kadetów side building at −1337, −2394 | 14 m tag, 86 × 18 m, LoD2 bands about 8, 14 and 16 m | Separate institutional range east of the training field, about four storeys on the taller part and two on the low part | not ours: the far-side institutional building |
| Part at −1465, −2406 | 14 m OSM only, 23 × 8 m | Screened service footprint in the tree strip behind the stone stand, outside the canopy | not ours: separate footprint behind the stand |
| West grandstand at −1612, −2335 | 14 m OSM tag, 110 × 40 m, measured LoD2 bands about 10, 18 and 19 m | Higher silver-grey covered west stand with a deep seating rake and tall cable supports | not ours: existing west stand, kept on its own outline and LoD2 |
| Part at −1636, −2281 | 14 m tag, 17 × 6 m, LoD2 about 6 m | Low service volume on the west forecourt side | not ours: separate service volume |
| Part at −1618, −2294 | 6.6 m tag, 14 × 6 m, LoD2 about 4 m | Low entrance-side volume behind the west stand | not ours: separate entrance-side volume |
| Corridor at −1357, −2283 | 4.3 m OSM only, 6 × 4 m | Low connector on the sports-hall side of the street | not ours: corridor outside stadium bowl |
| Sports hall at −1360, −2299 | 4.3 m OSM only, 35 × 40 m | Low, broad grey roof with plant beside the street | not ours: separate sports hall |
| Outbuilding at −1445, −2324 | 4.3 m tag, 10 × 9 m, LoD2 about 5 m | Low outbuilding by the approach and tree strip, apart from the terraces | not ours: separate mapped shed |
| Part at −1558, −2277 | 4.3 m tag, 12 × 6 m, LoD2 about 4 m | One-storey box along the Konwiktorska approach | not ours: existing approach building |
| Part at −1563, −2505 | 4.3 m tag, 20 × 6 m, LoD2 about 4 m | Low building behind the far end and rail-side green strip | not ours: existing outbuilding |
| Part at −1649, −2399 | 4.3 m tag, 13 × 5 m, LoD2 about 4 m | One-storey service roof by the west end, clear of the seats | not ours: existing outbuilding |
| Part at −1539, −2289 | 3.5 m OSM only, 5 × 3 m | Small approach-side hut, visually subordinate to the curve | not ours: existing hut |
| Part at −1607, −2290 | 3.5 m OSM only, 8 × 4 m | Low forecourt service footprint beside the west stand | not ours: existing service volume |
| Part at −1654, −2282 | 3.5 m OSM only, 4 × 2 m | Small forecourt edge footprint, indistinct in the orbits | not ours: existing kiosk |
| Stone canopy | Named outline measures the canopy about 110 × 10 m | Long, thin blue-charcoal sheet with a shallow pitch, over the upper rows only. Small end overhangs | fixed: low-profile metal canopy with open air between canopy and steps |
| North end terrace | Grass oval in map ground, no building outline | Low segmented steps and green bank on the rail-side curve, behind the track | fixed: three low stepped bands following the mapped curve |
| South end terrace | Grass oval in map ground, no building outline | Shallow broken perimeter bank toward Konwiktorska; the view across the end stays open | fixed: three low stepped bands, kept below the stone stand |
| North-east mast | No mapped building volume | Tapered pale steel shaft on a low square foot and tall rectangular lamp rack outside the canopy end | fixed: freestanding mast to about 32 m |
| South-east mast | No mapped building volume | Matching thin mast above the other end of the stone stand | fixed: freestanding mast to about 32 m |
| North-west mast | No mapped building volume | Far corner along the west stand, with the west roof supports in the background | fixed: freestanding mast in the west corner pair, about 33 m |
| South-west mast | No mapped building volume | West-side lamp head beyond the seating, partly clipped in the usable orbits | fixed: matching west corner mast, about 33 m |
| Main pitch and track | Pitch polygon and grass oval | Grass centre and muted running apron between the four perimeter masses | not ours: existing city ground |
| Training pitch | Separate pitch polygon | Separate grass rectangle across the wooded strip | not ours: existing city ground |

## 3. Facade

The stadium-facing front is open. The 060° orbit is the nearest square-on view. It shows two dark end sections, a broken dark section at the centre and pale seating groups separated by thin aisles. At game scale the seven pale groups and eight breaks use `kit_rhythm(0.2, length - 0.2, [-0.82, 1.60, -0.13, 1.08, -0.13, 1.14, -0.13, 1.12, -0.54, 1.22, -0.13, 1.21, -0.13, 1.56, -0.82])`. Reverse the signs to locate the dark sections on the five exposed treads. The wider centre section stays plain charcoal-taupe.

A low warm-grey wall and open charcoal railing run along the pitch-side foot of the stand. A shade line sits under its coping. The roof keeps a continuous slate top and dark muted-red fascia. The short approach returns and the training-field rear read as blind retaining cheeks from the available references. The street photos show the tree screen from Konwiktorska. The accessible views give no confirmed rear glazing or door positions.

## 4. Roof

The canopy is a single narrow metal plane with a slight upward tilt toward the pitch edge. Use the mapped width and a small perimeter overhang. The 000°, 120° and 180° orbits show the dark slate top and a dark muted-red pitch-side fascia. Keep one continuous top plane, a thin exposed edge and clear space between the roof and the upper tread. The supplied top file is blank, so roof fittings await confirmation from an overhead view.

## 5. Colour and material

Wall is pale warm stone `#c5bcac` and the tread tops are pale concrete `#d0c7b6`. The accent is dark oxblood `#51393d` at the roof fascia. The exposed metal frame and railing colour is charcoal `#41474c`. Stair aisles use grey-brown `#857d70`. The canopy top is slate `#4b5666`. Use M_STONE for the shared building surface, including the steel bodies and canopy. White lamp faces use M_LAMP on that surface, the landmark shader's sign glow.

## 6. Ground

The open stone tiers rise from the track-side path. Leave the track, playing surface, training pitch, west stand and surrounding buildings to the city. Ground the floodlight feet in the terrain outside the pitch. Put collision on the stone stand and mast feet so a car meets the physical volumes. Keep the approach outside the stand's footprint open.

## 7. Night and hours

Night check: no night photo (club PDF and press image downloads refused by the network proxy), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Four inward-facing mast heads | Cool white | Dusk onward in the current shader. Match evenings only when an event switch exists | M_LAMP sign glow on the inset face of each rectangular head |

By day and in rain: Low western sun warms the stone treads under a dark canopy. In the rain look, the cool white panels remain the brightest features above the subdued hardstanding.

The family refers to the visible match floodlighting. This stand is open-sided and its roof, walls and pitch stay on ordinary city lighting. Night photo candidates include the club's [2025 presentation, p. 2](https://kspolonia.pl/wp-content/uploads/2025/04/KSPolonia_oferta_PL_2025.pdf#page=2) and the [stadium listing with a night aerial](https://mapa.targeo.pl/kks-polonia-konwiktorska-6-02-206-warszawa~4452228/obiekt-sportowy/adres).

## 8. Detail level and budget

L2 triangle budget 700, set in phase 1. The final facade plan uses `python3 -I tools/facade_budget.py --base=668 lesenes:1:15 shade:1 --budget=700`, which reports 700 triangles of 700. The base counts the signed 582-triangle massing, with fourteen triangles saved by joining the rear wall, eighty for the dark tread patches, ten for the wall and ten for the rail bars. Review the turntable, reference pairs and driving-zoom day, dusk, night and dead-of-night sheet.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| stone_rake | Stepped stone volume | About 110 m long, eight coarse bands, 4.6 m top | East stand, rising away from the pitch | M_STONE warm pale stone | Historic seating silhouette |
| canopy | Shallow sloping slab | About 111 × 10.5 m, about 7 m over pitch | Over upper part of stone rake | M_STONE slate with dark oxblood fascia | Narrow roofline |
| canopy_support | Simple posts | Nine light uprights | Rear line of the upper stone tier | M_STONE grey metal | Open roof gap |
| end_banks | Two curved three-tier ribbons | Approximately 50 m chord, 1 m rise above local ground | Outside track on both curves | M_STONE muted stone and grassy top | Open ends |
| masts | Tapered shafts with square footings | About 32–33 m including head | Four stadium corners | M_STONE pale grey steel | Corner silhouettes |
| lamp_faces | Inset luminous panels | 2.3 × 3.65 m rectangular rack | Four inward-facing mast tops | M_LAMP cool white, charcoal rim in M_STONE | Match-night identity |
| stair_aisles | Dark patches on five exposed treads | Eight divisions with wider ends and centre | Across the pitch-facing stone treads | M_STONE grey-brown | Seating rhythm |
| front_wall | Low wall and coping shade | 0.8 m overall including foot below grade | Front approach along the pitch | M_STONE warm grey | Ground edge |
| front_rail | Two bars with open posts | 15 slender posts | On the front wall | M_STONE charcoal | Pitch barrier |
