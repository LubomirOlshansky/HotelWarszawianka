# Pałac Brzozowskich

## 1. Identity

The 1882 palace by Bronisław Żochowski-Brodzic hides behind the Bracka
street frontage. A long strip of weathered stone closes the east side
of the tree-filled court. A central carriage porch and two smaller
terraces articulate its entrance, while two projections and their
cross hips face the narrower service yard behind.
[Polskie Zabytki site survey and courtyard photos](https://www.polskiezabytki.pl/m/obiekt/7849/Warszawa_-_Palac_Brzozowskich/)

## 2. Massing

3D check: refs/brzozowski/3dtiles/brzozowski_top.png 2026-12-01

The supplied source manifest dates this capture 2026-12-04.
Survey: `python3 -I tools/massing_parts.py -503,167,-417,245 --heights`.
The court facade runs approximately 44 m south-southeast from
(−473.2, 184.1). Preserve the step from the narrow 14 m middle into
deeper rear end bays. The mass stops at the boundary with each taller
neighbour. The low carriage porch and balconies are booked for facade
work, leaving the court open at this stage.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Palace main range | Named 25-corner strip, 668 m², h 14.0 m, LoD2 bands 17 and 19 m | Three principal tiers including raised base and regular upper openings, roughly 11 m at 3.7 m per level before the raised plinth and high ceiling allowance. Long light-grey hipped roof under the neighbouring eaves | fixed: main eave 14.8 m and ridge 18.8 m, with the roof ridge aligned to the long wings |
| North and south rear risalits | End projections in the same outline, with shallow bowed centres | Two shallow projecting heads above the rear stone face, each with a small transverse roof. The south end disappears partly behind the larger block | fixed: retain both rear projections and their cross hips |
| Court roof breaks and porch | No separate mapped volumes | Green-grey central cross-roof, smaller green patch at the south end and a low stone carriage porch below the central bay | fixed: model the two roof breaks, with the low portico reserved for facade work |
| Kamienica Zofii Kiersnowskiej at −442, 235 | h 17.5 m, 2589 m², LoD2 20–28 m bands and a higher crown | Multi-wing block tight against the south end, higher than the palace and closing the south court | not ours: Bracka 18 keeps its existing whole-building model |
| East range at −434, 194 | h 14 m, 525 m², LoD2 16–18 m in measured bands | Parallel darker roof and pale walls beyond the narrow service court | not ours: separate tenement ranges to the east |
| Low northeast part at −444, 169 | h 10.9 m, LoD2 8–10 m | Lower roof volume beyond the palace's north end | not ours: beyond the yard |
| North and northwest block at −490, 176 | h 10.9 m, 1334 m², LoD2 20–21 m over main roofs | Taller complex with zinc roofs and light walls wrapping the north side | not ours: belongs to the surrounding city block |
| Southwest yard part at −486, 211 | h 3.6 m, 73 m², OSM only | Low court structure among trees, with limited visibility from the orbits | not ours: outside the named outline |

## 3. Facade

Use a provisional court-front `kit_rhythm` of
`[1.2, 1, 1, 1, 1.45, 1, 1, 1, 1.2]` from north to south. The centre
aligns with the carriage entrance and the outer groups have smaller
stone terraces. Give the two principal sash bands cross bars, with
pediment heads on the taller ceremonial windows and lintels above.
Below them use smaller windows within the stone base. Three
balustraded runs read as the side terraces and the porch top.
The rear has sparse end windows at the bowed risalits and a regular
grid in its recessed middle. The courtyard photos establish the
portico and flanking terraces. Trees and neighbours screen the full
court front in the 3D views, so the nine axes remain an estimate.

## 4. Roof

The top view `refs/brzozowski/3dtiles/brzozowski_top.png` shows a long
pale zinc hip, two rear cross hips, a green-grey central cross-roof
on the court side and a smaller green sheet at the south abutment.
There are about seven readily visible chimney or vent features
along the interior roof slopes. Use the main zinc shades of the
surrounding block with enough tonal separation to see the cross roofs.

## 5. Colour and material

Weathered warm-grey plaster `#b3aa9b`, darker ashlar base
`#80796d`, ivory sashes `#ebe7dc` and blue-grey glass `#596573`.
Use pale zinc `#90989e` with a green-grey patch `#728e84` and slightly
darker rear hips. M_STONE for wall and roof, M_PANE for sashes.

## 6. Ground

The west face fronts a private court entered through the surrounding
street frontage. Four columns carry the carriage porch roof and its
terrace. The court steps and porch share a narrow solid footprint
beside the existing building wall. The open ground and vegetation stay
in place.

## 7. Night and hours

Night check: no night photo (address and palace searches found daylight views of the private court), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | lower west court facade and carriage porch | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: The west stone catches the late sun between the trees. Warm reflected light stays near the entrance and on wet court paving at night.

## 8. Detail level and budget

L2 triangle budget 1450. The full estimate is 1280 triangles before the
build, with porch and roof allowances in the base count. Check the roof
against the top and orbit pairs before the facade pass, then the west
court and east service face at all four hours.

```sh
python3 -I tools/facade_budget.py tenement_window:18 casement_dressed:26 panes:28 balcony_run:3 gateway:1 shade:8 chimney:7 --base=380 --budget=1450
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | notched masonry prism | about 44 m long, 14–17 m deep, 14.8 m eave | within the Bracka block | M_STONE weathered plaster | Lower court palace between taller neighbours |
| roof | hip with two cross hips and green-grey breaks | 18.8 m ridge | long central range and rear bays | M_STONE zinc | Narrow pitched silhouette and articulated end roofs |
| windows | kit_tenement_window, kit_casements and kit_panes | three tiers including the base | court and rear | M_STONE and M_PANE | Stone heads and white sash groups |
| portico | kit_gateway, kit_balcony_run and four kit_column supports | main span about 7 m | central west court axis | M_STONE | Carriage entrance and terrace rhythm |
