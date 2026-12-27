# Kościół Ewangelicko-Reformowany · al. Solidarności 74 · (−1749, −1104) · north side facing SSE · [entrance](https://photos.wikimapia.org/p/00/04/38/24/43_full.jpg)

## 1. Identity

`church_reformowany`, building 1677. The number is from the site record. The trees obscure
the entrance sign in the orbit. The church occupies the gap between the avenue blocks.

1. One very tall **open white-grey spire** with crossed braces and a cross at the tip.
2. A clock stage with four corner pinnacles stepping into a narrower octagonal lantern.
3. A projecting pointed porch, rose and traceried window stacked on the street axis.
4. A cream hall with seven buttressed bays under a steep blue-grey roof.
5. A polygonal apse rising through a much lower hipped vestry.

## 2. Massing

3D check: refs/bk_reform/3dtiles/bk_reform_top.png 2026-12-26

Compared the map overlay and eight orbits against
`python3 -I tools/massing_parts.py -1770,-1132,-1727,-1078 --heights`.
Metres from (−1741.1, −1087.1), u towards the chancel along (−0.448, −0.894),
v across towards ENE. Zero height at the entrance. The local LoD2 vertices give
ground near 11.7, eaves 26.4–27, ridge 33.9 and one tip at 73.6. The tip supplies
the height only. Clock, lantern and lattice divisions are estimates from h000 and h315.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Whole church | One 113-corner outline, 51 × 22 m, 943 m², h 14 m | One hall with front tower and two lower rear roofs | match, one site with its original outline |
| Nave | Long walls near v ±9.6, buttress line to ±10.8 | Two tiers of openings under one high gable, rear wall at last buttress | fixed: u 1.4–38.4, eave 15 m, ridge 22.2 m |
| Porch and shaft | Centre projects past u 0 between paired spurs | Peaked red-brown doorway below three successive openings and clock | fixed: porch face u −1.7, broad foot stepping to 6.8 m square, clock deck at 26 m |
| Lantern and spire | Isolated high point near front, about 62 m over grade | Four tall corner needles around a ribbed octagon and a second crown at the lattice foot | fixed: lantern to 37.6 m, open cage tapering to a finial and cross at 62 m |
| Apse | Narrow roof high points around u 43 | Faceted wall below rear gable with its own short radial pitches | fixed: octagon centred at u 39.4, radius 5.5 m, eave 15.7 m, peak 18.6 m |
| Vestry | Rear range to u 47.6 with central step to 49.5, low roof band near 7 m | One storey wrapping the apse, hips and a small central gable | fixed: 18.6 m span with 4.6 m eaves and 6.9 m ridge |
| Neighbours | Separate footprints outside the church | Flat-roofed blocks at the avenue and a red roof beyond the rear path | not ours: retain city buildings and trees |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| SSE | al. Solidarności | 45 | [refs/bk_reform/photos/picture600_1454.jpg](https://www.skarbiecmazowiecki.pl/zdjecia/picture600_1454.jpg), [refs/bk_reform/photos/43_full.jpg](https://photos.wikimapia.org/p/00/04/38/24/43_full.jpg) | yes | h315 and h000 show the rose under the tower window, one tall light and two low ones on either side, two stepped gable shoulders and corner points |
| WSW | Side path | 315 | none (no street frame down the path) | no | h045 and h090 resolve seven single upper lights over seven pairs, deep projecting buttresses and a separate entrance bay |
| ENE | Tree court | 90 | none (tree canopy hides almost all the wall) | no | h225 and h270 show the upper return and clock, the map gives seven spans, infer the lower openings from the west |
| NNW | Garden | 225 | none (interior garden) | no | h135 and h180 show tall apse lights below a band of slots, rear gable vent, two pairs of small windows and a centre door |

The two street links give the reference filenames for a local comparison. Only their
indexed descriptions were available. All geometry and counts use the enlarged orbits.
Street `kit_rhythm` is `[1,1.4,1]` with the wide centre advanced. Nave rhythm from the
entrance return is `[1,1,1,1,1,1,1]` between the mapped piers. Use stone pointed
surrounds, a dark inner reveal and leaded divisions. Keep the pinnacles along the
eaves low. The tower has four dials and eight tall pointed belfry panels.

## 4. Roof

Read `refs/bk_reform/3dtiles/bk_reform_top.png`, h045, h135, h225 and h315.
Two uninterrupted slate planes meet a pale roll. Five small marks run along the west
pitch. Treat them as rooflights and repeat on the east where two rows of highlights
are visible. Keep the pale raised end rakes. The apse has a separate fan of pitches
above the vestry hips. The eight spire ribs carry open triangles visible from both
sides. Only the short terminal below the cross is solid.

## 5. Colour and material

From h000, h045 and h315, use warm pale cream-beige `PAL_CREAM_STONE`, cool white
tower stone and bright edging, grey granite courses and dark steel frames on smoky
navy glass. Slate is blue-grey in shade with a lighter ridge. The portal is oak.
All parts use the shared city surface.

## 6. Ground

Sink the foot below the lowest outline vertex. Shallow steps meet the projecting
porch. Keep the existing mapped collision, tap card and forecourt, including the
clear passage along the west. Leave the tree canopy and avenue to the city.

## 7. Night and hours

Night check: [November 2016 photograph](https://commons.wikimedia.org/wiki/File:Reformed_church_in_Warsaw_%28Solidarno%C5%9Bci_Avenue%29_by_night%2C_Warsaw%2C_Masovian_Voivodeship%2C_Poland%2C_November_2016.jpg) 2026-12-26.
The Commons catalogue identifies the night view. Image access was blocked. The wash,
dial brightness and hours are provisional design choices pending visual review.
Family: floodlit stone
Profile: public_dark (limited low lights in the evening, upper glazing stays dark)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Nave, front and lantern stone | cream | all night | `kit_flood(FLOOD_CREAM)` |
| crown | Four clock faces | warm ivory | all night | `M_DIAL` with shared clock hands |

By day and in rain: late sun warms the western buttresses while the east slate stays blue. Wet paving catches a soft cream reflection below the rose at dusk.

## 8. Detail level and budget

L3. Triangle budget 8000. Plan 7252 including 7200 for masonry, lancets, roofs and
openwork. Inspect the 0° and 45° silhouettes, 315° nave and 225° apse, then the
top, dusk and night rows at driving zoom.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave | Prism, moulded cornice and seamed pitches | 37 × 19.2 m, 7.2 m rise | u 1.4–38.4 | M_STONE cream and slate | 4 |
| bays | Pointed panels, mullions, sill and stepped buttresses | Seven pitches of 4.35 m per side | Long walls | M_PANE navy, M_STONE white and steel | 4 |
| portal | Projecting gable, pointed recess and radial rose | 5 m gable, 4 m rose | Street centre | M_STONE oak and ivory, M_GLASS | 3 |
| shaft | Stepped square, string courses, four dials and four pinnacles | 6.8 m square above shoulders | Street gable | M_STONE cool white, M_DIAL | 2 |
| lantern | Octagon with eight hooded lights and finials | Radius 3.25 m | Above clock deck | M_STONE grey and white, M_GLASS | 2 |
| lattice | Eight ribs with ties and diagonal beams, finial and cross | 24.4 m including cross | Lantern crown | M_STONE white-grey, PAL_IRON | 1 |
| apse | Faceted drum, narrow lancets, slits and pitched cap | 11 m across corners | Beyond rear gable | M_STONE cream and slate, M_PANE | 5 |
| vestry | Hip, gabled entry and four `kit_casement` windows | 9.6 × 18.6 m plus door | Under apse | M_STONE cream, M_PANE dark | 5 |
