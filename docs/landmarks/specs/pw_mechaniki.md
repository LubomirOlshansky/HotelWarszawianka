# Gmach Mechaniki

## Identity

The surviving teaching pavilion of Bronisław Brochwicz-Rogoyski's 1899–1900 mechanics complex stands inside the main PW campus at Koszykowa 75. Its broad, nearly symmetric roof has shallow hips, stepped shoulders and narrow central projections. Clay masonry and pale stone bands sit above a heavy rusticated base. Tall arched workshop glazing and a pedimented doorway identify the pavilion from the campus lane. [PW campus profile](https://www.pw.edu.pl/kampus/gmach-mechaniki)

## Massing

3D check: refs/pw_mechaniki/3dtiles/pw_mechaniki_top.png 2026-12-01

Survey box `-1130,1430,-1040,1495`. The top and orbits show the roof plan and the courts, with wall textures flattened near the ground. Count the three main levels from the 2022 Mapillary campus frames and the university's description. Three teaching levels at 3.7 m give 11.1 m. Tall workshop windows, the lower service level and the high cornice account for the extra section visible in the photos and the LoD2 survey.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Gmach Mechaniki at −1088, 1460 | Named 22-corner outline, 40 × 23 m, 714 m², tag 10.9 m. LoD2 bands 18, 19 and 21 m | Three principal levels, a shallow grey hipped centre and two shoulders. The north facade steps out between recessed end sections | fixed: 16.4 m eaves and a 20.4 m ridge over the middle, within the named footprint |
| West and east shoulders | Included in the Mechaniki outline and LoD2 run | Each returns about 7.5 m short of the rear wall. Their lower grey hips merge into the main slopes above the full-width south wall | fixed: keep both steps and shoulder ridges at 18.6 m |
| Front and rear projections | Centred projections about 5 × 2 m and 6.5 × 0.8 m in the shell | Narrow raised roof features on the main axis at both eaves | match: retain both axes and project the wall and roof locally |
| Gmach Inżynierii Środowiska at −1120, 1487 | Named 13-corner L, tag 24.1 m, own model and LoD2 run | Tall west slab and long south wing frame the yard. Their flat charcoal decks and plant are separate | not ours: retain the Inżynierii Środowiska model |
| Budynek Starej Kotłowni at −1050, 1482 | Named 40-corner outline, 63 × 22 m, tag 7.6 m, separate LoD2 run | Long grey ridge east of Mechaniki, across its own narrow lane | not ours: historic boiler house |
| Metro vent at −1097, 1484 | Round 19-corner outline, 2 m across, tag 4 m | Small yard object below the tree canopy | not ours: metro object |
| Gmach Fizyki beyond the north edge | Named shell and Row 79 model | Pale academic block beyond the north garden | not ours: retain the existing physics landmark |

Replace the named shell and the independent LoD2 run at (−1087.26, 1459.41). Keep the gaps around it.

## Facade

Use the campus-lane frames `map_1067495053953273.jpg`, `map_669050267980962.jpg` and `map_5911118088938383.jpg`. The institute’s 2019 annual report shows the same yellow-brown masonry and heavy base. [Campus entrance photograph, page 120](https://bcpw.bg.pw.edu.pl/Content/9125/download/#page=122)

The main north-facing composition has a central arched portal below a group of wide arched windows, smaller paired side openings and striped stone at the corners. On the north face each recessed wing uses `[1.15,-0.25,1,1.1]` around the central projection, whose three arched openings use `[1,1.2,1]`. Use `[1,1,1,1,1.45,1,1,1,1]` on the south court face with a distinct central axis and `[1,-0.45,1,1]` on each end wall. Individual end counts are approximate where the adjoining buildings hide them.

Use `kit_tenement_window` with `Head.ARCH` on the tall workshop openings and `kit_casement` with `Bars.CROSS` elsewhere. Keep the pale horizontal courses across the clay middle, alternating long shade lines and dressed heads. Use a lower rusticated plinth and arched `kit_gateway` at the entrance. Secondary service wall openings can use plain panes. The facade has no balcony runs.

## Roof

Read `refs/pw_mechaniki/3dtiles/pw_mechaniki_top.png`. A long low hip folds into shorter west and east hips. Use medium slate grey on the long slopes and preserve the front and back projections at the common axis. The top shows small pale flues in groups at the west and centre, plus sparse flues to the east. Budget six chimney stacks and leave the indistinct small roof lights for later inspection.

## Colour and material

Wall is subdued ochre clay `#b49a7b` with cream stone bands and reveals `#e1d8c0`. Warm brown frames `#675040` and grey-green glass `#6e7a75` stay visible against both. Use `M_STONE` on the roof and walls, slate-grey roof `#676a70`, and `M_PANE` on openings.

## Ground

Keep the campus lane open between the doorway and the garden. Recess the main door under a shallow stone arch and keep the accessible approach at grade. If a nameboard is needed, use the place name “Gmach Mechaniki” in original lettering.

## Night and hours

Night check: no night photo (the identifiable night frame shows the neighbouring boiler chimney and the street references are daylight), family default

Family: floodlit stone

Profile: public_dark

The university lists 07:00–19:00. A few seminar lights can show in winter twilight before closing. After closing the window ranks fall dark. The shared cream flood follows darkness and stays on the stone surround at dead of night. A separate late-evening cutoff needs a timed flood preset.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | central stone doorway and shallow flanking piers | warm cream | dusk to late evening intended | kit_flood FLOOD_CREAM |
| lobby | recessed main door | muted amber | dusk until closing | kit_lobby with closing rank |

By day and in rain: Low sun catches the pale south return and the clay reads warmer beside it. Damp paving near the door picks up a short warm reflection.

## Detail level and budget

L2 triangle budget 1550. The signed massing used 50 triangles. Phase 2 uses 1471 triangles after the plinth adjustment. The Phase 1 planning estimate was 1392 triangles.

```sh
python3 -I tools/facade_budget.py casement_dressed:48 tenement_window:21 panes:26 gateway:2 shade:24 chimney:6 --base=200 --budget=1550
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shell | stepped prism | 40 × 23 m envelope, 16.4 m at the eaves | named teaching pavilion | M_STONE ochre clay | stepped shoulders and full-width south wall |
| hips | joined shallow hip planes | ridge to 20.4 m, shoulders 18.6 m | over the main pavilion | M_STONE slate grey | shallow roof breaks |
| projections | caps above projecting bays | 5 m and 6.5 m wide | centres of north and south faces | M_STONE clay and slate | axial breaks in the long walls |
| sash | kit_casements and kit_tenement_window ARCH | 1.3–2.5 m wide | campus lane and returns | M_PANE with brown frames | tall workshop arches and paired sash |
| bands | kit_shade and kit_ledge | continuous lines 0.15–0.3 m high | pale plinth, sill and cornice levels | M_STONE cream | striped stone against clay |
| entry | kit_gateway with a warm lobby recess | 2.8 m wide | campus-lane axis | M_STONE and closing-rank M_PANE | arched entrance |
| flues | kit_chimney | six grouped stacks | west, axis and east roof | M_STONE grey | small pale roof interruptions |
