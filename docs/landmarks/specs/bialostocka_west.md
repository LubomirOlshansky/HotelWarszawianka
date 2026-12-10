# Białostocka 4, 6 and 8

## 1. Identity

Three street houses sit across from the station and its retail wing. No. 4 is the former Cymerman house with a deep walled court and a decorated front. The later nos. 6 and 8 read as separate plain pale blocks with balcony stacks and individual grey roof seams. [No. 4 history](https://varsavianista.pl/index.php/2021/04/09/kamienica-ul-bialostocka-4/), [street history](https://www.twoja-praga.pl/praga/ulice/2044.html)

## 2. Massing

Use the four mapped rings for the three properties. The 799 m² ring at no. 4 encloses a sky-open court. No. 6 has a short street bar and a narrow independent range on a wall of the no. 4 courtyard. Stop at the gap before the school grounds. Preserve the existing nos. 68 and 70 models at Targowa and the station opposite.

3D check: refs/bialostocka/3dtiles/bialostocka_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 904,-2240,984,-2151 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 6 street range | 310 m², h 17.5 m, LoD2 20–21 m | Six apparent apartment levels in pale render under shallow charcoal slopes | fixed: 18.6 m eave with 21.0 m ridge |
| No. 6 near yard range | 102 m², h 17.5 m, LoD2 20–21 m | Narrow stepped grey wing next to the court, visible above the surrounding lower ranges | match: 19.2 m deck with short rise to 20.5 m |
| No. 4 street range | 42-point shell, 24 × 34 m, 799 m², h 14.2 m. LoD2 17–19 m | Five visible levels below a shallow dark-grey roof with a pale edge | fixed: 16.0 m wall and 19.6 m crest |
| No. 4 court wings and back | Same solid mapped shell, inside 17–19 m bands | Three narrow roofs wrap the uncovered court, raw brick against no. 68 and a pale courtyard side | fixed: court opening, wing eaves 15.8 m and ridges 18.7 m |
| No. 8 | 285 m², h 14.2 m, LoD2 17 m | Five levels. Street wall ends at trees with charcoal shallow roof | fixed: 16.0 m eave and 17.8 m ridge |
| part at 958, -2159 | h 7.6 m (LoD2), 27 corners, 60 x 31 m, 1399 m2 | Lower workshop and yard ranges behind no. 4 | not ours: separate from the dwelling shell |
| part at 930, -2153 | h 4.3 m (OSM tag only), 5 corners, 6 x 2 m, 14 m2 | Small detached rear service outline | not ours: service part |
| part at 974, -2188 | h 4.3 m (LoD2), 11 corners, 26 x 5 m, 133 m2 | Low yard roof east of the block | not ours: separate low court range |
| part at 925, -2153 | h 3.5 m (OSM tag only), 5 corners, 6 x 4 m, 24 m2 | Small rear shed | not ours: far side of rear lane |

## 3. Facade

Use `[1, 1.1, 1, 1.35, -0.42, 1, 1.1, 1]` at 4 with a stone gate and projecting iron balconies. Use `[1, 1.2, 1, 1, 1.2, 1, 1]` at 6 and `[1, 1, 1.2, 1, 1.2, 1, 1]` at 8, with simple paired sashes and shallow balcony stacks punctuating the plainer fronts. Use `kit_tenement_window` where masonry heads read at no. 4, lean casements with `Bars.MULLION` at nos. 6 and 8, and plain panes in the rear court. Fit the gate at the photographed opening in no. 4’s base.

## 4. Roof

All three street decks appear charcoal with shallow ridges and repeated small vents in the top view. The three court slopes at no. 4 wrap open air. Preserve the change in ridge and parapet height where nos. 6 and 8 meet.

## 5. Colour and material

Wall `#b5ac9e` at 4, `#cbc7bb` at 6 and `#c3bcb0` at 8. Accent weathered brown stone `#786a5d` and frame ivory `#ede8dd`. Roof `#5a5d66`. Use M_STONE and M_PANE.

## 6. Ground

Keep the alignment against the station pavement and room in the passage through no. 4. No. 8’s outer end remains clear of the trees and school path.

## 7. Night and hours

Night check: no night photo (available street views of the row were daytime), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | western stone gate and its narrow stair bay at no. 4 | warm white | all night | kit_stair_strip and a warm kit_crown_band landing |

By day and in rain: The late sun catches the exposed end of no. 8. Wet paving reflects isolated warm flats and the light near the gates.

## 8. Detail level and budget

L2 triangle budget 3250. The pre-build estimate is 2914 triangles, including all massing and the proposed facade pass. A block-size exception covers the separate properties in this stretch. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:92 tenement_window:30 panes:90 balcony_run:16 gateway:3 shade:12 chimney:10 --base=530 --budget=3250
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| cymerman | four narrow ranges around a court | 24 × 34 m, 19.6 m high | no. 4 | M_STONE plaster, brick and charcoal | undivided street wall, open court |
| infill | separate street and yard volumes | 17.8–21.0 m high | nos. 6 and 8 | M_STONE pale plaster | stepped skyline |
| faces | kit_tenement_window, kit_casements and kit_gateway | five to six rows | street and courts | M_STONE and M_PANE | changing front rhythms |
