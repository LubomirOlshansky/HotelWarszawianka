# Sąd Rejonowy przy Ogrodowej 51A

## 1. Identity

The district court's Ogrodowa 51A premises occupy the pale office block
set south of Ogrodowa. A dark double window tier rises to its red-grey
ridge. From the yard, two blank-ended cream wings frame a deep recess
and a raised stair or lift head. The address identifies this building
among the court's other premises. [Official district court locations](https://mokotow.sr.gov.pl/lokalizacja-siedzib-sadu-rejowego-dla-warszawy-mokotowa%2Cm%2Cmg%2C261%2C263)

## 2. Massing

3D check: refs/sad_rejonowy_ogrodowa/3dtiles/sad_rejonowy_ogrodowa_top.png 2026-12-01

The top and orbit captures were regenerated on 2026-12-04. Map survey
used `python3 -I tools/massing_parts.py -2704,-461,-2530,-310 --heights`.
Use the unnamed office outline under the address POI at
(−2622.7, −378.4), with its road-side southwest corner at
(−2637.8, −377.2). Local u runs east-northeast along (0.9274, −0.3740)
and local v runs into the site. The address is Ogrodowa 51A. Ogrodowa 6
is already `sad_okregowy` and the court mapped on Leona Schillera is
another address. The court has eight visible levels including the two
upper levels expressed in the roof. Use 8 × 3.7 m as the initial total.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Ogrodowa 51A outline, at −2623, −378 | Unnamed 15-corner office shell, 30 × 28 m, 756 m², tag 27.4 m. LoD2 bands 5–6 and 29–31 m. Run centre (−2619.74, −369.17) | One rectangular footprint contains a high U and the low roof inside it | fixed: keep the full footprint at podium level, with an open recess between the tall rear wings |
| Street range and double attic | North half of the same outline. LoD2 crest about 32 m above its lowest vertices | Six lower levels and two dark upper rows toward Ogrodowa, red upper tiers facing the yard. Continuous, shallow-pitched red-grey ridge | fixed: 22.2 m masonry shoulder, 28.5 m shoulder of the upper roof, ridge at 31.9 m |
| West rear wing | West leg of the court outline, LoD2 about 27–28 m | Solid cream end, inset windows facing the recess and a dark flat top. The outer west wall is nearly blank | match: continue the cream wing to 27.4 m with a dark lid |
| East rear wing | East leg of the same outline, LoD2 about 27–28 m at the end | Cream end around a dark deck, beyond the taller roof head closer to the ridge | match: dark deck at 27.7 m with the open recess beside it |
| East roof head | Local high point in the parent LoD2 run, up to 34 m | Pale rectangular head with a muted red angled cap, behind and east of the main ridge | match: distinct head to 33.8 m above the site datum |
| Recess roof and narrow roof light | Two LoD2 bands at about 5 m and 6 m in the rear centre | Light grey low deck, recessed between the wings, with a narrow red ridge along its east side | fixed: roof at 5.6 m and a short red cap to 7.1 m |
| East abutter at −2595, −381 | 536 m² apartment shell, tag 34 m. Separate LoD2 run with low and 27–28 m roofs | Separate red-roof range with a lower planted court and panels towards its rear | not ours: adjoining apartment building |
| Long east podium at −2572, −399 | 563 m² apartment part, tag 37.3 m in OSM, LoD2 bands 4 and 7 m in the outlined part | Pale flat-roof range east of the abutter | not ours: separate apartment podium |
| Far northeast at −2531, −441 | 218 m², tag 37.3 m, LoD2 above about 33 m | Taller apartment end beyond the first east buildings | not ours: beyond the court block |
| East rear at −2563, −384 | 384 m², tag 14.2 m, OSM only | Separate rear range east of the planted yard | not ours: beyond the abutting building |
| Foreground range at −2634, −403 | 353 m², tag 17.5 m. Separate LoD2 run about 22 m high, centred at (−2633.54, −402.55) | Grey-roof range in front of the court, interrupted by the side approach | not ours: separate map part screening the lower tiers |
| West at −2657, −393 | 323 m², tag 20.8 m, LoD2 about 21 m | Flat grey roofs on the building across the planted gap | not ours: west housing |
| West at −2673, −370 | 734 m², tag 20.8 m, LoD2 about 17–20 m | Lower wing turning south around the west courtyard | not ours: west housing wing |
| Northwest at −2656, −432 | 289 m², tag 20.8 m, LoD2 bands 21–24 m | Flat and stepped pre-existing buildings facing Ogrodowa | not ours: opposite street frontage |
| North at −2634, −444 | 455 m², tag 14.2 m, LoD2 bands 20–21 m | Grey flat roof of the block screening the court from the roadway | not ours: opposite street frontage |
| Far northwest at −2690, −437 | 726 m², tag 37.3 m, mixed low LoD2 samples in the outline | High housing beyond the adjacent west buildings | not ours: separate apartment block |
| Southeast at −2577, −312 | 1438 m², tag 10.9 m. LoD2 bands 5–14 m | Low and broad roof beyond the paved yards | not ours: beyond the court grounds |

## 3. Facade

On the Ogrodowa-facing elevation, use seven lower axes between the
outside margins, with wide end bays and a narrow central run. Use
`kit_rhythm` `[-0.20, 1.15, 1, 1, 1, 1, 1, 1.15, -0.20]` and a
five-axis upper tier between the end piers
(`[-1, 1, 1, 1, 1, 1, -1]`). The near-square windows have dark divided
sashes. Keep the join and ground-level glazed doorway quiet, without
commercial signage. A horizontal shade separates the pale body and the
charcoal attic face. The opposing roofs obscure the lowest rows in the
north square-on capture. The lower entrance layout follows the official
description of the ground-floor lobby and ramp. [Court accessibility statement](https://mokotow.sr.gov.pl/deklaracja-dostepnosci%2Cm%2Cm2%2C226)

Face the rear recess with a five-axis central run and narrow windows on
the inward legs. Use five pale rows of bare casements above the deck,
two framed rows in the red tier and simple panes on the legs. The west end is blind.
The rear ends are unbroken cream wall above the darker foot. Keep the
apartment bays and panels on the adjoining property.

## 4. Roof

The top capture shows one northwest-to-southeast pitch pair, with its
ridge running along the long east-northeast axis. The street pitch is
subdued plum-charcoal and the rear pitch muted red. The two rear ends
are flat-roofed and darker. The eastern head has a short red cap.
A pale deck occupies the base of the U with a narrow raised red roof
light near its east edge.

## 5. Colour and material

Use cream-grey wall `#d7cdbb`, charcoal-plum attic accent `#5d5055`,
and deep grey-brown window frames `#474347`. Use plum-grey `#6c5f68`
for the street pitch and clay-red `#955c57` for the rear attic and pitch.
The rear decks are slate-brown
`#574d50`, with a pale grey membrane `#aca89d` low in the recess.
Use shared M_STONE, M_PANE and M_PAVILION surfaces.

## 6. Ground

Keep the setback and access path from Ogrodowa clear. The public
doorway has a shallow ramp and glass at the court's ground floor.
The southeast backing wall and rear deck sit against the rear yard.
Use collision on the solid footprint. Keep building names and entry
labels civic and avoid commercial marks.

## 7. Night and hours

Night check: no night photo (address and illumination searches found daytime views and service pages), family default

Family: office tower

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | ground-floor glazed approach facing Ogrodowa | warm neutral | dusk to dawn | kit_lobby |

By day and in rain: Afternoon light picks out the blank west wall and the roof edge. Wet paving gives the entrance a small warm reflection while the cream upper floors and roof stay subdued.

## 8. Detail level and budget

L2 triangle budget 1450. The pre-build estimate is 1294, including base
allowance for the court roof, stair head, street entry and colour breaks.

```sh
python3 -I tools/facade_budget.py casement_dressed:54 panes:70 lesenes:1:14 shade:12 canopy:1 --base=440 --budget=1450
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | solid stepped ground prism | 27 × 29 m, 5.6 m high in recess | unnamed office outline | M_STONE cream | Deep rear recess begins over the low roof |
| street range | pale prism with pitched double attic | 27 × 16 m, ridge 31.9 m | facing Ogrodowa | M_STONE cream, charcoal and clay | Dark two-tier face and long pitched red-grey roof |
| rear wings | two tall flat-roofed prisms | about 7 m wide, 27.4 and 27.7 m high | sides of rear recess | M_STONE cream and dark grey | Blank cream ends around the U |
| roof head | small pitched box | about 6 × 7 m, 33.8 m high | east side of main crest | M_STONE cream and clay | Highest isolated roof mass |
| roof light | low red ridge | about 1.4 × 4 m | low courtyard deck | M_STONE clay | Short red form on the pale deck |
| glazing | kit_casements and kit_panes | seven lower axes and five attic axes | street range and yard faces | M_PANE and M_STONE | Dark sashes and the double upper tier |
| entrance | kit_lobby and canopy | one recessed ground bay | Ogrodowa approach | M_PAVILION and M_STONE | Warm point of entry after dark |
