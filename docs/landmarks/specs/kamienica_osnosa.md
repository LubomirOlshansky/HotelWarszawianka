# Kamienica Lejba Osnosa

## 1. Identity

Twarda 28 is the 1911 front house at Rondo ONZ. Read it from the long grey street elevation with shallow projecting balconies, the rounded street corner, the exposed brick and plaster of a vacant tenement, and the dark roof above an open rear court. The separately registered house at Ciepła 3 adjoins it on the north. The present-day facade plan follows the bricked-up openings and repaired roof. [National Heritage Institute](https://prod.zabytek.pl/en/obiekty/g-298711) · [Warsaw heritage and property account](https://tvn24.pl/tvnwarszawa/wola/warszawa-miasto-chce-sprzedac-kamienice-lejba-osnosa-przy-rondzie-onz-st8332723)

## 2. Massing

Use the named 35-point map outline. From its south street corner (−1835.8, 98.2) the long Twarda axis runs along (0.5136, −0.8581). Positive local depth faces the metro. The GUGiK roof bands and exposed walls support two height breaks around the corner and court. The five visible street levels give 16 m at 3.2 m per level. The taller historic storeys and base bring the eave to about 20.6 m, consistent with the roof bands. The lower parts read as roughly four levels each. Keep the court open. The outline's vertex mean and the LoD2 bounds centre both fall in this open court, so use two small additional replacement zones around those centres.

3D check: refs/kamienica_osnosa/3dtiles/kamienica_osnosa_top.png 2026-12-01

Map survey `python3 -I tools/massing_parts.py -1875,29,-1796,124 --heights`. Capture dates are recorded in the local SOURCES.md. The tiles show a historical building state, including a neighbouring roof over land now open.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Twarda front range | Named 35-point outline, h 17.5 m, 41 × 38 m envelope and 789 m² overall. Street LoD2 bands at 23–24 m | Five visible levels including the lowest street tier. Shallow dark grey ridge above the long street wall, with a hip over the turn at its northeast end | fixed: long volume at 20.6 m eave and 23.6 m ridge, with a faceted round street corner |
| Ciepła-side shoulder | Lower LoD2 band around 17 m toward −1834, 61, within the named outline | Lower four-level shoulder below the main rounded corner, with a short charcoal pitched cap | fixed: separate shoulder at 15.7 m eave and 18.7 m roof top |
| Northwest court wing | Named outline extends northwest and changes depth along the court. LoD2 roof band around 20 m | Set-back four-level masonry wing under a grey-brown roof sloping down to the open court | fixed: preserve the deep diagonal wing and pitch its roof from 22.1 m at the party edge to about 18.3 m at the court |
| Ciepła 3 at −1844, 45 | Separate 5-point outline, h 14.2 m, 1,174 m², LoD2 bands at 17–22 m | Independently pitched roofs past the shoulder, over a four- to five-tier brick and plaster range | not ours: retain Ciepła 3's city geometry |
| Part at −1816, 33 | h 14.2 m, 1 m², 16 corners, OSM only | Tiny street-edge marker or detail beside the larger north block, height indeterminate | not ours: street edge north of Ciepła 3 |
| Roof at −1799.30, 47.60 | h 4.0 m, 8 m², OSM only | One blade of the glazed station exit by the roundabout | not ours: Rondo ONZ metro |
| Roof at −1798.50, 47.60 | h 4.0 m, 8 m², OSM only | Next blade of the same station exit | not ours: Rondo ONZ metro |
| Roof at −1797.72, 47.62 | h 4.0 m, 8 m², OSM only | Next blade of the same station exit | not ours: Rondo ONZ metro |
| Roof at −1796.97, 47.65 | h 4.0 m, 8 m², OSM only | End blade of the same station exit | not ours: Rondo ONZ metro |
| Roof at −1822.55, 93.00 | h 4.0 m, 7 m², OSM only | Nearest glazed metro exit, toward the tenement's south end | not ours: Rondo ONZ metro |
| Roof at −1821.85, 94.12 | h 4.0 m, 16 m², OSM only | Interior fold of that exit canopy | not ours: Rondo ONZ metro |
| Roof at −1820.85, 95.67 | h 4.0 m, 16 m², OSM only | Next fold of that exit canopy | not ours: Rondo ONZ metro |
| Roof at −1820.15, 96.80 | h 4.0 m, 7 m², OSM only | Streetward fold of that exit canopy | not ours: Rondo ONZ metro |
| Service at −1808, 104 | h 3.5 m, 6 m², OSM only | Isolated low utility mass between the metro and the roundabout | not ours: public infrastructure |
| Service at −1813, 86 | h 3.5 m, 9 m², OSM only | Isolated low utility mass by the metro paving | not ours: public infrastructure |
| Historical south-west neighbour | Absent from the current footprint map | Large multi-sided mansard volume attached to the tall range in the capture, with its own court-facing walls and roof plant | not ours: historical adjoining development on the Twarda 30 and Pereca side, now outside the named outline |

## 3. Facade

The east obliques show twelve opening axes across the straight Twarda frontage and two on the rounded return. Distribute the straight face with `[1, 0.9, 1, 1.15, 0.9, 1, 1.1, 0.9, 1, 1.15, 0.9, 1]`. The wide units take paired openings or a balcony. Treat the rounded return as `[1, 0.9]` and the lower shoulder with `[1, 0.9, 1, -0.55]`, leaving the party-wall margin quiet. The exposed south end is a blind party wall. The uppermost row is short, and the ground gate falls near the midpoint of the street run. Reserve the tenement stone heads for the surviving upper dressings. Fill sealed openings in pale grey masonry or muted brown and keep them dark. Place the shallow iron balconies in the photographed stacks, up to three levels high. On the inner walls use an even group of small unlit panes and plastered blind openings. [Mapillary street detail](https://www.mapillary.com/app/?pKey=1070990735296035) · [Street-side photo gallery](https://architektura.muratorplus.pl/prezentacje/realizacje/zabytek-bez-okien-wsrod-szklanych-wiezowcow-kamienica-lejba-osnosa-w-warszawie-aa-RvRa-oDQc-hvUS.html)

## 4. Roof

The top view in `refs/kamienica_osnosa/3dtiles/kamienica_osnosa_top.png` shows the long shallow double pitch and diagonal roof edge where its ridge ends over the street corner. A dark short cap follows the lower shoulder, and a separate grey-brown slope runs down the court wing. A few pale chimney stacks are visible on the old tar roof. Use the restrained charcoal finish of the repaired roof, with limited patch variation. The heavy mansard at the south boundary belongs to the adjoining historical block.

## 5. Colour and material

Use grey-beige plaster `#aaa49a` for the main walls, muted brick brown `#8c6957` for weathered accent patches and near-black brown `#4d4740` for surviving frames. Use faded neutral grey at the base and slate grey `#555253` for the main roof. The yard wing's roof is a little warmer `#6e6460`. Use M_STONE for the mass, masonry infill and steel, and unlit M_PANE only where glass survives.

## 6. Ground

Set the ground wall against the Twarda pavement, with a dark closed gate and the small address `28`. A lean green-grey canopy represents the street protection net. Its full mesh weave and the west braces are omitted at driving scale. Both metro entrances and their glass stand off the house. Keep the route around the corner clear, and use the street number as the only lettering.

## 7. Night and hours

Night check: no night photo (the available street images and heritage gallery show daylight, and the property has been vacant since 2009), family default

Family: residential grid

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | - | - | - | vacant house with sealed openings and no active entrance. Use unlit panes wherever glazing survives |

By day and in rain: Low sun warms the west party wall and catches the ridge. At night wet paving catches the adjacent metro exit and street lights, with the house remaining a dark mass behind them.

## 8. Detail level and budget

L2 triangle budget 2150, rounded from 1942 before modeling. Base allowance covers the stepped shell, roofs, gate base and protective structure. Use the turntable and reference sheet for shape, then inspect all four elevations in closeups at day, dusk, night and late night.

```sh
python3 -I tools/facade_budget.py tenement_window:48 casement:22 panes:42 balcony_run:12 shade:12 gateway:1 chimney:5 --base=430 --budget=2150
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| front_range | stepped prism with truncated double pitch | about 37 × 15 m, 20.6 m eaves and 23.6 m ridge | Twarda along Rondo ONZ | M_STONE plaster and charcoal roofing | long range and rounded street corner |
| shoulder | low prism and shallow pitched cap | up to 18.7 m | between main range and Ciepła 3 | M_STONE grey plaster and charcoal | visible step down beside the corner |
| court_wing | stepped plan with a shed roof | about 29 × 6–9 m, from 18.3 to 22.1 m at roof | north-west side of court | M_STONE grey plaster and warm slate | shallow rear wing around the court |
| blind_openings | kit_tenement_window, kit_casements and kit_panes with opaque infill and lights off | four upper street rows | street and court | M_STONE infill and unlit M_PANE | rhythm of sealed openings |
| balcony_stacks | kit_balcony_run with SCREEN rail | up to three per stack | Twarda | M_STONE slab and grey iron | projecting street bays |
| gate | kit_gateway with closed infill | about 2.4 × 3.1 m | Twarda ground | M_STONE | sealed entrance at number 28 |

Collision note (2026-12-04): the car wall sits 0.4 m behind the drawn facade over 1.5 m where the Twarda lane ends (wola.gd, lane_clearance). Do not move it back to the facade line: the drive-prebuilt check puts a lane spot there.
