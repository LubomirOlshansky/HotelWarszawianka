# Gmach Architektury Politechniki Warszawskiej

Koszykowa 55 at Lwowska. Site key `architektura` in `landmarks/srodmiescie.gd`, queue 32.
The building was designed for a Russian gymnasium around 1907–08 and adapted for architecture
teaching in 1916. The faculty identifies the main building, oficyna and exhibition pavilion as
three parts of its premises. [PW campus profile](https://www.pw.edu.pl/kampus/gmach-architektury),
[faculty accessibility declaration](https://arch.pw.edu.pl/content/view/full/10227).

## Identity

- A tall, terracotta-hipped entrance pavilion anchors the street corner, with five tall openings
  above the broad arched door.
- A long pale stone frontage on Lwowska and a recessed wing on Koszykowa have shallower blue-grey
  roofs. The Lwowska end pavilion repeats the corner's red roof on a smaller footprint.
- A low roof monitor sits behind the corner hip over the central hall. An open garden separates
  the main L from the oficyna, with the red-roofed exhibition pavilion on its east side.

## Massing

3D check: refs/architektura/3dtiles/architektura_top.png 2026-12-01

Read the north-up top and orbits together with `face097` and the 2020 Mapillary views in
`refs/architektura/photos/`. Distances are game metres. Four visible levels on the wings
(ground, two substantial upper rows, short attic) start at 4 × 3.7 = 14.8 m. The tall historic
floors, raised base and roof line put the eaves near 19.7 m in LoD2. Use the calm sandstone and
roof contrast of nearby Gmach Chemii, adjusted to the lighter restored plaster here.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Main L at −748, 1305 | Named 25-corner OSM shell, 76 × 56 m, 2069 m², tag 17.5 m. One LoD2 run also spans the garden buildings | Two low-roofed wings of four visible levels wrap the north and west sides of an open garden | fixed: keep the footprint and split the roof into the volumes below |
| Koszykowa–Lwowska corner | NW projection of main ring, roughly 26 × 14 m | Tall pavilion with three main levels and basement openings. Terracotta hip above the main stone eave | fixed: 19.7 m eave and 27.8 m terracotta ridge |
| Koszykowa east wing | Setback about 6 m from the corner's north wall | Four levels including smaller top windows. Broad shallow blue-grey roof with a central equipment cluster | fixed: eaves 19.7 m, ridge 21.7 m, with the east end in its mapped jog |
| Lwowska range | West arm about 16 × 53 m between pavilions | Four levels with a short upper band, long narrow shallow blue-grey roof | fixed: eaves 19.7 m and ridge 21.2 m |
| Lwowska end pavilion | Last 9 m of main ring projects at both sides | Smaller steep terracotta hip over the south end, with a broad dormer toward the garden | fixed: eaves 19.7 m and ridge 24.8 m. The signed hip is a continuous slope |
| Hall monitor | Within main ring behind corner | Short raised gabled roof across the inner elbow. Grey-brown north slope and pale south slope with a short row of roof lights | fixed: an 18 × 8 m low gable to about 24.0 m with a subdued blue-grey glazed slope. Extent of glazing is an interpretation of the roof views |
| Exhibition pavilion and north neck at −721, 1323 | 11-corner university part, 33 × 12 m, tag 4.3 m, LoD2 roof rises from roughly 8 to 16 m | One tall exhibition level under a bright red shed roof, with a lower grey neck to the main wing | fixed: red single pitch from 9.4 to 16.1 m over the long rectangle. A lower neck meets the east wing |
| South connection at −721, 1351 | 9-corner university part, tag 4.3 m, LoD2 roof near 10 m | Low dark roof over the narrow garden-side connection. PW describes first-floor access between main building and oficyna | fixed: one raised link, underside at about 4 m and roof at 9.8 m, preserving the garden route |
| Oficyna at −745, 1360 | Separate 13-corner outline, 58 × 10 m, 449 m², tag 17.5 m incorrectly classed as apartments. Same LoD2 run as main building | Three levels across the garden's south end behind the gap off Lwowska. Dark pitched roof | fixed: pale three-level south bar, 15.2 m eaves and approximately 20.0 m ridge |
| Buildings across Koszykowa and Lwowska, and east of the garden | Separate map footprints and runs outside the site box | Taller perimeter blocks beyond the roads and garden | not ours: city keeps these blocks |

Map side: `python3 -I tools/massing_parts.py -777,1274,-711,1369 --heights`. The LoD2 run centre
(−744.11, 1322.06) and the main OSM ring's vertex mean (−747.90, 1304.66) fall outside the L.
Use two small exclusions and the four building outlines, leaving the garden open and the
neighbours outside the exclusion.

## Facade

The restored Lwowska base shows horizontal rustication below taller plasterwork
(Mapillary `map_378269693514642.jpg`). The north orbit `architektura_h180.png` shows the
five tall Koszykowa arches and all nine attic lights on the recessed wing. The west face
`architektura_face097.png` and orbits `h060` and `h120` show the broader paired units
near the corner and the narrower repeated classroom windows. Trees obscure parts of the
street-level rows. [PW photo of the Koszykowa facade](https://www.pw.edu.pl/aktualnosci/chcesz-studiowac-architekture-przyjdz-na-drzwi-otwarte-wydzialu).

| Street face | kit_rhythm | Detail and levels |
| --- | --- | --- |
| Koszykowa corner pavilion | `[1, 1, 1.16, 1, 1]` | Five tall round-head sashes above five lintelled openings. Four low windows flank the central arched portal and double doors |
| Koszykowa recessed wing | `[1, 1, 1, 1, 1, 1, 1]` and `[1, 1]` | Nine bays split at the mapped change in angle. Rectangular sashes on three levels and short attic lights |
| Lwowska corner pavilion | `[-1.1, 1.6, -1.1]` high and `[1, -1.2, 1]` below | One large arched light between blind pilastered shoulders. Two smaller lower axes |
| Lwowska first recessed run | `[1.25, -0.36, 1.25]` | Two broad tripartite classroom windows per row, secondary door between them |
| Lwowska classroom wing | `[1, 1, 1, 1.11, 1, 1, 1, 1.11, 1, 1, 1, 1.11, 1]` | Thirteen narrower bays below a projecting attic band. Modest width changes at the larger piers |
| Lwowska south pavilion and end | `[1, -0.46, 1]` on the west and `[1, 1.25, 1]` on the south | Two west bays and a three-part south return above the lower garden approach |

Use `kit_tenement_window` for the round heads and dressed lintels on Koszykowa, then lean
`kit_casements` on the classrooms. Use cross or triple bars in the tall rooms and single bars at
the base and narrow attic. Lesenes mark the pavilion's piers. Stone ledges and their shadows
define the base, the wings' shorter upper floors and the eaves. Courtyard and oficyna walls
use plain panes. The raised link has dark framed ribbon glazing on its two garden-facing
segments. The exhibition pavilion is plain plaster toward the garden.

## Roof

`refs/architektura/3dtiles/architektura_top.png` shows two terracotta hips, two blue-grey shallow
roofs and the small roof monitor just south of the corner ridge. Keep the monitor mostly cool
grey-brown, with a muted blue-grey glazed slope and six flush roof lights on the
south half. Group the east-wing rooftop plant near its centre. Four large vent/chimney groupings
break up the Lwowska roof. The pavilion's red roof slopes up toward the east edge, the link has a
dark low roof, and the south oficyna has a charcoal ridge along its long axis.

## Colour and material

Wall pale warm limestone/plaster `#d6cbb7` (M_STONE). Accent grey-brown rusticated base
`#a39989` (M_STONE). Window frames ivory `#f2f0e8` (M_STONE) around subdued slate glazing
`#677683` (M_PANE). Blue-grey main zinc `#626b78`, terracotta `#b4664d` and red painted
pavilion steel `#9c4b42` are roof colours in M_STONE. Make the hall glazing a low-reflectance
blue-grey `#727c80`, using the shared roof material for its massing.

## Ground

Main door on Koszykowa opens at pavement level following the accessibility renovation. On
Lwowska use the two-leaf secondary entrance and plain plinth, with the passage to the garden
kept clear. The annex and exhibition pavilion open onto the planted garden.

## Night and hours

Night check: refs/architektura/night/architektura_night_1.jpg 2020-01-18

Family: floodlit stone

Profile: public_dark

The Mapillary frame shows amber street spill on the lower Koszykowa wall and a single warm upper
window. Scaffolding covers the corner, so the entrance is a family-default interpretation.
Teaching hours are weekdays 07:30–20:30. The ground-floor offices use the kit's sparse workroom
ranks (`industrial`), and the upper teaching rows follow `public_dark`.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | main arched doors on Koszykowa | muted warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low western sun warms the Lwowska plaster and the terracotta hips. The hall
glazing reflects the sky, and the wet Koszykowa sidewalk catches a small warm patch at the entrance
amid the stronger streetlamps.

## Detail level and budget

L2 triangle budget 2800. The full facade plan is 2516 triangles by the pre-build count.
The pre-build allowance covers massing, roof plant, stone bands and the lobby. The implemented
classroom windows use simpler ground and attic bars and a sill on the upper full classroom row.
The Phase 1 volumes and ridges were signed off before the facade build. The review uses the lit
top and turntable, then driving-zoom tiles by day, at dusk, at night and in the dead of night.

```sh
python3 -I tools/facade_budget.py tenement_window:15 casement_dressed:109 panes:105 gateway:2 lesenes:1:20 shade:12 --base=610 --budget=2800
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| main_walls | L-ring with projecting ends | 76 × 56 m overall, 19.7 m eave | Koszykowa and Lwowska | M_STONE pale plaster | Open garden / strong historic street line |
| hips | two hipped roofs | 26 × 14 m, and 19 × 9 m | corner and south end of Lwowska wing | M_STONE terracotta | Two red roof accents |
| wings | shallow ridges with plant blocks | 21.7 m and 21.2 m | east and west ranges | M_STONE blue-grey | Low roofs between pavilions |
| hall | glazed gable mass | 18 × 8 m, ridge 24 m | behind the entrance pavilion | M_STONE grey and muted blue-grey | Hall roof monitor |
| garden_blocks | shed, neck, raised link and annex roof | 25 × 12 m pavilion and 58 × 10 m oficyna | east and south of garden | M_STONE plaster, red and charcoal roofs | Red pavilion and garden enclosure |
| window_rows | kit_tenement_window ARCH, kit_casements and kit_panes | three full rows and a shallow attic row | street fronts and courtyard faces | M_STONE frames, M_PANE | Tall openings and articulated ends |
| stonework | kit_lesenes and kit_shade | tall paired piers and shallow ledges | pavilions and each long wing's eave | M_STONE limestone | Street-side depth |
| access | kit_gateway and kit_lobby | arched main opening and a smaller secondary door | Koszykowa and Lwowska | M_STONE and M_PAVILION | Main entrance |
