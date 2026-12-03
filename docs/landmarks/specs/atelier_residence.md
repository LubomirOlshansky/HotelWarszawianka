# Atelier Residence, Bagno 2/6

## Identity

A 15-storey mixed-use block by OP Architekten. The pale slab along Bagno has a long recessed crown, a warm strip of paving at its west end and a narrow, banded east core. On the Grzybowska side three projecting stacks form two deep, open cuts above the podium. The paired white frames and terracotta infill belong to the facade pass. [Hamilton May development gallery](https://www.hamiltonmay.com/development/Development-Atelier-Residence-Apartment-Bagno-Srodmiescie%2C4960.html)

## Massing

3D check: refs/atelier_residence/3dtiles/atelier_residence_top.png 2026-12-01

The check line uses the requested date. The local source manifest dates the captures to 2026-12-03. Map survey `python3 -I tools/massing_parts.py -1345,-279,-1180,-148 --heights`. The local origin is the west end of the named outline at (−1319.4, −222.5), with the long axis (0.929, −0.3715). Heights are relative to grade. The east office core meets the apartment range at the common party line seen in h240 and h300. The service drive to the north and the separate buildings beyond it remain outside the site.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Named Atelier Residence at −1255, −217 | 18 corners, 89 × 46 m, 3,659 m², tag 27.4 m, LoD2 levels 13–55 m | Shared podium, three projections north of the continuous tall range, recessed crown | fixed: use the named outline as a replacement zone and build the roof levels individually |
| Common podium | 13 m roof, 224 m² near −1287, −219 | About four levels × 3.2 m. Shadowed commercial base, charcoal flat decks and a sheltered Bagno frontage | match: rise to 12.9 m, with the Bagno base recessed under the solid upper block |
| Grzybowska edge | 19 m roof, 549 m² near −1275, −236 | About six levels × 3.2 m to the flat grey front ledge across the feet of the stacks | match: low edge to 19.1 m |
| West projection | Part of the 31 m band, near the west end | Five two-level groups including the base, about ten levels × 3.2 m. One broad flat terrace beside the western end of the main range | fixed: one 30.8 m tier, leave the next bay open |
| Middle projection | Part of the 31 and 37 m bands | About ten and twelve levels × 3.2 m. Two charcoal roof steps with a short north terrace and a higher inset against the main range | fixed: levels at 30.8 and 36.9 m |
| East projection | Part of the 31 and 37 m bands | A second pair of flat charcoal steps. The upper tier is near the tower line. A deep gap separates the middle stack | fixed: levels at 30.8 and 36.9 m, ending west of the core |
| Tall Bagno range | 50 m LoD2 band, 494 m² | Seven paired facade groups over the public base in the clearer obliques, about 15 principal levels × 3.2 m plus a taller lower band. Flat warm-grey perimeter deck with a broad west end | match: 50 m shaft and the exposed paved rim |
| Bagno crown and plant | 54–55 m LoD2 bands above range | Long pale rectangular setback, short central vent bank and scattered low equipment | match: crown to 54.1 m, plant to 55.6 m |
| Attached east core at −1215, −229 | 14 corners, 24 × 17 m, 326 m², tag 27.4 m, LoD2 55–57 m | Narrow, darker banded face between pale vertical walls, about fourteen office-height bands × 3.7 m and a tall base. Flat plant terrace joins the end of the range | fixed: reserve this separate OSM outline for the 55 m attached core with a 56.8 m plant screen |
| PAST-a at −1206, −255 | 54 m tag, 26 × 21 m | Separate historic tower toward Zielna, squared pale crown | not ours: separate historic PAST-a tower across the lane |
| Mała PAST-a at −1203, −233 | 31 m tag, 21 × 24 m, LoD2 25/31 m | Lower historic building at the southeast of PAST-a | not ours: separate Mała PAST-a plot |
| East annex at −1191, −215 | 31 m tag, 18 × 18 m, LoD2 29–32 m | Separate lower grey roof east of the core | not ours: Zielna-side neighbour |
| Estate slab at −1223, −179 | 49 m tag, 42 × 17 m, LoD2 47/50 m | Flat roof and long repeated bands south across Bagno | not ours: freestanding estate slab |
| Estate slab at −1279, −165 | 49 m tag, 42 × 17 m, LoD2 47/50 m | Next freestanding slab on Bagno, foreground in h000 | not ours: freestanding estate slab |
| Estate slab at −1334, −150 | 49 m tag, 42 × 17 m, LoD2 47/50 m | Far west continuation of the estate | not ours: freestanding estate slab |
| Grzybowska part at −1259, −269 | 17.5 m tag, 47 × 13 m, LoD2 19 m | Low flat grey roof on far side of service drive | not ours: separate Grzybowska frontage |
| Kamienica Zalmana Nożyka at −1336, −235 | 14.2 m tag, 42 × 19 m, LoD2 12/16 m | West end of the older low, pitched-roof Grzybowska range | not ours: neighbouring tenement |
| Grzybowska part at −1287, −255 | 14.2 m tag, 39 × 19 m, LoD2 15 m | Grey pitched roof north across the drive, hiding the podium in h180 | not ours: separate Grzybowska block |
| West part at −1339, −214 | 14.2 m tag, 44 × 15 m, LoD2 18 m | Flat-roofed bar across the western lane in h060 | not ours: separate west block |
| Small entry at −1223, −196 | 4.3 m tag, 9 × 4 m, OSM only | At the foot of the east estate slab | not ours: estate entry |
| Small entry at −1227, −160 | 4.3 m tag, 10 × 3 m, OSM only | At the far side of the same slab, obscured in the orbits | not ours: estate entry |
| Small entry at −1278, −180 | 4.3 m tag, 9 × 4 m, OSM only | At the foot of the middle estate slab | not ours: estate entry |
| Small entry at −1333, −164 | 4.3 m tag, 9 × 4 m, OSM only | At the foot of the west estate slab | not ours: estate entry |

## Facade

On Bagno use the observed four groups of three broad openings along the main range. The street rhythm west to east is `[1, 1, 1]`, `[1, 1, -0.35, 1]`, `[1, 1, 1]`, `[1, 1, 1]`. The 12 broad bays pair two flats vertically inside each pale frame. Use slim terracotta panels, a dark mullion and recessed blue-grey glass. Put `kit_loggia` or `kit_balcony_run` behind the coupled bands on the visible projecting returns. At driving height, use dressed `kit_casements` with mullions on the lower residential bays and three-part shop glazing under the deep Bagno wall above. Use closing `kit_lobby` glass with slim metal mullions for the shop bays. The entrance interrupts the retail run with `[1, -0.65, 1.4, 1]`.

The Grzybowska main wall reads as twelve openings with a narrow blind seam, `[1, 1, 1, 1, 1, -0.35, 1, 1, 1, 1, 1, 1, 1]` in the face view. Each projection has three front bays, `[1, 1, 1]`, with smaller loggias facing the deep cuts. At the west end keep the two close residential openings `[1, 1]` and the five larger base openings `[1, 1, 1, 1, 1]`. Use `kit_shade` below the balcony bands and over the base glazing. Use low-cost panes on courtyard faces and in the upper paired grid. The east core is a broad dark ribbon with pale blind flanks `[-0.35, 2, -0.55]`. Two bays and a blind end `[1, 1, -0.35]` continue onto the east podium. The terrace returns use shallow panes inside the cuts, while the projecting fronts have glass loggias. Bagno entrance and core references include Mapillary `map_1125525048364836.jpg` and `map_188814693095511.jpg`. The elevated Hamilton May photo shows the Grzybowska rhythm above the lower neighbours.

## Roof

The top reference shows the western warm paved apron continuing around the tall range, with a pale flat setback roof running nearly the length of the shaft. Group the central vent bank and three small equipment groups in pale grey. The east core has a separate broad flat plant terrace and a compact high screen. Keep the west terrace single and the middle and east terraces two-stepped, with charcoal decks.

## Colour and material

Warm-white wall `#e4e4df`, terracotta accent `#b56554`, charcoal aluminium window frame `#535c60`. Use deep blue-grey glazing and rails. Warm aged paving `#8c7d73` runs beside the pale upper roof `#cbcdca`, above charcoal terrace decks `#737772`. The sheltered lower base is grey-beige `#9b9b93`. Use shared `M_STONE`, `M_PANE`, `M_PAVILION` and `M_LAMP` codes.

## Ground

Recess the Bagno shop line under the solid upper block. The later entrance has a shallow glazed canopy above the doors and slim metal columns beneath the overhang. Keep collision to the recessed solid base and keep the north drive open. Preserve the existing pavement along Bagno.

## Night and hours

Night check: no night photo (Bagno street frames and the usable exterior gallery are daylight, and the address searches gave other buildings), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | Narrow bay at the junction of the residential range and east core | Warm white | all night | kit_crown_band in stair-sized segments |
| lobby | Recessed Bagno entrance and adjoining storefronts | Warm white | all night at the lobby, dusk to 01:00 at shops | kit_lobby with closing glass at shops |
| aviation | Above the Bagno plant bank and the east core screen where height exceeds 55 m | Red | all night | kit_aviation |

By day and in rain: Low sun warms the Bagno frames and west terrace. The east core reflects the cooler sky. Wet pavement catches the warm entry light and scattered reflections from occupied flats.

## Detail level and budget

L2, fixed budget **2,950 triangles**, inherited from the existing site ceiling. The plan counts 2,754 including a conservative allowance for the shell, roof, shared lights and accent strips. Review the top and north and south orbits in Phase 1. In Phase 2 use the driving sheet at day, dusk, night and the dead of night.

```sh
python3 -I tools/facade_budget.py casement_dressed:24 casement:40 loggia:36 balcony_run:18 ribbon:25:3 panes:188 shopfront:12 canopy:2 shade:31 stair_strip:1:12 --base=644 --budget=2950
```

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| podium | Recessed base and common prism, kit_lobby and kit_canopy | 12.9 m, 19.1 m toward Grzybowska | Lower Bagno and north ledge | grey-beige M_STONE and M_PAVILION | Solid base and sheltered entry |
| terraces | Flat stepped prisms, kit_loggia and kit_balcony_run | 30.8 m west, 30.8/36.9 m middle and east | North of tall range | warm-white walls, charcoal decks | Three stepped projections and two open cuts |
| range | Rectilinear shaft, kit_rhythm, kit_casements, kit_panes and kit_shade | 50 m | Bagno and Grzybowska long faces | warm white, terracotta and charcoal frames | Large paired white frames |
| core | Joined shaft and kit_ribbon | 55 m | Mapped east outline | cool pale-grey stone and dark glass | Banded east end |
| crown | Setback slab and plant boxes | 54.1–56.8 m | Along Bagno shaft and over core | pale grey and weathered metal | Long raised roof strip and east screen |
| night | kit_crown_band, kit_lobby and kit_aviation | One stair stack, one lobby, two beacons | East junction, Bagno base and high plant | warm panes, M_PAVILION and M_LAMP | Homes and occupied entry after dark |
