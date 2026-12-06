# Jagiellońska 23–27 and the Solidarności corner

## 1. Identity

A low two-storey property office at no. 23, a smaller pitched range at no. 25, the exposed Ahrens tenement shell at no. 27 and a taller corner house form the west front. The corner is warm grey and ochre. In the 3D capture no. 27 has a pale plaster front and raw brick rear. The model depicts that exposed interior. [Heritage inventory and older front photos](https://lapidarium.fundacja-hereditas.pl/index.php/2021/08/27/kamienica-ul-jagiellonska-27/)

## 2. Massing

From the avenue towards Kłopotowskiego, follow the four mapped street-front parcels. The broad corner ring and deep no. 27 are different houses. Keep the corner court open and the full masonry shell of no. 27 open to the sky. The property office is the final whole frontage on this side before the cutoff.

3D check: refs/jagiellonska/3dtiles/jagiellonska_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py 552,-2158,653,-2046 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Solidarności corner street and avenue ranges | 39 × 35 m, 947 m², h 20.8 m. LoD2 mostly 26 m | Seven visible levels with ochre accents, a charcoal low-pitch main lid and a long light end along the avenue | fixed: 23.6 m main eave, 25.9 m ridge |
| Inner corner return | Same 29-point outline | Short return toward the adjacent walled court and an open pocket at its foot | fixed: preserve the recess and lower grey cap |
| Jagiellońska 27 | 24 × 38 m ring envelope, 856 m², h 17.5 m tag. LoD2 19, 26 and 28 m | Six principal rows, cream street plaster and a raw brown-red rear. The wider south orbit shows a roofless shell just off Solidarności | fixed: 23.6 m street wall and stepped 21.9–22.6 m yard walls with empty openings |
| No. 27 court | Interior of the mapped solid ring | Open interior visible through the ruined shell | fixed: thick exposed masonry and only narrow wall heads above the void |
| Jagiellońska 25 | 25 × 13 m, 311 m². LoD2 14 and 16 m | Low three-level brown range with charcoal roof slopes | fixed: 12.1 m walls and 15.9 m ridge |
| Jagiellońska 23 | Named 239 m² shell. LoD2 10 m | Detached pale two-level office with a shallow dark roof | fixed: 8.0 m eave, 10.0 m crest |
| part at 562, -2124 | h 4.3 m (LoD2), 6 corners, 16 x 6 m, 89 m2 | Low detached range west of the corner shell | not ours: rear fixture |
| part at 570, -2052 | h 4.3 m (OSM tag only), 4 corners, 16 x 4 m, 58 m2 | Low rear strip | not ours: detached yard part |
| part at 572, -2117 | h 4.3 m (LoD2), 4 corners, 5 x 3 m, 15 m2 | Small court fixture | not ours: freestanding |
| part at 605, -2094 | h 4.3 m (LoD2), 4 corners, 10 x 5 m, 48 m2 | Shallow low roof alongside no. 27 | not ours: service shed |
| part at 619, -2058 | h 4.3 m (LoD2), 5 corners, 15 x 12 m, 184 m2 | Low rear garage | not ours: garage parcel |
| part at 628, -2067 | h 4.3 m (LoD2), 8 corners, 15 x 13 m, 185 m2 | Rear volume behind property office | not ours: behind the frontage |

## 3. Facade

Street faces from northwest to southeast use `[1, 1, 1.2, 1, 1, -0.60, 1.2, 1, 1, 1]` on the corner, `[1, 1, 1.18, 1.34, 1.18, 1, 1]` at 27, `[1, 1, 1.2, 1, 1, 1.1, 1]` at 25 and `[1, 1, 1.2, 1, 1]` at 23. Group the avenue return as `[1, 1, 1, -0.7, 1, 1, 1.15, 1, 1]`. Use single and paired sashes with `Bars.MULLION`; mark the corner’s ochre balcony bands and the wide opening at no. 27. The seven axes at no. 27 are apertures in masonry. The rear has six axes around a blind break, and the south party wall has four in the exposed zones.

## 4. Roof

The top and east orbit show the shallow, dark corner roof with a light end, no. 27’s open interior inside the pale wall heads and an isolated grey pitched roof at no. 25. The much lower office retains its shallow roof and yard separation.

## 5. Colour and material

Wall ochre-grey `#beb29c` at the corner, muted cream `#cbc3b2` and brick `#a16f59` at 27, brown-plaster `#a59885` at 25 and ivory `#c9c0ac` at 23. Use accent `#766a5e` and warm white frames `#eee9db`. Roof charcoal `#5d626c` and light weathered brick at the exposed wall heads, using M_STONE and M_PANE.

## 6. Ground

Keep the sloped sidewalk and small gaps between the office and no. 25. Preserve the yard pass-throughs and ordinary collision around the block perimeter.

## 7. Night and hours

Night check: no night photo (available imagery faces other parts of the street), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | street-side entry stack in the corner building | muted warm white | all night | kit_stair_strip and a warm kit_crown_band landing |

By day and in rain: Light from the east catches the ochre façade. Wet pavement picks up warm entrance and window reflections.

## 8. Detail level and budget

L2 triangle budget 3750. The pre-build estimate is 3404 triangles, including all massing and the proposed facade pass. A block-size exception covers the separate properties in this stretch. Phase 1 uses the top and orbit comparisons. Phase 2 uses the day, dusk, night and late-night closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:146 casement:42 panes:95 balcony_run:16 gateway:3 shade:20 chimney:12 --base=670 --budget=3750
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| corner | stepped shallow-hip ranges | 35 m street run, 25.9 m high | Solidarności | M_STONE plaster and charcoal | ochre corner and open recess |
| shell | perforated masonry walls | 24 × 38 m, 21.9–23.6 m high | no. 27 | M_STONE plaster and brick | roofless interior and empty openings |
| low | two detached ranges with pitched roofs | 10.0 and 15.9 m high | nos. 23 and 25 | M_STONE plaster and grey felt | lower step |
| faces | kit_casements, kit_gateway, kit_balcony_run | two to seven levels | street and courts | M_STONE and M_PANE | individual front rhythms |
