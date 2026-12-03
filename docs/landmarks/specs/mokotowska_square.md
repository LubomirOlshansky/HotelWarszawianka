# Mokotowska Square

## 1. Identity

Mokotowska 49 is the seven-level former Metalexport office between Krucza and Mokotowska. Three great window fields face each street, a long pale stone grid faces the south passage, and a blue-grey glazed projection faces the northern court. A light mechanical screen stands inside the flat gravel roof. The 2011 refurbishment determines the appearance. [Deka property profile](https://www.deka-stars-poland.pl/factsheets/Deka_Factsheet_Booklet_Warschau_2021.pdf#page=7), [Museum of Warsaw](https://kolekcje.muzeumwarszawy.pl/pl/obiekty/15530/)

## 2. Massing

Use the named outline from `centrum.json` for replacement. Simplify the shallow pier notches into the street planes. From the southwest corner (−278.7, 1086.4), the long frontage runs almost due east. The trapezoid is wider along the northern court than along the south passage.

3D check: refs/mokotowska_square/3dtiles/mokotowska_square_top.png 2026-12-01

Survey: `python3 -I tools/massing_parts.py -301,1035,-201,1100 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main Mokotowska Square office | Named 185-corner shell, 72 × 38 m envelope, 1538 m² total, OSM h 24.1 m. Main LoD2 roof band about 29 m over 1139 m² | Pale tapered slab, glazed shops below six office rows. Seven levels × 3.7 m plus tall base and roof coping. Brown-grey flat gravel deck | fixed: use the street splay and a 28.1 m roof edge |
| Krucza low wing | Northwest leg of the named outline, separate LoD2 run near −279, 1058 with main roof band about 12 m over 202 m² | Tall ground opening and one clear upper window band. Dark flat roof abuts the pink block to the north | match: keep the 12.0 m wing and its short return |
| Mokotowska infill | Small northeast spur of the named ring beside −222, 1058 | Narrow glazed seam with about five visible rows, below the stone office rim, against the pitched tenement | fixed: keep the stepped connection, flat to 22.0 m |
| Northern glazed projection | Main north edge and shallow recesses in the outline, no separate height | Blue-grey wall projects over the court for roughly 42 m. Its shallow silver roof stops below the main parapet | fixed: model a distinct 26.1 m shoulder about 3 m out from the main wall |
| Roof screen | Scattered high points inside the main LoD2 roof band | Long pale open screen pulled well back from both street ends, with a notch near the east end and brown-grey deck outside | fixed: build the open stepped screen to 31.2 m |
| Roof plant | Within main roof band | Silver equipment in an open installation with a dark floor, including two long banks and a smaller east group | fixed: group the roof plant inside the screen |
| Pink Krucza slab at −286, 1037 | 681 m², h 24.1 m and LoD2 roof bands about 27 m | Taller pink and grey slab extends north from the low connector, with a separate flat roof | not ours: the north block on Krucza |
| Tenement at −219, 1055 | 156 m², h 20.8 m and LoD2 bands 23–24 m | Pale pitched or folded grey roof over the adjoining Mokotowska building and curved courtyard range | not ours: historic frontage and courtyard range north of the infill |
| Glass office to the south | Outside survey box, across the passage | Independent glass building with a rounded corner and a dense rooftop plant deck | not ours: the office across the passage |

## 3. Facade

Read the Krucza end from face088 and the east and passage fronts from h300 and the Mapillary approach photos. Keep the tall shop base and six full office rows. Use `kit_rhythm` at Krucza with `[1, 1.08, 1]` and Mokotowska with `[1, 1.08, 1]`. Use the centre of each field for a three-light `kit_casement` with `Bars.THIRDS`; the wider masonry piers belong between fields. The separate Mokotowska infill has one narrow field. The low Krucza wing has `[-0.22, 1, 1, 1, -0.22]`, with upper glazing above the wide ground opening.

Along the south passage use 14 fields in two banks flanking a slightly wider entry axis, with the end piers taking up the blind margins. Use `kit_rhythm` `[-0.3, 1, 1, 1, 1, 1, 1, 1.1, 1.1, 1, 1, 1, 1, 1, 1, -0.3]`. The framed `kit_lobby` takes the two middle shop bays and the office row immediately above them, with a shallow canopy and warm vertical light strips. A thin stone reveal frames the office windows. Use the long glazed northern court field for a lean `kit_curtain` and plain panes at the rear returns. Shade the shop heads and the pale roof rim with `kit_shade`.

## 4. Roof

`refs/mokotowska_square/3dtiles/mokotowska_square_top.png` shows the brown-grey gravel and pale rim on four sides. Leave the deck exposed at both street ends. The pale plant enclosure occupies about 45 × 13 m, beginning about 8 m in from Krucza. It is open at the top with a notch near its east end. Group the silver equipment as two broad banks and a shorter eastern box. The annexes have their own dark flat decks. The blue-grey north projection has its own narrow roof.

## 5. Colour and material

Wall limestone is warm ivory `#d8d2c5`. The accent is slate blue-grey `#687b88` on the north projection and spandrels. Window frames are dark grey-green `#354b4a`. Keep the flat roof warm gravel `#756a62`, use `#5e6264` on the low wing and silver-grey `#b3b9b9` on the plant. Use shared M_STONE, M_PANE, M_PAVILION and M_LAMP.

## 6. Ground

Keep the Krucza shop line, the Mokotowska infill and the open passage between the offices. The main entrance is under shallow glass over the south passage. Set back the glazed doors between the stone piers. Collide on the walls and wing returns. Preserve the clear paving in front of the entrance.

## 7. Night and hours

Night check: no night photo (modern twilight gallery images are indexed but the photo host blocks local retrieval), family default

Family: office tower, edge and crown

Profile: office_rows

Contemporary leasing photos identify warm light strips on the stone entrance piers and a bright glazed lobby. The archival Metalexport neon belongs to the earlier building. [Deka and Savills building gallery](https://mokotowska-square.pl/pl/index.html), [Savills leasing gallery](https://search.savills.com/property-detail/3c1ec1d7-b4df-4df9-9711-a3eb39f9e36e)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| edges | vertical strips beside the south entrance glazing | warm white | dusk to dawn | kit_edge_line |
| lobby | recessed two-level entrance on the south passage | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low light warms the Krucza stone. The long court glass reflects the sky and rain picks up narrow warm lines and the lobby glow at the south entrance.

## 8. Detail level and budget

L2 triangle budget 3000. The 2702-triangle plan includes six rows across 20 street fields, courtyard glazing, shop glass, roof masses and entrance lighting. Review the top and the four sides in phase 1, then the day, dusk, night and dead-of-night facade sheet in phase 2.

```sh
python3 -I tools/facade_budget.py casement_dressed:120 panes:80 shopfront:20 curtain:1:180 shade:18 canopy:1 --base=490 --budget=3000
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| slab | tapered prism | about 69 × 20 m, top 28.1 m | between Krucza and Mokotowska | M_STONE ivory and gravel | Long stone bar with splayed ends |
| wing | stepped prism | about 13 × 17 m, top 12 m | north along Krucza | M_STONE ivory and slate | Low connector below the pink neighbour |
| infill | polygonal prism | about 8 × 10 m, top 22 m | northeast beside Mokotowska | M_STONE pale stone and slate | Narrow step down to the tenement |
| court | flat prism and kit_curtain | roughly 42 × 3 m projection, top 26.1 m | north face | M_STONE slate blue and M_PANE | Dark glazed court shoulder |
| plant | open stepped screen and plain boxes | about 45 × 13 m, top 31.2 m | inside the main roof edge | M_STONE silver-grey and dark grey | Tall pale enclosure and silver plant |
| streets | kit_casements and kit_shopfront | six office rows and tall ground level | both ends and south frontage | M_STONE and M_PANE | Tall tripartite fields and shop bases |
| entry | kit_canopy, kit_lobby and kit_edge_line | two-level entrance, twin warm strips | south passage | M_STONE, M_PAVILION and M_LAMP | Glazed lobby under the canopy |
