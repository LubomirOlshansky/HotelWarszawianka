# Kamienica pod Zegarem

## 1. Identity

The 1912–13 tenement at Chłodna 20 has a pale Art Nouveau street front,
a clock in the middle axis, wrought-iron balconies and a deep plan with
two light courts. The rear wings are plain, with terracotta and patched
grey roofs. [Warsaw tourism](https://go2warsaw.pl/warszawskie-kamienice-swiadkowie-historii-i-przetrwania/)

## 2. Massing

Use the named `centrum.json` outline at −2309, −459. The southwest corner
on Chłodna is (−2295.7, −412.2). The street axis points east-northeast
(0.8784, −0.4777). The site extends 69 m inland, with two open courts.
Use the map dimensions and square off the small rear service notches.

3D check: refs/zegar/3dtiles/zegar_top.png 2026-11-30

Map measurements use `python3 -I tools/massing_parts.py -2370,-520,-2230,-380 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Chłodna 20 front and side ranges | Named 19-corner shell, 69 × 25 m, 1669 m², tagged 17.5 m. LoD2 roof bands about 23 and 25 m | Pale street building with upper floors above a tall shop base and a tiled roof. The plain party walls extend north by both courts | fixed with a 20.8 m eave and a pitched front roof to 24.8 m |
| Two courts, middle crosswing and rear range | Outer ring encloses both voids. LoD2 bands cover 379 m² at 23 m and 873 m² at 25 m | Two open courts separated by a pitched crosswing, with alternating hips and a small zinc-grey patch at the rear | fixed with open voids, a 12 m middle wing and lower north roof sections |
| Southwest block at −2346, −403 | h 40.6 m, LoD2 about 39 m | Tall post-war housing at the far side of the open parking area | not ours, separate southwest slab |
| Northeast block at −2252, −498 | h 24.1 m, LoD2 about 24 m | Flat-roof housing beyond the green court | not ours, housing beyond the grounds |
| West part at −2349, −432 | h 24.1 m, OSM only | Independent box on the west side of the parking area | not ours, west of the tenement |
| East wing at −2246, −450 | h 17.5 m, LoD2 about 23 m | Long ochre frontage abuts the clock house on Chłodna, with a flatter roof and its own axis | not ours, the adjoining post-war frontage |
| Northwest at −2336, −490 | h 14 m, LoD2 about 37 m | Flat-topped apartment slab beside the rear range | not ours, the visibly taller slab at the back |
| Low parts at −2295, −487, −2300, −505 and −2306, −502 | Three outlines tagged 4.3 m, LoD2 about 3 m | Low structures by the sports grounds north of the courts | not ours, separate ground structures |
| South part at −2301, −416 | 51 m², h 4.3 m, OSM only | Light low structure just west of the frontage | not ours, outside the footprint |

## 3. Facade

Five principal axes on Chłodna. Count single openings at the ends, wide
triples in the outer centre bays and a pair in the clock axis. Their
grouping is `[0.8, 1.2, 1.0, 1.2, 0.8]`. Give the cream shop base its dark
granite foot, rustication, two shops west of the arched gate and a narrow
shop at each end. Dress the four full upper rows in pale sash frames and
stone surrounds, with a smaller band over the shopfronts. Put the clock
and carved surround in the central panel, between the flanking small
iron balconies. Use projecting end bays, sill lines, a deep eave and a
shade break between the street base and the plaster.

The plain party walls have scattered small openings at the outer ends
and near the back. Court elevations have smaller, regular sash windows.
Use simple lit panes there.

## 4. Roof

The top view shows red-brown clay tile mottled with grey, a long front
ridge, hips on the court wings and middle range, and one small grey
north roof patch. Retain grouped brick chimney stacks along the ridges
and court sides. Keep the sky open over both courts.

## 5. Colour and material

Use warm off-white plaster `#e4e0d6`, grey-brown base stone `#827b70` and
ivory sash frames `#f5f2e9`. Side plaster is darker and less finished.
The rails and dial hands are charcoal brown. Use muted red-brown tiles
`#836d65` at the street, greyed terracotta on the side wings and zinc grey
at the rear. Use the shared M_STONE and M_PANE codes.

## 6. Ground

Use slim collision boxes at solid walls and the feet of the wings. The
arched Chłodna gate reads as dark timber with a glazed overlight.
The two courts retain their own grade. Shopfront shade marks the pavement edge.

## 7. Night and hours

Night check: no night photo (name and address searches yielded daylight facades), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Chłodna gate overlight | warm amber | dusk to dawn | kit_crown_band with M_PAVILION |

By day and in rain: Low sun warms the Chłodna plaster and tile. In rain the doorway and lit flats put small warm highlights on the pavement.

## 8. Detail level and budget

L2 triangle budget 1650. Pre-build estimate 1522, including the
massing and clock allowance, rounded up before the build.

```sh
python3 -I tools/facade_budget.py casement_dressed:38 panes:105 balcony_run:12 shopfront:5 lesenes:1:10 shade:16 chimney:12 --base=370 --budget=1650
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | outer ring and two inner rings | 24.55 × 68.6 m | Chłodna outline | M_STONE plaster | Open courts in the rear ranges |
| roof | hipped ranges and chimney boxes | 20.8 m eave, 24.8 m street ridge | front, sides and crosswings | M_STONE clay and zinc | Colour changes follow roof sections |
| street | casements, lesenes and ledges | five axes | Chłodna | M_PANE and M_STONE | Pale sash, plaster and darker plinth |
| clock | circular dial with rim and hands | about 1.25 m diameter | middle street axis | M_STONE ivory and dark steel | The clock between the relief and balcony groups |
| base | storefronts and timber gate | one tall ground floor | Chłodna | M_PAVILION and M_STONE | Chamfered plaster and glazed overlight |
