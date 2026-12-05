# Gmach Fizyki

## 1. Identity

Stefan Szyller's 1899–1900 physics building at Koszykowa 75 has pale rusticated masonry, paired corner projections, a projecting rear auditorium and two distinct shapes above the roof. A hipped, translucent roof spans the main hall and a smaller dome sits on a square tower east of it. [Politechnika Warszawska campus guide](https://www.pw.edu.pl/kampus/gmach-fizyki)

## 2. Massing

3D check: refs/pw_fizyki/3dtiles/pw_fizyki_top.png 2026-12-01

The available capture is dated 4 December in its source log. Read the top first and cross-check h000, h060, h180 and h240. Low-angle faces are flattened in the tileset, so read the vertical tiers against the Mapillary street frames. The university's survey confirms four storeys and two tower levels. Run `python3 -I tools/massing_parts.py -1190,1338,-1095,1445 --heights`. Set the axes from the northwest corner (−1156.3, 1355.9), along (0.904, 0.428) and into the building (−0.428, 0.904). [University accessibility survey, p. 10](https://www.fizyka.pw.edu.pl/content/download/3340/42466/file/Gmach%20Fizyki-%20Ocena%20dost%C4%99pno%C5%9Bci%202021-11-22.pdf#page=10)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main ranges and projecting corner and centre bays at −1142, 1389 | Named 41-corner outline, 48 × 59 m, 2340 m². Tag 14.2 m, lower LoD2 band 19 m over 1550 m² | Four full visible levels at the projecting pavilions (4 × 3.7 m plus the high plinth and cornice), with flat slate-grey terraces around the raised roof | fixed: 18.3 m main eave and the shallow mapped corner and middle risalits |
| East auditorium return | 15 × 28 m projection of the same outline, in the lower LoD2 band | Broad lower flat grey roof once the tall corner turns toward the lawn. Three pale box skylights on the outer half | fixed: separate 17.8 m cap, at the mapped projection |
| Aula roof lantern | LoD2 bands 23 and 25 m over 609 m² in the middle | Large shallow hipped cover over the central aula. The steep outlines in the low orbit are flattened, but the top shows a broad lighter grey south slope and darker hips | fixed: 25 × 26 m lantern above the flat margins, 21 m spring and 26.5 m ridge |
| Square turret and rounded cap | Highest LoD2 band is 28 m over 146 m², point apex about 33 m over lowest vertices | Distinct cream square on the east shoulder of the hall with a small dark grey dome in its square coping | fixed: square to 27.9 m, shallow dome to 31 m |
| Transformer at −1170, 1376 | 4 corners, 19 × 7 m, 135 m², tag 4.3 m, LoD2 roof about 6 m | Low flat strip against the west flank. Its lid is in the shadow at the left edge of the top view | match as a 5.5 m flat service block |
| Part at −1169, 1340 | 6 corners, 16 × 15 m, 246 m², tag 24 m with LoD2 near 26 m | Farther north across the lane, in the neighbouring university complex | not ours: retained under the north complex |
| Gmach Elektrotechniki, Gmach Chemii/Gmach Główny and Gmach Inżynierii Środowiska | Separate named campus sites just beyond the box | Larger flat structures to the west, east and south; the fountain and its paths are outside the wall line | not ours: separate existing city sites and the independent Elektrotechniki key |

## 3. Facade

At the south campus front, group the corner towers into `[1,1,1]` each, and use `[1,1,1,-0.7,1,1,1]` across the recesses and portal axis. The north front follows `[1,1,1,-0.6,1,1,1,-0.6,1,1,1]`. Use two groups `[1,1,1]` at the projecting ends on the west, with `[1,1,1,1,1,-0.7]` at the long inner run. The visible auditorium return has `[1,1,1,1,1,1]` across its outer face and smaller openings around the ends. The orbit-only north and east counts are provisional where the tiles are flattened. Keep a tall ground row in pale grey rustication with a dark double door, then three upper rows with pale crossbar casements. Real stone window surrounds and shaped heads belong on the corner pavilions and portal, with a deep main cornice. Use plain panes on the service and sheltered sides. The shallow window guards stay flush to the stone.

## 4. Roof

The Fizyki top capture shows a broad flat slate perimeter deck, a hipped polycarbonate hall roof and a separate dark dome on the stone east turret. The light south slope of the large lantern contrasts with the darker hips. Three small roof lights sit in a line on the auditorium deck. Group the other small ventilation caps around the lantern's front and back shoulders.

## 5. Colour and material

Use pale cream masonry `#d2c6b1`, a darker stone plinth and bands `#96968a`, and pale painted frames `#eeeeea`. The deck is charcoal-grey `#50565f`, with lighter slate-blue polycarbonate `#858f99` and muted dome metal `#8b9096`. Use M_STONE for shell and the opaque shaded roof, M_PANE for windows and scheduled M_PANE for vestibule glass.

## 6. Ground

Keep the campus road, ramp and central approach free. Put collision on the main walls, auditorium and transformer. The central arched doorway has a shallow stepped landing and a plain plaque. The info card carries the Polish and English descriptions.

## 7. Night and hours

Night check: no night photo (the exterior search returned daytime images or the University of Warsaw physics building on Hoża), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | central campus entrance vestibule | warm cream | dusk to 21:00 intended, Evening to Late fade in game | closing M_PANE |
| flood | lower two levels of the central entrance projection | low warm cream | dusk to dawn | kit_flood(CREAM) |

The shared phase curve can fade the vestibule just after 22:00. A separate 21:00 cutoff needs an hourly material schedule.

By day and in rain: Southwest sun warms the pale stone and the large roof light picks up the sky. Wet paving catches a short warm patch at the entrance, with little spill farther along the wall.

## 8. Detail level and budget

L2 triangle budget 2800. Pre-build plan 2496 triangles, including 500 for volumes, roof and the dome. Review the massing turntable before facade closeups.

```sh
python3 -I tools/facade_budget.py casement_dressed:88 tenement_window:34 panes:102 gateway:2 shade:16 --base=500 --budget=2800
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| ranges | stepped prism | 42 × 48 × 18.3 m | named outline, west and centre | M_STONE | Matched corner and centre projections |
| auditorium | low flat-topped prism | 15 × 28 × 17.8 m | east | M_STONE | Theatre return and three roof lights |
| aula | square curb and hipped roof | 25 × 26 m, ridge at 26.5 m | above the main hall | M_STONE | Broad grey polycarbonate roof |
| turret | square plinth and low faceted dome | 9.6 m square, dome to 31 m | east roof shoulder | M_STONE | Dome separated from the main roof |
| transformer | low rectangular prism | 19 × 7 × 5.5 m | west flank | M_STONE | Recessive service appendage |
| front | dressed bays and recessed entries | four visible levels | campus approaches | M_STONE, M_PANE and M_PAVILION | Rusticated base and light casements |
