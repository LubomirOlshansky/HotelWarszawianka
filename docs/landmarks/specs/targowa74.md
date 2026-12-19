# Dawna Dyrekcja Okręgowa Kolei Państwowych, Targowa 74

## 1. Identity

The former State Railways district directorate (Dyrekcja Okręgowa Kolei Państwowych) at
ul. Targowa 74 in Praga Północ, built 1928–30 in a stripped classical style, heritage register
1311-A. It is the large white building opposite the Orthodox cathedral that a tester asked to fix
("the white building opposite the church"). Until now the game drew it as a plain flat 24 m box
(centrum.json buildings[12880], kind commercial, unnamed, 99 corners). The building has two U-shaped
wings of five-storey bars under green copper hips with rows of pointed dormers. An eight-storey
flat-roofed office spine joins them. Toward Targowa the west court is closed by a free-standing
Doric portico with iron gates. Site key `targowa74`, built in `game/scripts/landmarks/praga2.gd`.

## 2. Massing

3D check: refs/targowa74/3dtiles/targowa74_top.png 2026-12-19

The outline was fitted to the top view by a similarity transform from four roof corners
(4.88 px/m, 1.4° turn, residuals 4–12 px), then read volume by volume in the eight orbit views
h000–h315. Local frame: u runs from the Targowa end (SW) toward the NE along 145.3°, v from
Wileńska (NW, v = 0) toward Solidarności (SE, v = 60). Origin (726.2, −2378.6), axis
(0.8219, −0.5696). Heights are above the foot of the building and are scaled from the orbit
views against the 3.16 m bay.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 808, -2400 | h 24.1 m (OSM tag only), 99 corners, 158 x 60 m, 4389 m2 | the whole directorate: four bars in two U's, a spine, a portico and a gatehouse, every roof different | fixed: the outline replaces the flat box (SITE_AREAS row) and the volumes below rebuild it |
| bar A (west U, Wileńska side) | inside part at 808, -2400 | u 0–50.9, 18.4 m deep, end pavilions 6.5 m wide projecting 1.9 m on both long sides; 5 storeys to the eave at 21.45 m, copper hip rising 5.5 m, six pointed dormers per slope | fixed: built to the 3D view |
| bar B (west U, Solidarności side) | inside part at 808, -2400 | the mirror of A across the west court, u 0–51.2 | fixed: built to the 3D view |
| bar C (east U, Wileńska side) | inside part at 808, -2400 | u 106.3–157.5, same section as A | fixed: built to the 3D view |
| bar D (east U, Solidarności side) | inside part at 808, -2400 | u 106.3–157.5, same section as B | fixed: built to the 3D view |
| pavilion noses | inside part at 808, -2400 | a small hip over every 1.9 m pavilion projection, under the main hip | fixed: a hip per projection, 15% steeper than the body so the end slopes do not meet in one plane |
| spine | inside part at 808, -2400 | u 42.4–115.1, v 22.3–37.8, flat roof at about 30 m (8 storeys), a low parapet, roof plant in the middle | fixed: walls to 29.6 m, parapet 0.7 m, plant box 3 m |
| SE risalit | inside part at 808, -2400 | the spine's middle 17 m stands 0.5 m forward over the garden, a tall stair window on its axis | fixed |
| NW frontispiece | inside part at 808, -2400 | a 4-storey flat-roofed block, u 70–87.3, before the spine's NW face | fixed: to 15 m |
| links | inside part at 808, -2400 | four short necks between the bars' inner pavilions and the spine, flat-roofed at the bars' height | fixed: flat roofs 0.4 m under the eave (level with it they meet the cornice ring's top) |
| entrance blocks | inside part at 808, -2400 | a 2-storey pedimented block before the spine in each court, about 5.4 x 12 m | fixed: walls to 8.5 m, pediment 2.6 m |
| portico | inside part at 808, -2400 | free-standing, closing the west court toward Targowa: six fluted Doric columns in front and six behind, a wider middle opening, entablature to about 9.95 m, pediment apex about 14.3 m, iron gates | fixed: built to the 3D view and Street View |
| gatehouse | inside part at 808, -2400 | a low one-storey hipped block closing the east court toward the NE yard | fixed: walls to 6.5 m, hip 2 m |
| part at 728, -2430 | h 17.5 m (OSM tag only), 29 corners, 30 x 20 m, 355 m2 | a tenement across Wileńska | not ours: the city's ordinary building dresses it |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Targowa front | SW: the ends of bars A and B, the portico between them, the spine's SW face behind | 315 | refs/targowa74/streetview/wYto0L11oibG6Qb_i4HVBA_h050.jpg, refs/targowa74/streetview/15ypS39E-FlHuvse0VUp6Q_h060.jpg | yes | six fluted Doric columns with a wider middle opening and a second row behind, metope frieze, pediment with a cartouche, iron gates; each bar end five window columns over a giant-order base; the spine's SW face with a tall stair window and white letters on the roof edge |
| Solidarności | SE: the long faces of bars B and D, the spine's SE face over the garden between them | 45 | refs/targowa74/streetview/7_VCoqpx9QDqgiZRdciHOQ_h011.jpg, refs/targowa74/streetview/09edsSOQcT9n3V24QdkBQA_h293.jpg | yes | 14 window columns a bar (one per pavilion, twelve between); broad fluted pilasters between the bays of the two-storey base; ground windows with grilles; first-floor French windows with light iron rails; a frieze of carved shields under a cornice; three upper storeys of white two-leaf casements between raised piers; the spine's SE face is a tall grid with strong vertical piers behind the garden fence |
| Wileńska | NW: the long faces of bars A and C, the forecourt, the frontispiece and the spine's NW face | 225 | refs/targowa74/streetview/j0lXBECSfFjvTCsAtJ71mQ_h094.jpg, refs/targowa74/photos/web_pre2020_corner_wilenska_audiala.jpg | no | the same order as Solidarności: pilasters, shield frieze, French windows, three upper rows |
| yard end | NE: the ends of bars C and D and the gatehouse | 135 | none (a closed yard behind a fence; no street sees it; built from the 3D view only, kept plain) | no | from the 3D view only: five window columns a bar end (bare panes) and the gatehouse's plain walls under its hip |

The hero sides (Targowa and Solidarności) take the full dress. The base has `kit_fluted_lesenes`
(two flutes) on every pier, `kit_casement` with `Bars.GRID` (the grilles) at the ground sill 1.1 m,
and `kit_french_balcony` from 4.65 m. Over them run `kit_metope_frieze` from 8.2 to 9.4 m (one
metope a bay) and a `kit_ledge_ring` base cornice at 9.4 m. The upper storeys have
`kit_casement` `Bars.CROSS` at sills 10.9, 14.4 and 17.9 m, with `kit_lesenes` piers between
them. The Wileńska side keeps the same rhythm in `kit_casements` without bars (a mullion on the first
floor), with flat piers and the frieze. The bar ends have five columns; the four that face the
forecourt or the garden and the two yard ends use bare panes. The court sides draw their two base rows as panes, and the three
upper rows come from the plaster window grid (`M_STONE + 0.125`, `court_grid`, 0 triangles; its
3.2 m storey puts rows at 10.3, 13.5 and 16.7 m, the three upper floors). The spine's SE and SW
faces have panes on a 3.6 m storey with a `kit_stair_strip` on the axis. The SE face also gets
seven raised piers a stretch. The spine's NW and NE faces use the plaster grid, which shows nine
rows on the 3.2 m storey where Street View 09eds also counts about nine. The portico has
`kit_column` `Order.DORIC` (new), `kit_metope_frieze` on the entablature, and a single metope as
the pediment's cartouche.

## 4. Roof

The top view shows four green copper hips, one a bar, with their ridges along the bars. Each has
six pointed (triangular) dormers per long slope and a small hip nose over each pavilion. The
roofs are built with `_hip` at a 5.5 m rise (pitch 0.77), `kit_peak_dormer` (new) at 1.7 m up the
slope (1.6 m wide, 2 m tall), and two `kit_chimney` a bar. The spine, links and frontispiece have
grey flat roofs; the spine has a parapet and a roof-plant box. The portico and the entrance blocks
have low gables. The gatehouse has a 2 m hip.

## 5. Colour and material

- Wall: white / light grey render `#d6d5d0` (Street View 2023–26 reads it neutral, a little warm in
  sun); pilasters and piers a shade lighter `#e0dfdb`; plinth and metopes `#a9a69d`.
- Frames: white `#f2f0ea`; glass `#3a434a` in `M_PANE`; iron rails `PAL_IRON`; gates `#4a4d4f`.
- Roofs: patinated copper `#82927c` (3D view lit slope `#979c8d`, shade darker; web photos
  greener), flat roofs `#8d8d88`.
- Everything is the city's one building surface (`M_STONE`, `M_PANE`, `M_LAMP` for the letters):
  no new material, no draw call.

## 6. Ground

The Targowa square before the portico is paved, with low podium steps under the columns (a
0.7 m podium box). The gates stand between the back columns. Cars collide with every bar,
the spine, the links, the frontispiece, the entrance blocks, the gatehouse and each portico
column. The courts and the garden stay the map's own ground.

## 7. Night and hours

Night check: refs/solidarnosc_opposite/street/map_1302190583970004.jpg 2022-12-23

Family: office tower, neon and letters

Profile: office_rows

The Mapillary night photo from Solidarności shows the complex as a pale grey mass with a few
office windows lit. No floodlight is on. The one bright thing is a white sign on the spine's roof.
The model lights its panes by the office profile (rows go dark after hours). The court and
spine grid walls follow the shader's own hours.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | on a dark rack at the top of the spine's SW face, over the Targowa court | white | all night | kit_letters("KOLEJ", ..., M_LAMP) |

By day and in rain: The low western sun lights the portico and the Targowa ends gold. The
Solidarności faces stay in soft shade until noon. The copper roofs go dark green when wet. In rain
the paved square before the portico reflects the white columns and the lit sign.

## 8. Detail level and budget

L2, budget 7130 triangles. This is an exception to the L2 cap of 3000: the site is four
five-storey bars, an eight-storey spine and a twelve-column portico over 158 x 60 m, five
buildings' worth of fronts. The aim from the brief was 4000 to 6000. The measured count is
7122, set (with 8 spare) as the BUDGET in `check_mesh_quality.gd`. The 1100 over the aim are
the Wileńska street fronts in plain casements instead of bare panes (facade-kit.md section 9:
bare panes only on court and back faces). The calculator line below estimates the fronts (the base is the measured massing, roofs, spine
and portico). Savings already taken: the court faces'
upper floors and the spine's NW and NE faces on the 0-triangle plaster grid; casements without
bars or sills on Wileńska; bare panes on the bar ends that face the forecourt, the garden and the
yard.

```sh
python3 -I tools/facade_budget.py casement_dressed:152 casement:140 french_balcony:38 panes:422 fluted_lesenes:1:46 metope_frieze:1:60 lesenes:1:120 --base=1960 --budget=7130
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| bars | four rings with end pavilions, walls in plinth, body and court-grid bands | 51 x 18.4 m each, eave 21.45 m | u 0–51 and 106–157.5, v 0–60 | M_STONE render, accent plinth, court_grid | the two U's |
| hips | `_hip` per bar plus four pavilion noses | rise 5.5 m | over each bar | M_STONE copper | green copper roofs |
| dormers | `kit_peak_dormer` | 1.6 x 2 m, six a slope | both long slopes of every bar | M_STONE copper, M_PANE | the pointed dormer rows |
| cornices | `kit_ledge_ring` and `kit_cornice_ring` | 0.4 m at 9.4 m; 0.45 m at 21 m | round each bar | M_STONE light | base and eave lines |
| order | `kit_fluted_lesenes`, `kit_metope_frieze`, `kit_lesenes` | pilasters 0.8 m, frieze 1.2 m | hero and Wileńska fronts | M_STONE light and accent | giant order and shield frieze |
| windows | `kit_casement`, `kit_french_balcony`, `kit_panes` | 1.4 x 2.3, 1.4 x 2.9, 1.3 x 2.0 m | 14 columns a long side, 5 an end | M_STONE white frames, M_PANE | the window grid |
| spine | prism with parapet and plant box | 72.7 x 15.5 m, 29.6 m | u 42.4–115.1, v 22.3–37.8 | M_STONE render, flat grey roof | the office spine |
| frontispiece | flat-roofed prism with panes | 17.3 x 3.9 m, 15 m | NW of the spine | M_STONE | Wileńska forecourt front |
| entrance blocks | prism under a gable, gateway and panes | 5.4 x 12 m, 8.5 + 2.6 m | before the spine in each court | M_STONE | court entrances |
| portico | podium, twelve `kit_column` DORIC, entablature, `_gable`, gates | 7.3 x 21.5 m, apex 14.3 m | the Targowa mouth of the west court | M_STONE light, dark gates | the Doric gate |
| gatehouse | prism under a hip | 6 x 22 m, 6.5 + 2 m | the NE mouth of the east court | M_STONE render and copper | closes the yard |
| letters | `kit_letters` on a `kit_wall` rack | 1.6 m letters | top of the spine's SW face | M_LAMP white | the lit roof sign |
