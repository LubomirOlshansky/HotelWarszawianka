# Arte Praga

## 1. Identity

Arte Praga is the eight-storey apartment block at Markowska 10, south of Koneser. Its white corners, muted plum wall fields, projecting white balcony stacks and pale gravel roof stand above the parking courts. The Mapillary sequence in `refs/arte_praga/photos/` shows the plum wall and ground-floor shops. [Development photo and address](https://www.dopoznania.pl/inwestycja/arte-praga-ul-markowska-warszawa)

## 2. Massing

3D check: refs/arte_praga/3dtiles/arte_praga_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 1392,-2197,1490,-2103 --heights`. Use the named stepped ring, which already contains the significant offsets on the Markowska end and the two long sides.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Arte Praga at 1440, −2148 | 27.4 m, 20 corners, 16 × 26 m, 369 m² | Storefront level and seven balcony levels, about 25.6 m at 3.2 m per storey, with a pale flat roof | fixed: 25.7 m deck, 26.12 m parapet |
| Inset lower level | Included in the named ring | Deep grey foot beneath the upper wall and balcony stacks, with glass at Markowska | fixed: inset the 3.2 m base by 0.3 m |
| Roof equipment | No separate shape | One central square housing and roughly ten lower dark vent groups across the gravel | fixed: main box to 27.2 m and spaced low vents |
| Part at 1401, −2195 | 17.5 m, 270 m² | Lower residential range across the lane to the northwest | not ours: separate housing |
| Part at 1410, −2173 | 4.3 m, 34 m² | Small roof in the paved lane area | not ours: outbuilding |
| Part at 1395, −2120 | 4.3 m, 10 m² | Low structure near the open ground | not ours: separate service part |
| Part at 1397, −2108 | 4.3 m, 60 m² | Low boundary building among courtyards | not ours: detached part |
| Long estate slabs | Beyond survey centres | Pale 5- and 11-storey housing visible beyond the trees | not ours: estate outside the lot |

## 3. Facade

On the Markowska short end (face059) the jogged footprint splits the rhythm into `[0.85, 1, 0.85]` for an edge stack and paired windows, `[-1]` for the plum stair panel, and `[1.5]` for the balcony stack. On the southeast parking front (face329), `[1, 1.5, 1.5]` and `[0.9, 0.9, 1.5]` follow the façade step. The northwest court side uses `[0.7, 1.4, 1]` and `[1.4, 1.4]` with the deeper loggia at the second group. On the partly screened northeast return use `[0.7, 1, 1, 1.4]` from the h240 orbit. Seven pale balcony storeys sit over the slate base. Group flat windows by apartment and light the Markowska stair separately.

## 4. Roof

Use the top view's stepped roof edge, pale grey-beige gravel and off-white parapet. Put the square lift housing toward the south part of the centre with ten small separate vent and stack groups over the rest of the deck. The perimeter stays nearly level.

## 5. Colour and material

Wall soft chalk `#d4d0c7`, accent dusty plum `#89566b`, window frames charcoal `#38373d`. Ground mass graphite `#626065`, roof gravel `#b5ada1`. Use M_STONE, M_PANE and pale solid balcony fronts.

## 6. Ground

Keep the paved corner entrance and recessed shops under the flats. A generic `PRACOWNIA` fascia can carry the plinth's fine shopfront strip. Trees and surface parking belong to the city.

## 7. Night and hours

Night check: no night photo (Markowska 10 and development searches showed day exterior or apartment interiors), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | tall narrow panel nearest the Markowska entrance | pale warm white | all night | kit_stair_strip under kit_night("glass_lantern") with an M_LAMP strip at the door |

By day and in rain: Southwest sun warms the chalk corners and gives white balcony fronts depth. After rain the stair door and a few lit flats reflect near the entry.

## 8. Detail level and budget

L2 triangle budget 2700 from 2420 planned triangles. Use bare casements on the repeating rows and reserve the allowance for roof equipment and balcony shapes.

```sh
python3 -I tools/facade_budget.py casement:112 panes:28 balcony_run:56 loggia:7 stair_strip:1:8 shopfront:2 shade:7 --base=450 --budget=2700
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | stepped prism | 26 × 16 m, 25.7 m deck | Markowska and parking side | M_STONE chalk | Compact apartment block |
| foot | inset base prism | 3.2 m, inset by 0.3 m | below white walls | M_STONE graphite | Continuous recessed foot |
| roof | pale flat cap and plant boxes | tallest point 27.2 m | roof and lift housing | M_STONE gravel and charcoal | Stepped silhouette and visible rooftop |
| windows | kit_casement and kit_panes | seven residential rows | all sides | M_PANE charcoal frames | White and plum bays |
| balconies | kit_balcony_run and kit_loggia | seven levels | in counted stacks around the footprint | M_STONE light solid rails | White projecting balcony edges |
| shops | kit_shopfront | two ground bays | at Markowska | M_PANE recess and graphite frame | Recessed shops |
