# Pałac Kultury i Nauki

## 1. Identity

Plac Defilad 1, Warsaw. Site `palace`, game centre x −1214, z 247. The main steps face
Marszałkowska to the east-northeast. In the Palace frame, u runs towards those steps and v runs
towards Al. Jerozolimskie to the south-southeast. The east street photos show the main colonnade
and entry steps. `refs/palace/lower-facade/main-entrance.jpg` shows the timber doors and PKiN mark.
The 1952–1955 Palace reads by its stepped tower, four clocks above the open arcade, long gilded
spire, four low corner wings and the round Congress Hall to the west.

## 2. Massing

3D check: refs/p1_pkin/3dtiles/p1_pkin_top.png 2026-12-26, with p1_pkin_h000.png, p1_pkin_h045.png, p1_pkin_h090.png, p1_pkin_h135.png, p1_pkin_h180.png, p1_pkin_h225.png, p1_pkin_h270.png and p1_pkin_h315.png from the same directory, and refs/p1_zt/3dtiles/p1_zt_h000.png, refs/p1_zt/3dtiles/p1_zt_h090.png and refs/p1_zt/3dtiles/p1_zt_h180.png.

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Base and two inner courts | 217 × 266 m overall, 18 m shoulder, courts at 4 m | Shallow steps in plan around public courts and enclosed west light wells | match, keep the footprint and courts |
| Four wing crowns | About 27 × 51 m each, roof at 22.5 m | Raised felt rectangles with pale edges and scattered roof equipment | fixed, add coping, vents, hatches and the east wings' larger housings |
| North and south centre blocks | 35 m at their broadest, roof at 30 m | Recessed decks in pale attics behind the four-column entries | fixed, open the entrance fronts and add recessed crown walls |
| East entry | Raised block 18 × 23 m to 22.5 m, steps and lower six-column portico | Long colonnade on the steps with a smaller roof block behind | match, retain the colonnade and distinguish its roof levels |
| Congress Hall | Half-round west end. Upper roof 22.5 m, drum 24.5 m and 26 m | Dark disc within two pale risers, grey-green skirt and small pale lantern | fixed, use the existing drum steps and replace the vent box |
| West rooflight | Low link between the tower and the rear of the hall | Elongated green checkerboard in the top and west views | fixed, six cells across by eleven along, staggered in height and tone |
| Four tower corners | Roof decks at 67 m | Low pale rims around dark open roof wells | fixed, remove the filled centre stacks and retain the perimeter crests and pinnacles |
| Shaft | 44 m wide, main cornice at 139 m | Ribbed walls, seven distinct tall openings per face below the cornice, terrace around the clock plinth | fixed, five square-headed slots and two outer arches above the shaft grid |
| Arcade, clock tier and spire | Arcade below the clocks, spire tip at 237 m | Same stepped silhouette and clock order | match, keep the upper silhouette and dials |
| North court pavilion | Separate from the Palace | Temporary pale canopy in the north court | not ours, a separate structure in the aerial |

## 3. Facade

Baselines `p0_0060.png`, `p90_0060.png`, `p180_0060.png` and `p270_0060.png` show the same
masses, with warmer stone, repeated low slits and nearly one roof colour. The bays in the street
photos have quiet masonry on either side. Tall paired-storey panes have a transom, with a small
square window above. Four stacks fit each wing's main long wall between the little porches, three
span each north and south cross-link. The east portico and the eight small outer side porches are
in the poured model. The south wing end porches are already built in code.

| Side | Faces | View | Photo | Hero | Shows |
| --- | --- | --- | --- | --- | --- |
| South | Al. Jerozolimskie and the parking court | 0 | refs/palace_s/street/map_193369095934069.jpg, refs/palace_s/street/map_204551588168047.jpg | yes | Four tall pale entrance columns, three doors, stacked windows with attic squares along the court |
| East | Marszałkowska and Plac Defilad | 90 | refs/palace_e/street/map_545201441266095.jpg, refs/_f/warsaw-needed-photos/pkin-surroundings/P1-pkin/palace-front.jpg | yes | Broad steps, six columns and dark doors, smaller porch heads at the wings |
| West | Emilii Plater and the Congress Hall | 270 | refs/palace_w/street/map_144766954346260.jpg, refs/palace_w/street/map_935631337192842.jpg | yes | Curved hall colonnade, heavy plinths, service arches and projecting wing porches |
| North | Park Świętokrzyski and the north court | 180 | refs/_f/warsaw-needed-photos/pkin-surroundings/P1-pkin/palace-day.jpg | yes | Tower above the park approach. The north orbit resolves the central and wing-end porches |

## 4. Roof

The four wing decks have grey-brown felt. Darker low links sit below the pale copings. The two
south fields beside the entrance block use brown tan panels and small glazed skylights. The
Congress Hall keeps its two drum steps around a dark cap with a small pale lantern. The low green
rooflight runs north–south between the hall and the tower. Its dark and lighter cells are staggered
as seen from above. The upper decks read dark between the much lighter parapets and pinnacles.

## 5. Colours and materials

| Part | Colour | Shared material code |
| --- | --- | --- |
| Base and wing stone | #d2c5ad, with the courtyard 8% darker | M_STONE, M_MONUMENT |
| Tower stone | Base stone darkened by 6% on the first tier and 10% on the shaft | M_MONUMENT, M_STONE |
| Copings and columns | #e0d7c5 and #ebe4d8 | M_ATTIC, M_STONE |
| Felt, links and brown panels | #7b736a, #5c5b59 and #886d56 | M_STONE |
| Hall skirt, disc and lip | #646d64, #555457 and #c8c6bf | M_STONE |
| Rooflight metal and dark panes | #54856b and #244b43, with lighter raised panels | M_STONE |
| New window glass and frames | #323a40 glass, #716b61 frame | M_PANE, M_STONE |
| Clock, patina and spire | Warm clock faces, #9fbcae patina and #d4a640 gold | M_DIAL, M_STONE, M_GOLD |

## 6. Night and hours

Night check: refs/_f/warsaw-needed-photos/pkin-surroundings/P1-pkin/palace-night.jpg 2026-12-26. The shafts are subdued, with warm light concentrated on the upper loggia, cornices and entrances. The Emilii Plater night sequence also shows a violet event wash above warm light at the foot.

Family: floodlit stone, edge and crown

Profile: public_dark on the new wing panes. Selected portico doors and upper loggia panes are warm from dusk. The Palace's existing projector heights and clock faces retain their night modes.

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | Base, shaft and cornices in the Palace floodlight radius | Gold on grey-beige stone | Dusk to dawn | Existing Palace flood on poured M_STONE, M_MONUMENT and M_ATTIC with the projector height in vertex alpha |
| lobby | Behind the four new porticoes | Muted amber behind dark joinery | Dusk to dawn | kit_shop_pane and kit_night_pane |
| crown | Shaft loggia and central cornice runs on four faces | Warm ivory | Dusk to dawn | kit_night_pane and kit_edge_line |
| crown | Four clock faces on the tier above the arcade | Warm ivory dials | Dusk to dawn | Existing _dial with M_DIAL |

By day and in rain: low sun warms the pale faces and keeps the recesses dark. Rain darkens the
felt and stone and catches the green glazing and brighter steps.

## 7. Ground

The base sits on the lowest terrain under the outline. Collision follows the footprint and the
lower porch steps. The model stays on the shared city building surface, including the existing
venues and sign geometry. The map provides the surrounding square and approaches.

## 8. Detail and budget

L3 exception for the Palace, the opening-flight landmark and reel subject at 60–260 m.
Triangle budget 37661 for the poured model, kit geometry and existing venues on one surface.
Measured 28330 before and 31384 after on 2026-12-26. The code model is still available via `--palace=code`
and when the GLB is missing. The default and `--palace=blender1` share the same refit code.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| palace_base | Poured footprint and stepped volumes | 217 × 266 m, 18 m shoulder | Plac Defilad | M_STONE, M_MONUMENT | Four raised wings and centre links |
| wing_decks | Felt decks, thin coping rings and equipment boxes | Four roofs about 27 × 51 m | Four corners at 22.5 m | M_STONE | Distinct roof fields |
| hall | Half-round skirt, two drum steps and lantern | Disc radius 21 m, lantern radius 1.17 m | u −86, v 0 | M_STONE, M_PANE | Congress Hall |
| west_rooflight | Staggered grid on a raised curb | 14.8 × 35 m | u −50.7 to −35.9, v −17.5 to 17.5 | M_STONE | Green checked roof |
| south_fields | tan panel fields and four rooflights | Two 12.2 × 33.6 m fields | u ±25, v 54 | M_STONE | Roofs beside the south crown |
| entry_crowns | Recessed decks within pale parapets | Each 21.6 × 14.4 m | North and south at 30 m | M_STONE | Open entry crowns |
| porticoes | Corinthian columns, recessed doors and steps | Four columns per added porch | Centre south, centre north and two north ends | M_STONE, M_NIGHT_LAMP | Public entrances |
| window_groups | Tall transomed casements and square attic panes | Three or four stacks per fitted front | Four outer long fronts, north and south court fronts and cross-links | M_STONE, M_PANE | Paired-storey rhythm |
| tower_corners | Open wells inside existing crest and pinnacle lines | Four 11 m square wells | Corner tower decks at 67 m | M_STONE, M_ATTIC | Recessed crowns |
| shaft_head | Recessed slots, corner arches and cornice lights | Five square-headed slots and two outer arches per face | 125–139 m | M_STONE, M_PANE, M_NIGHT_LAMP | Crown above the ribbed shaft |
| upper_tower | Existing plinth, open arcade, clock tier, cap and spire | Spire up to 237 m | Tower centre | M_STONE, M_ATTIC, M_DIAL, M_GOLD | Stepped silhouette and four clocks |
