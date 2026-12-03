# Villa Bogoria

## 1. Identity

Villa Bogoria at Stare Nalewki 2 is the Juvenes-Projekt residential building
on the former Pasaż Simonsa corner at Długa. A continuous pale limestone
front curves around the corner, with deep vertical window and loggia
bays. Two upper levels recede to form flat terraces over the four-storey
street body. [Developer architecture](https://villabogoria.pl/architektura/)
· [Contractor's construction report, pp. 10–11](https://www.strabag.pl/databases/internet/_public/files.nsf/SearchView/5EDE673CE47F1787C1258D460079A026/%24File/nowy%20LAYOUT_NEWSLETTER%20STRABAG%20Nr3.2025.pdf#page=10)

## 2. Massing

3D check: refs/villa_bogoria/3dtiles/villa_bogoria_top.png 2026-12-01

Map survey: `python3 -I tools/massing_parts.py -1542,-1380,-1438,-1289 --heights`.
The reference source log records a 2026-12-03 export, but all of the tiles
and the available Mapillary frames show the site before construction.
Use the named OSM outline for the curved plan and the 2025 topping-out
and 2026 cladding evidence for the shell. Use six storeys × 3.2 m:
four at the street edge to 12.8 m, a 2.1 m setback to 16 m, and a further
2.3 m setback to 19.2 m. Setback depths and the patio dimensions are
provisional. Origin is the northwest street corner (−1515.2, −1352.2),
u follows Stare Nalewki toward Długa along (0.459, 0.888), and v points
out across Stare Nalewki.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named Villa Bogoria at −1488, −1330 | 29 corners, 63 × 37 m, 1868 m², h 14 m, OSM only | Parking and grass in the tiles. The newer contractor and cladding views show a four-storey pale stone body turning the wide Długa corner | differs: older tiles predate the building. Use mapped curvature and the newer sources for the 12.8 m base |
| First setback and terrace | Inside Villa outline, no separate part | No roof in tiles. Contractor describes two recessed upper floors and the developer shows flat terraces | fixed: first level to 16.0 m, 2.1 m behind the edge |
| Upper setback and green roof | Inside Villa outline, no separate part | No roof in tiles. Developer's aerial imagery shows a flat green roof | fixed: second setback to 19.2 m, a further 2.3 m in from the terrace edge |
| Interior patio | Unmapped courtyard inside the body. The northern footprint also has a separate inset at the party wall. | No building in tiles. Developer describes a planted interior patio and a lobby overlooking it | fixed: preserve a provisional 11 × 9 m light well inside the four-sided body, separate from the party-wall notch |
| Stare Nalewki 4 at −1509, −1363 | 25 corners, 650 m², h 20.8 m, OSM only | Bare soil in the older imagery. A separate later six-storey apartment building north of the Villa | not ours: Stare Nalewki 4 stays on its own outline |
| Long Pasaż Simonsa frontage at −1451, −1348 | 14 corners, 82 × 13 m, 1086 m², h 14.2 m, LoD2 roof bands 17–19 m | Long red tile ridge with green dormers on the opposite side of the pedestrian way | not ours: separate classical frontage east of the Villa |
| Arsenał Królewski | Across Stare Nalewki, outside the survey zone | Lower clay-tile ranges enclosing their own court | not ours: separate arsenal grounds |

[As-built limestone facade, October 2026](https://nowawarszawa.pl/tylko-u-nas-villa-bogoria-od-srodka-nowa-warszawa-jako-pierwsza-zaglada-do-wnetrz/)
· [Stare Nalewki 4 and the separate development parcel](https://architektura.muratorplus.pl/prezentacje/realizacje/villa-bogoria-w-warszawie-niemal-gotowa-powstala-w-miejscu-zniszczonego-pasazu-simonsa-aa-J3EL-RGNA-JfRa.html)

## 3. Facade

Plan nine vertical divisions on the straight Stare Nalewki run
(`[1, 1, 1, 1.12, 1, 1, 1, 1, 1]`) and eight narrower divisions around the
arc (`[0.85, 1, 1, 1, 1, 1, 1, 0.85]`), placed by distance along the curve.
On the short straight Długa return allow three axes (`[0.9, 1.2, 0.9]`).
The straight run follows the frontage record. The arc and return counts
approximate the published facade evidence and need a square-on survey.
On the quieter Pasaż Simonsa return use an uneven
rhythm of wide bays and a blind service field
(`[1, 1, 1.2, 1, 1, -1, 1, 1, 1]`). Use the deep stone grid across three
full rows over ground-floor shop and entrance glazing. Alternate lean
`kit_casement` bays and `kit_loggia` where the recesses stack. Break the
upper rows with two terraced setbacks. Use simple panes and two
circulation glazing strips around the patio.

## 4. Roof

The dated 3D Tiles top view predates the building. The developer's aerial
gallery shows horizontal grey terrace edges, flat planted areas, and
a green upper roof. Use simple flat decks with a muted grey terrace
finish and a low green top, keeping the interior patio open. Roof plant,
paving breaks and the exact planted extent need a recent overhead photo.

## 5. Colour and material

Piedra Paloma limestone wall `#e1ded3`, charcoal granite accent
`#555256` at the entry, bronze-brown frames `#77665b`, muted blue-grey
glass, terrace grey `#898884` and subdued roof green `#69725a`.
Use M_STONE for wall and flat roof, M_PANE for windows, and M_PAVILION
for the lobby. Clay tile remains on the historic neighbours.

## 6. Ground

On the Stare Nalewki side use a deep shopfront rhythm and a taller
bronze-and-granite main doorway. Keep the curve clean at the corner and
the existing Stare Nalewki pavement and tram traces clear. The quieter
return has a blind service bay pending a current view of the secondary
entrance and garage.

## 7. Night and hours

Night check: no night photo (searches found evening design visualizations and daytime photos of the installed stone), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main Stare Nalewki entrance behind dark granite | warm neutral | dusk to dawn | kit_lobby |
| stairwells | slim glazing stacks on inner circulation faces | subdued warm white | dusk to dawn | kit_stair_strip with flats_warm |

By day and in rain: Low west sun picks out the limestone curve along Stare Nalewki. After dark, wet cobbles catch the warm entry glow and scattered occupied flats.

## 8. Detail level and budget

L2 triangle budget 2300. The pre-build estimate is 2078 triangles,
including the curved shell, patio and tiers. Review the top and both
orbit rings against the contractor and developer evidence as well as the
older local tiles.

```sh
python3 -I tools/facade_budget.py casement:110 loggia:48 panes:56 shopfront:8 lesenes:8:10 shade:26 canopy:1 --base=520 --budget=2300
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | faceted curved prism | 63 × 37 m overall, 12.8 m to first terrace | Długa and Stare Nalewki corner | M_STONE limestone | Continuous stone street arc |
| first terrace | set-back flat prism | 2.1 m back, top at 16.0 m | above street body | M_STONE stone and grey deck | First break in elevation |
| upper terrace | set-back flat prism | another 2.3 m back, roof at 19.2 m | above first terrace | M_STONE stone and muted green deck | Smaller flat roof |
| patio | open court and wall ring | provisional 11 × 9 m | within the middle of the plan | M_STONE | Light to inner facades |
| bays | kit_lesenes, kit_casements and kit_loggia | four street rows and two stepped rows | around limestone street fronts | M_STONE and M_PANE | Deep vertical frames |
| base | kit_shopfront and kit_lobby | 3.2 m storey | pavement and main door | M_STONE granite and M_PAVILION | Shops and entrance |
