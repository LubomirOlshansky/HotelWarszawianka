# Kamienica Petyskusa

## 1. Identity

The classicist corner house at Senatorska 27 and Wierzbowa 11 follows the bend in the road opposite Plac Teatralny. A cream, three-storey frontage with ground-level arches carries a long oxidised green roof, a triangular roof projection and the small chamfered corner pavilion. The silver hip behind it belongs to the tenement's courtyard annex. [PHN property brochure](https://www.phnsa.pl/sites/default/files/zalaczniki/phn_broszura_0.pdf#page=18), [Warsaw heritage inventory](https://www.mickiewicza.waw.pl/pdf/GEZ_ZalacznikDoZarzadzenia%2024_07_2012.pdf#page=380)

## 2. Massing

Use the named polygon in `centrum.json` to own the street range and the attached courtyard annex. The west hipped end starts around (−1164.4, −1041.2). Keep the two turns at the chamfer and the east end and stop at the party wall shared with Wierzbowa 9.

3D check: refs/petyskus/3dtiles/petyskus_top.png 2026-12-01

The prepared orbit set and recovered top are dated 2026-12-03. The map survey used `python3 -I tools/massing_parts.py -1174,-1082,-1040,-1014 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Petyskusa west wing and chamfered corner | Western part of the named 56-corner outline, 1769 m² overall, tagged 14.2 m | Tall ground arcade and two full rows above, roughly 5.2 + 2 × 3.7 m with a shallow cornice and wall head. Grey-green slopes and a broad hip at the west end | fixed: 14.0 m eave and 19.4 m ridge, with the chamfer carried through the roof |
| Wierzbowa wing and east return | Eastern part of the same outline. Its LoD2 run has roof bands at 17 and 19 m across both wings | Three storeys at the same level. The green ridge turns twice and carries a broad triangular roof projection over the Wierzbowa pavilion | fixed: join the wings at their turn, pitch the roof to 19.4 m and keep a 0.52 m projecting pavilion below its cross-gable |
| Court annex and neck | South projection in the same outline, about 14.5 × 11 m with a narrow neck | Three smaller rows, about 3 × 3.7 m, on ochre walls under a separate pale zinc hip. A short grey link meets the main range on the north and leaves open yards on both sides | fixed: give the annex 12.0 m eaves and a 15.4 m hip, with a narrow 13.1 m link |
| Kamienica Dmuszewskiego at −1041, −1029 | Separate Wierzbowa 9 outline, tagged 10.9 m, LoD2 roof at 17–19 m | Long grey-green roof continues past the joint to the east, over its own classicist frontage and rear wing | not ours: its shared party wall marks the end of this build |
| PURO Warszawa Stare Miasto at −1094, −1018 | Separate 1001 m² hotel outline, 14 m tag, older LoD2 bands at 8 and 26–28 m | Older aerial shows a white flat-roof office slab and a low adjoining deck south of the court | not ours: Canaletta 4 is the hotel parcel modelled separately |
| Former office wing east of Canaletta 4 | Separate LoD2 run centred at −1065, −1002, outside this survey box | Flat grey roof and a row of brick-toned bands beside the low office deck | not ours: city office at Canaletta 2 |
| Reformati and Teatr Wielki | Separate footprints across the west and east streets | Red-tiled monastery and the opera's large roofs flank the green street range | not ours: existing neighbours |

## 3. Facade

The Senatorska photographs show ten main axes between two wider angled panels. Use `[1.15, 1, 1, 1, 1, 1, 1, 1, 1, 1.15]` on the straight run with one axis `[1]` on each angled panel. A warm sand string course separates the shop arches from the pale office floors. The restaurant's central arches carry terracotta awnings. Give the two wide panels dark iron balconies.

The Wierzbowa face has sixteen axes with a projected gabled centre. Use `[1.15, 1, 1, 1, 1, 1.15, 1.1, 1.1, 1.1, 1.15, 1, 1, 1, 1, 1, 1.15]`. Allow room for three narrow axes `[0.9, 1, 0.9]` on the short return at Wierzbowa 9. Reuse four narrow axes `[0.8, 1, 1, 0.8]` on the Canaletta end. The lower office row has shallow lintels and the upper row ivory crossbars and shorter panes. The eastern end carries the third iron balcony. Use `kit_tenement_window` with round heads for the ground-level glazing, `kit_gateway` for the doors and sparse smaller panes on the court and annex.

## 4. Roof

`petyskus_top.png` shows long weathered green slopes on the main wings, meeting along a continuous bent ridge. Keep the west hip, the Wierzbowa triangle and the narrow return up against Wierzbowa 9. There are repeated small flush roof lights close to the lower part of each slope, with a few larger stacks near the junction and the green-to-zinc join. The annex's distinct zinc hip and capped neck remain visible over the court.

## 5. Colour and material

Use warm pale cream plaster `#dfd0ad`, darker sandy plinth and surrounds `#9e8666` and ivory sashes `#f5f2e8`. The rails use dark iron green `#394941` and the restaurant awnings use terracotta `#ab5440`. The undecorated annex is ochre cream `#c7ac85`. Use `#7c8d80` oxidised metal for the main slopes and `#a6adb1` zinc for the annex. The wall and roof use M_STONE. Ordinary windows and the closing-hours entrance and restaurant glass use M_PANE with different schedules.

## 6. Ground

Keep the continuous pavement along both street faces and the step at the chamfer entrance. The high arcade holds restaurant glazing and a few recessed doors with short awnings. The southern courtyard stays open around the annex. Use shallow car walls following the occupied outline.

## 7. Night and hours

Night check: no night photo (the name and address searches yielded daylight and archival frontages), family default

Family: office tower, screens and shop glass

Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | inner glass at the chamfer and court door | pale warm white | dusk through evening | kit_lobby with closes enabled |
| lobby | restaurant glazing beneath the Senatorska arches | soft amber | dusk through evening | kit_lobby with closes enabled |

By day and in rain: The west end warms at low sun while the green roof stays muted. In wet weather the occupied arches and entrance give small amber reflections. Upper offices thin out after closing.

## 8. Detail level and budget

L2 triangle budget 2350. The signed massing plan estimated 2114 triangles. The Phase 2 plan allocates 2312 triangles for the arches, lintels, sashes, balconies, awnings and the existing massing.

```sh
python3 -I tools/facade_budget.py tenement_window:68 casement_dressed:35 gateway:3 balcony_run:3 panes:44 canopy:2 shade:20 lesenes:1:25 --base=230 --budget=2350
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street ranges | bent three-storey prism with short return | about 109 m overall end to end, eave 14.0 m | Senatorska and Wierzbowa | M_STONE cream | Wraps the square and leaves the court open |
| street roof | connected green hips with cross-gable | ridge 19.4 m | over the front ranges | M_STONE green metal | Continuous bent ridge and triangular pavilion |
| court annex and link | low masonry prism, hipped roof and short neck | about 14.5 × 11 m, ridge 15.4 m | south of the chamfer | M_STONE ochre and zinc | Square pale roof stands apart in the court |
| upper axes | kit_tenement_window and kit_shade | two rows above the arcade | street sides | M_PANE and M_STONE | Cream wall with bright ivory casements |
| end panels | kit_balcony_run | three shallow balconies | chamfer and ends | M_STONE iron and stone | Projects from the widened axes |
| arched base | kit_tenement_window Head.ARCH, kit_gateway and kit_lobby | one tall storey | both street fronts | M_STONE and M_PANE | Restaurant arches and entry rhythm |
