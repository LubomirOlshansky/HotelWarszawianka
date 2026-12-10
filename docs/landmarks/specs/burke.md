# Oficyna Burkego

## 1. Identity

The 1900 timber outbuilding at Kawęczyńska 26 is the low dark wing inside the lot. A grey lean-to rises against a taller brick party wall; small light-painted sashes interrupt the horizontal boards. The [National Heritage Institute record](https://zabytek.pl/pl/obiekty/g-281605) identifies the registered building as timber. The 2021 Mapillary courtyard glimpse is `refs/burke/photos/map_272417087896648.jpg`.

## 2. Massing

3D check: refs/burke/3dtiles/burke_top.png 2026-12-01

Surveyed with `python3 -I tools/massing_parts.py 2096,-2550,2170,-2480 --heights`. The named strip lies on the southwest side of the taller brick building. The pitch rises across the 5.8 m width.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Timber outbuilding at 2131, −2516 | 7.6 m tag, six corners, 25 × 6 m, 147 m² | Two timber levels, low edge facing the courtyard and one continuous grey slope up to the party wall | fixed: 5.7 m low eave and 7.5 m at the brick wall |
| Frontage roof vent | No separate mapped part | Small pale stack near the south portion of the roof | fixed: one short pale vent above the dark grey slope |
| Part at 2138, −2513 | 14.2 m, 196 m² | Four-storey brick body attached at the high roof edge, taller gable and its own pitched roof | not ours: different tenement footprint |
| Part at 2120, −2506 | 17.5 m, 127 m² | Tall freestanding brick wing opposite, with about five storeys and a grey roof | not ours: opposite court wall |
| Part at 2100, −2511 | 10.9 m, 333 m² | Lower older masonry range to the west, across the courtyard | not ours: adjoining street frontage |
| Part at 2110, −2520 | 4.3 m, 80 m² | Small strip at the lane edge, visually part of the court boundary | not ours: outbuilding across the court |
| Part at 2117, −2493 | 4.3 m, 17 m² | Small rear court addition south of the tall wing | not ours: detached lean-to |
| Part at 2160, −2527 | 4.3 m, 332 m² | Broad low block through trees on the far side of the brick building | not ours: detached garage |

## 3. Facade

The street-facing short end is mostly blind with a single upper sash `[-1.2, 0.8, -1.2]`. The courtyard frontage uses `[1, 1, 1.1, -0.9, 1, 1, 1]` for the six paired white sash axes and central door break. Its last openings remain an estimate where trees hide the lower wall. Sparse horizontal shade lines suggest the timber courses. The masonry party face stays blind.

## 4. Roof

The top view shows one continuous weathered charcoal plane facing southwest. The taller slate-like roof along the high side belongs to the brick tenement. An isolated accessible roof photo would confirm the small vent's exact position.

## 5. Colour and material

Wall weathered dark timber `#584941`, accent muted masonry-red `#8d6753`, window frames faded buff `#c6bdae`. The roof uses `#65636a`. Use M_STONE for the opaque geometry and M_PANE for small sash panes.

## 6. Ground

Keep the entrance in the timber courtyard side behind the existing street fence. Preserve the passage between the two sides of the courtyard. Use only a plain house number if a readable sign is needed.

## 7. Night and hours

Night check: no night photo (heritage archive and address searches showed daytime orbits and courtyard photos), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | — | — | — | Only sparse warm residential panes are planned |

By day and in rain: Low west light catches the board face over the masonry base. Wet slabs keep faint reflections from the courtyard and lit panes.

## 8. Detail level and budget

L2 triangle budget 400 from 364 planned triangles. Use the full count only once the hidden courtyard bays have been verified.

```sh
python3 -I tools/facade_budget.py casement_dressed:20 panes:6 gateway:1 --base=100 --budget=400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| timber | narrow prism and pitched wedge | 25 × 5.8 m, 5.7–7.5 m high | on the court side of the tall brick wall | M_STONE dark timber and grey felt | Long single-slope outbuilding |
| vent | short rectangular stack | about 0.65 m high | southern roof area | M_STONE pale mortar | Small roof landmark |
| bays | kit_casement with cross bars | two levels | end and court walls | M_PANE with pale frames | Paired timber-house windows |
| door | kit_gateway square | one narrow opening | courtyard | M_STONE warm brick | Recessed doorway |
