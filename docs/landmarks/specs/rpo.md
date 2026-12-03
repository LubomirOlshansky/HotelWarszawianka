# Biuro Rzecznika Praw Obywatelskich

## 1. Identity

Długa 23/25 pairs a three-storey former inn on Długa with the taller
Kamienica ze skrzydłami. Three main ranges of pale plaster and terracotta
frame a court that opens to the street through an iron gate. Look for the
ochre three-bay street pavilion, the bend in the long court roof and the
projecting pale garden front. The RPO survey records three and four
above-ground storeys respectively, both with unoccupied pitched attics.
[RPO building survey](https://bip.brpo.gov.pl/pliki/14612200840.pdf#page=7)
[National Heritage Institute](https://zabytek.pl/pl/obiekty/srodmiescie-kamienica-ze-skrzydlami)

## 2. Massing

Select the Długa outline near (−1270, −1482) from the two landmarks with
the same OSM name. Use its street edge from (−1268.2, −1527.3) toward
(−1285.1, −1492.6). Keep the change of axis behind the street range,
the open west-facing court and the projecting centre on the south garden
wall. Replace the building's LoD2 run at (−1263.71, −1490.02) and the
shell whose centre falls in the court. The Długa 27 range begins on the
opposite side of the gate and touches the RPO at the south party wall.
[RPO site boundary](https://bip.brpo.gov.pl/sites/default/files/atoms/files/Za%C5%82%C4%85cznik%20nr%201%20Opis%20przedmiotu%20zam%C3%B3wienia.pdf#page=9)

3D check: refs/rpo/3dtiles/rpo_top.png 2026-12-01

Map survey uses `python3 -I tools/massing_parts.py -1350,-1575,-1185,-1405 --heights`.
The three-storey street walls use 3 × 3.7 m as a starting point. The two
office ranges of No. 25 use four levels, with part of the lowest level
below the higher court grade. Heights below are relative to the site's
lowest terrain.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| RPO, Długa 23/25 overall | One named 23-corner shell, 64 × 49 m, 1367 m², tagged 14.0 m; LoD2 bands at 14, 17, 19 and 22 m | Three joined ranges and an open court; Długa 27 forms part of the visual enclosure across the gate | fixed: rebuild the outline as distinct roof ranges around the open court |
| Długa 23 white street range | Northerly 26 m of the street edge and the chamfered back of its end | Three levels, about 11 m of wall. Broad orange-red hip, with the north end hipped and three small openings on the street slope | fixed: 11.8 m eaves and a long 17.6 m ridge |
| Ochre street pavilion | Southmost 13 m of the same street face, wrapping to the court | Three levels continued across the street, with a lower tiled hip and a yellow three-bay front | match: retain the shallow forward step and the end return; 11.8 m eaves and a 15.5 m ridge |
| Long court range | Angled northeast edge of the same outline, about 40 m | Four levels per owner, three full rows above the higher court grade. Narrow terracotta roof with a long ridge and a hip at the back corner. The ridge meets the street roofs above the bend | fixed: 13.1 to 14.2 m eaves and a ridge rising from the street junction to 18.8 m |
| South range and garden projection | Across the south end of the court; the stepped garden wall projects about 2 m | Four rows, with an arched ground level. High terracotta hip with four substantial stacks and a narrow grey apron behind the projecting centre | fixed: a 14.2 m eave, 22.0 m ridge, and grey apron over the projection |
| Ridge stacks and small roof openings | LoD2 includes irregular roof protrusions | Two stack groups near the street roof junction, five along the long range, four on the high south ridge. Low skylights punctuate the roof slopes | fixed: keep the 11 stacks as merged roof volumes; describe the small glazing for the facade pass |
| Small blue-grey cover at north end | Outside the named wall line, no separate part in the survey | Small low cover beyond the blank north gable beside the trees | differs: leave out the cover while its footprint and attachment remain uncertain |
| Długa 27 and its street line at −1290, −1460 | Unnamed 598 m² shell, h 14.0 m; LoD2 bands 14–18 m and two runs at (−1287.91, −1472.56) and (−1294.47, −1448.52) | Ochre three-storey pavilion across the gate and the pitched residential frontage continuing southwest | not ours: Długa 27 housing; retain both runs |
| Pałac Teppera-Dückerta at −1349, −1448 | h 14 m, LoD2 roofs at 14–16 m | Pale historic mass across Długa, southwest of the office | not ours: separate palace |
| −1194, −1534 | h 14 m; the LoD2 band is 0 m relative to its detected base | Long flat-roof block northeast beyond the tree belt | not ours: detached housing block |
| −1211, −1408 | h 14 m; 0 m relative LoD2 band | Separate slab at the far southeast fringe | not ours: detached housing block |
| −1217, −1470 | h 14 m; 0 m relative LoD2 band | Flat grey slab with three pale roof groups downhill behind the RPO | not ours: detached housing block |
| −1239, −1560 | h 14 m; 0 m relative LoD2 band | Flat grey block beyond the north end of the terracotta roof | not ours: separate block |
| −1254, −1428 | h 14 m, LoD2 roof about 9 m | Lower block behind the south garden end | not ours: separate building off the grounds |
| −1297, −1540 | h 14 m, LoD2 roof 10–16 m | Pitched red-roof buildings across Długa north of Barokowa | not ours: opposite frontage |
| −1312, −1471 | h 14 m, LoD2 roof 15–16 m | Narrow pitched block across Długa south of Barokowa | not ours: opposite frontage |
| −1322, −1504 | h 14 m, LoD2 roof about 18 m | Flat-roof L-shaped slab opposite the court | not ours: opposite housing |
| −1196, −1464 | h 3 m, OSM only | Small detached structure east of the long housing slab | not ours: far side of the housing |
| −1344, −1505 | h 3 m, OSM only | Small backland structure behind the opposite frontage, partly obscured by trees | not ours: beyond Barokowa |
| −1347, −1489 | h 3 m, OSM only | Low structure behind the frontage south of Barokowa | not ours: beyond Długa |
| −1328, −1536 | h 2.5 m, OSM only | Small yard structure behind the north frontage | not ours: across Długa |

## 3. Facade

From the north end toward the gate, the 26 m Długa front has eight
window axes across three levels. Use `kit_rhythm`
`[-0.25, 0.91, 1, 1, 1, 1, 1, 1, 0.92, -0.2]`. The adjoining
ochre pavilion has three axes, with a paired centre behind the one
iron balcony. Use `[-0.18, 1, 1.31, 1, -0.18]`. The short gate-side
return has two axes, `[-0.20, 1, 1, -0.25]`, with a taller blind
panel at the wall edge. Reserve four sparse dressed or blind openings
for the outer end faces. Set the three street sill rows at roughly
1.05, 4.6 and 8.5 m. The lower walls show banded pale rustication, short
rectangles with divided white sashes and a dark stone foot. The middle
windows are tall, with pale sills, and the smaller top windows sit
under a dentilled eave. Use `kit_casements` with crosses above the
street base and single mullions at ground level,
bare casements on the returns, and `kit_lesenes` and one dark
`kit_balcony_run` on the ochre centre.
[Długa front at Barokowa](https://fotopolska.eu/2696099,foto.html)
[Courtyard and gate](https://fotopolska.eu/541438,foto.html)

Use simple punched `kit_panes` on the yard and courtyard faces. The
long court face has six axes on the straight wall and two on the bend.
The high crosswing has seven axes, with six ground arches and a central
entry under the canopy. On the south garden elevation, the shallow
centre projection frames six axes between plainer end bays. Use shade strips
under the eaves, above the ground level, and below the projected
balcony and canopy. Keep the court wall stone courses pale and the
garden plinth darker. [Garden elevation](https://fotopolska.eu/2198324,foto.html)

## 4. Roof

`refs/rpo/3dtiles/rpo_top.png` shows continuous burnt-orange clay roofs,
hips at the exposed ends and valleys where the tilted ranges join.
Keep the 1.9 m drop to the ochre pavilion at the ridge junction and the grey strip at the south
garden eave. Put two stack groups at the street ridge and roof junction,
five along the diagonal court range, and four along the tallest ridge.
Use plain brick shaft silhouettes with subdued caps. Three small
skylights on the Długa slope and roughly five on the court slopes can
be picked out in the top view. Keep the courtyard open.

## 5. Colour and material

Wall is warm pale plaster `#ded3bf`. The Długa pavilion's historic
plaster field is ochre `#d8b67b`. Accent for the shaded courses and
plinth is grey taupe `#8d806f`. Frames are chalk `#f6f2e6` around
soft blue-grey glass `#626d76`. Roof tile is burnt orange
`#ad5e49`, with grey metal `#85898b` above the projecting garden
wall. Gate, rails and glazing reveals use subdued dark brown.
Use shared M_STONE, M_PANE and M_PAVILION surfaces.

## 6. Ground

Keep the Długa pavement and the entrance to the open stone-paved court
clear. Place the two masonry gate piers on the Długa line between
No. 23 and the adjoining No. 27. Swing the dark iron leaves into the court.
Use a shallow glazed canopy and dark door on the high court range.
Collision follows the outside and court walls of the three joined
ranges, leaving the passage from Długa open.

## 7. Night and hours

Night check: no night photo (the 2023 Fotopolska view is blue hour and the search found no full-dark view), family default

Family: floodlit stone

Profile: public_dark

At blue hour, the upper office rows read dark, with a warm point in the
court at the entry. The visibly bright wall fixture and windows to the
right of the gate belong to Długa 27.
[Blue-hour gate photograph](https://fotopolska.eu/2282514,foto.html)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | recessed centre door on the high south court face | warm cream | dusk to dawn | kit_lobby |
| flood | low wash on the stone arch surround on the south court entry wall | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM), family default pending a full-dark view |

By day and in rain: Low west sun warms the ochre Długa pavilion and pale court walls. In rain the cream door and arch stay visible above the subdued, wet court paving.

## 8. Detail level and budget

L2 triangle budget 1400. Phase 1 estimated 1257. The facade plan counts
1372 before the build, with 250 triangles allowed for the joined shells,
apron, gate piers, rail and stone courses, skylights and the lobby pane.
Roof stacks are counted separately. Use the turntable and
reference top pair for massing review. Use driving-zoom day, dusk, evening
and late-night closeups during the facade review.

```sh
python3 -I tools/facade_budget.py casement_dressed:33 casement:6 panes:122 tenement_window:6 arcade:1:6 gateway:1 canopy:1 balcony_run:1 lesenes:1:31 shade:23 chimney:11 --base=250 --budget=1400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| street | connected hips and three-storey walls | 26 m main run, 13 m pavilion | Długa edge | M_STONE pale plaster, ochre and clay | Street edge and lower pavilion cap |
| court range | angled roof with a hipped end | about 40 m, ridge to 18.8 m | long east side of court | M_STONE pale plaster and clay | Angled wall and continuous roof |
| garden range | steep hip with stepped apron | about 36 m, ridge to 22.0 m | south range and garden projection | M_STONE plaster, clay and metal | High crosswing and grey apron |
| stacks | 11 box shafts | 0.7–1.1 m wide | grouped along ridges | M_STONE muted brick | Punctuated roof silhouette |
| street windows | kit_casements, kit_lesenes, kit_shade | three rows across eight and three axes | Długa and pavilion return | M_STONE and M_PANE | Tall divided sashes and horizontal courses |
| court windows | kit_panes, kit_tenement_window ARCH, kit_gateway | four levels with lower openings at grade | yard and garden | M_PANE blue-grey glass | Plain upper rows and individually framed ground arches |
| balcony | kit_balcony_run and kit_shade | central bay, about 2.7 m wide | middle floor of the ochre street pavilion | M_STONE dark iron | Street pavilion centre |
| gate | kit_lesenes and thin kit_shade strips on two open leaves, two stone piers | about 5 m between piers | western court mouth | M_STONE ashlar and dark iron | Opening from Długa into the court |
| lobby | kit_canopy and kit_lobby | about 2.3 m wide | high court face | M_PAVILION glass and M_STONE metal | Sheltered public entry |
| wash | kit_flood | low wall wash | high court face | M_STONE, FLOOD_CREAM | Low warm light on the entry wall |
