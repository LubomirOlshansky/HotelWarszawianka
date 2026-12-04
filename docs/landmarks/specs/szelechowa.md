# Kamienica Mikołaja Szelechowa

## 1. Identity

Waldemar Piotr Fedders's 1912–13 tenement at Aleje Jerozolimskie 85 has
a warm yellow classical façade, two projecting pedimented bays, a stone
loggia above the ground floor and a simplified postwar attic. This is the
tenement on the avenue. Its runtime key is `mikolaja_szelechowa`.
[National Heritage Institute](https://zabytek.pl/pl/obiekty/zabytek?inspire_id=PL.1.9.ZIPOZ.NID_N_14_BK.185121&rejestr=rejestr-zabytkow)
[Warszawa 1939 archive](https://www.warszawa1939.pl/obiekt/jerozolimskie-79)

## 2. Massing

3D check: refs/szelechowa/3dtiles/szelechowa_top.png 2026-12-01

The supplied and retried 2026-12-04 top and orbits show coarse terrain at
No. 85. The May 2026 Mapillary sequence resolves the street façade, the
attic step and the abutting blocks. The rear roof volumes and one surviving
light court use a provisional reading of the named outline and building
history. The original rear wings were partly demolished. The front runs
east-northeast from (−1615.9, 754.8) along (0.944, −0.329).

Survey: `python3 -I tools/massing_parts.py -1635,725,-1550,805 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Avenue range and projecting ends | Named 21-corner outline at −1592, 768, 37 × 34 m, 1147 m². h 17.5 m and no usable GUGiK cover over the house | Tiles coarse. May 2026 Mapillary shows six levels including the base and attic, with tall lower storeys. Six at 3.2 m give 19.2 m before the tall storey allowance. Two shallow forward bays stand above the ground floor | fixed: 21.5 m street eave, 22.75 m central attic edge, two shallow projecting bays and ridge to 24 m |
| Return wings and light court | Inside named outer ring. Multipolygon cutouts are absent from the baked outer ring | Tiles coarse. Published history records two original courts and demolished rear wings. Street photos show a long blind end against the partly open west seam | differs: one open inner well and shallow pitched returns are a provisional surviving layout |
| Rear cross-range | South edge of the named outline near −1592, 783 | Tiles coarse. OSM separates a short range behind it. The current pitch is obscured | differs: retain named rear edge, with lower eaves at 19.8 m and a dark grey shallow ridge |
| Part at −1589, 786 | 9 corners, 19 × 7 m, 108 m², h 14.2 m, no GUGiK roof | Tiles coarse. OSM marks a low abutting shape beyond the back of the named ring. Parcel ownership and current roof form are unresolved | not ours: leave the separate rear shell until ownership and height are confirmed |
| No. 87 at −1625, 779 | 12 corners, 692 m², h 24.1 m, GUGiK about 27 m | Tiles coarse. Mapillary shows the separate taller grey office west of the end wall | not ours: No. 87 is a separate office block |
| Bridge at −1617, 762 | 6 corners, 70 m², h 17.5 m over min-height 3.3 m | Tiles coarse. At the seam between the grey block and the plastered blind end | not ours: mapped bridge on the western property |
| No. 83 at −1559, 766 | 19 corners, 421 m², h 17.5 m, GUGiK mostly 23 m | Tiles coarse. Mapillary shows a separate cooler grey frontage east of the yellow façade | not ours: adjoining avenue building |
| Rear part at −1582, 803 | 8 corners, 448 m², h 15 m, GUGiK bands from about 6 to 24 m | Tiles coarse. Distinct roof cluster farther south in the yard | not ours: separate courtyard property |

## 3. Facade

The May 2026 Mapillary frame `photos/map_2015431632697634.jpg` shows a
narrow outer stack and a broad stone oriel at each end. Give each end
the `kit_rhythm` `[0.85, 1.35]`, read from the corner toward the centre.
The centre has six narrow openings in three pairs with two blind
pilaster gaps. Use `[1, 1, -0.75, 1, 1, -0.75, 1, 1]` there. Eight
smaller openings form the first-floor arcade. Draw its continuous low
stone rail, with individual balconies stacked on the outer axes. Tall
casements with crossbars fill the middle floors, oriel windows have
wide three-part sashes, and smaller openings sit below the attic edge.
The west party wall is mostly blind. Keep the temporary advertisement
absent and use simple panes on the court walls.

## 4. Roof

The street photos show a stepped upper silhouette, a shallow grey roof
set back behind the attic edge and two small pedimented projections.
Retain a low grey ridge along the street range. Use secondary grey
pitches at the return wings and cross-range. The top capture gives no
usable count of roof openings, so chimney positions remain for review
against a sharper aerial.

## 5. Colour and material

Wall warm straw plaster `#e4cf8e`, accent dusty red-brown plinth
`#9c654f`, and ivory frames `#fff5dd`. Use darker yard plaster
`#c1ac8a` and a subdued grey roof `#666568`. M_STONE supplies the
plaster, roof and ledges. Use M_PANE for residential glazing.

## 6. Ground

The street base has high rectangular openings and the low red-brown
stone foot seen in the May 2026 sequence. Keep the entry and the shop
openings recessed. Limit any shop text to original fictional lettering.
Collision follows the mapped outer shell, with the court clear.

## 7. Night and hours

Night check: no night photo (searches by full name and address found daylight views), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | inside the entrance, facing the first court | muted amber | dusk to dawn | kit_stair_strip |
| lobby | glazed upper panel above the avenue entrance | warm cream | dusk to dawn | kit_crown_band with M_PAVILION glazing |

By day and in rain: The pale pediments and first-floor loggia catch low light obliquely along the avenue. In rain the gate glazing and individual flats reflect in short patches along the pavement.

## 8. Detail level and budget

L2 triangle budget 2175. Before build, the estimate is 1948 plus the
eight-opening arcade's 52 triangles, for 2000 total. Check the rear and street
roof joins before the four-sided facade and night sheet.

```sh
python3 -I tools/facade_budget.py tenement_window:14 casement_dressed:42 panes:95 balcony_run:14 oriel:2:4 gateway:1 shopfront:3 lesenes:1:14 shade:12 chimney:6 arcade:1:8 --base=440 --budget=2175
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street range | shallow hipped rectangular range | 33.5 m frontage, 21.5 m eave | Jerozolimskie | M_STONE straw plaster and grey roof | Six levels and attic step |
| court wings | two returns and rear range | 19.8–21.5 m eaves | within named outer ring | M_STONE buff plaster | Open light well |
| oriels | raised projecting bays with pedimented tops | about 4 m wide each | outer avenue groups | M_STONE straw plaster | Paired projections |
| window groups | kit_tenement_window and kit_casements | ten axes | street and court | M_PANE and M_STONE ivory | Central bays and broad oriels |
| first floor | kit_arcade and kit_balcony_run | one central row and outer stacks | avenue | M_STONE shade and stone | Balcony and loggia rhythm |
| base | kit_gateway, kit_shopfront and glazed overlight | ground floor | avenue | M_STONE red-brown and M_PAVILION | Gate light and plinth |
