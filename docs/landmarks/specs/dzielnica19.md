# Wola's "19. Dzielnica": the estate's five west houses and NOHO ONE's building site (sites `d19`, `noho`)

Neighbours with specs of their own: the four east houses ([d19_east](d19_east.md)), the Towarowa Towers'
quarter ([asbud](asbud.md)), the three stepped houses between the estate and the site
([noho_strip](noho_strip.md)) and the works' old office ([noho_office](noho_office.md)).

F's ask (2026-11-07): "make the dzielnica 19 like real, and the construction work where Polfa was
and NOHO ONE in construction", with eleven photos.

## Sources

- F's eleven photos (2026-11-07, kept in the project files, never in the repo): three drone views of
  the estate (cream blocks with brown window frames; a plaza with dark grey frames and a grass mound),
  the courtyard with the glass footbridge, five photos of the Towarowa Towers (dark blue glass, gold
  and orange frames, white spine, orange base, the ASBUD mark on the crown), a satellite crop of
  Kolejowa, Przyokopowa and Kasprzaka, Street View of the estate's last stage as concrete frames, the
  drug works' plot as a site (a long concrete frame, a green tower crane, pallets of white, blue and
  pink insulation, cabins, cars, sand) and NOHO ONE's hoarding on a frame.
- whitemad.pl, architekturaibiznes.pl, eurobuildcee.com: NOHO ONE (BBGK Architekci) is on the former
  Polfa pharmaceutical works, about 5 ha by Prosta/Kasprzaka; precast concrete and stone, round
  columns, cornices; the "cascades" are terraces stepping down from penthouses; the first phase has
  its permit; Atlas Ward builds it.
- May 2, 2026 view from Kasprzaka: refs/wola_noho/street/map_1640936440493417.jpg. The navy
  hoarding and a dark billboard stand in front of an open yard, with the stepped phase-one houses
  rising to the south. The orbits in refs/wola_noho/3dtiles/ show the same open yard, service lanes,
  cabin rows and the cranes along the stepped houses.
- otodom/tabelaofert listings: "19. Dzielnica" is the estate on Kolejowa and Przyokopowa.
- OpenStreetMap: the plot is `landuse=construction`; the estate is 65 mapped parts (podiums 4.3 m,
  blocks 14-34 m, set-back top floors), 63 of them in `d19` and two in `kolejowa43`; the Towarowa
  Towers are two 96.7 m `apartments` outlines.
- The 2026-12-20 survey, [docs/areas/d19-noho-survey.md](../../areas/d19-noho-survey.md): Google 3D
  Tiles (top and eight orbit views) and Street View, mostly June 2026, both in `refs/d19_estate/`
  (reference only, never in the repo). F's eleven photos were not on the Mac for the survey or for
  the 2026-12-22 rewrite, so what this spec says they show is carried over from 2026-11-07.

Brand rule: the site's name is the parody OHO ONE, the contractor's ATLAS WIATR, the developer's
ASBUDKA. The billboard is plain. The estate's name is a place name (like Osiedle Za Żelazną Bramą). The card does not name
the drug company: "medicines were made here".

## 1. Identity

`noho`: the former drug works' plot on Kasprzaka as NOHO ONE's live building site (parody OHO ONE), an
open work yard with navy hoarding, a billboard and three cranes along its southern edge. `d19`: the west houses of the "19. Dzielnica" estate
on Kolejowa and Przyokopowa, H05, H06, H07, H10 and H11, each in its own look since 2026-12-26. Kolejowa 43
(the south wing of H10) is a site of its own, `kolejowa43` ([spec](kolejowa43.md)).

## 2. Massing

3D check: refs/wola_d19s/3dtiles/wola_d19s_top.png, with refs/wola_d19n/3dtiles/wola_d19n_top.png and refs/wola_noho/3dtiles/wola_noho_top.png, 2026-12-26

Frame D19_O/A/B: u along Kasprzaka (east), v into the plot (south). `noho`'s zone is the
OpenStreetMap `construction` outline (NOHO_PLOT). Keep the earth open between Kasprzaka and the
southern work lane. The May street photo shows the stepped houses beyond the open yard. The
developer's first phase consists of those three nine-storey houses, already represented by
`noho_strip`. The two former frame models duplicated that phase, so the plot carries only site works.
`d19` draws the parts listed in `D19_HOUSES` (wola.gd) for the five west houses, each upper part as a
volume of its own on the house's podium (`wola_d19_west.gd`). `python3 -I tools/d19_footprints.py
--check` compares list, rings and map.

**The estate's houses.**

Parts are indices into `game/map/centrum.json` `buildings`. The game finds them by first point and
height, because the streamed city's `site_parts` list has other indices.

| house | where | blocks | podiums and canopies | look |
| --- | --- | --- | --- | --- |
| H03 | Kolejowa 49A "B", north-east corner | 11973-11977 | 11978 | [d19_east](d19_east.md) |
| H04 | centre -2838, 713 | 11979, 11980, 12860 | 11983; canopies 11981, 11982 | [d19_east](d19_east.md) |
| H05 | centre -3039, 799 | 11996, 11997, 11998, 11999, 12000 | 11971, 11972 | smooth white bands, staggered broad loggias and timber boxes |
| H06 | centre -2931, 751 | 11984 | 11985 | slate walls, white window frames and stepped white balconies |
| H07 | centre -2918, 802 | 12021-12024 | 12025 | sand walls, jumping windows, dark red shutter panels |
| H08 | centre -2828, 769, on the east green | 12016-12020, 12026-12031 | 12032 | [d19_east](d19_east.md) |
| H10 | centre -2981, 865, without its south wing | 11986-11991, 11993, 11994, 12004, 12861, 12862 | 8801, 11995 | pale stone lattice, one deep loggia a cell; two blank ends |
| H11 | Kolejowa 45 | 12015, 12040-12042 | 12043 | darker sand, jumping windows, dark red shutter panels |
| H12 | Kolejowa 49A "Miau Grau", on the east green | 12033-12038 | 12039 | [d19_east](d19_east.md) |

Not in `d19`: 11992 and 12863 (Kolejowa 43, site `kolejowa43`); 5619, the 69 m2 retail pavilion on the
east green, taken by the old polygon and left to the map since 2026-12-22; 12013 and 12014, two 2 m2
canopies inside the ring that are under the 4 m2 the builder draws.

**Volumes against the 3D view.**

Heights are OpenStreetMap tags. Against the 2026-12-26 top views the mapped outlines agree to half a metre.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| H03 | 6 parts, 4.3-34 m, podium 2327 m2 | an angular U round a court; its east end is lost in a missing tile | match: the outline where the view has it |
| H04 | 6 parts, 4.3-27.4 m, podium 1078 m2 | one long slab with a set-back top | match: outline and set-back |
| H05 | 7 parts, 4.3-34 m, podiums 244 and 1245 m2 | a bent slab, higher at its west end | match: outline and the high west end |
| H06 | 2 parts, 4.3 and 27.4 m, 1129 m2 | one long slab, plant along the roof | match: the outline |
| H07 | 5 parts, 4.3-34 m, podium 2715 m2 | blocks round a court, the north-west one higher | match: outline and steps |
| H08 | 12 parts, 4.3-27.4 m, podium 3449 m2 | four ranges round a planted court | match: outline and court |
| H10 | 13 parts, 4.3-30.7 m, podium 3314 m2 and court deck 1504 m2 | ranges round a court open to the south-east | match: the outline |
| Kolejowa 43 (11992, 12863) | 27.4 m, 769 m2 | the south wing of the same court | not ours: site `kolejowa43` builds it |
| H11 | 5 parts, 4.3-27.4 m, podium 3481 m2 | ranges round a court, stepped in the south-east | match: outline and steps |
| H12 | 7 parts, 4.3-34 m, podium 2391 m2 | curved ranges round a court | match: outline and court |
| pavilion 5619 | 4.3 m, 69 m2, retail | a small low roof on the green | not ours: the city builder draws the map's pavilion |
| `noho` plot | `landuse=construction` | graded earth, tracks, spoil, low cabins and diggers | match: keep the open yard and its low work areas |
| Temporary site works | within the plot | long cabin row on the south service lane, a compact central pad and equipment to the east | fixed: two-high cabins, small slab with starter bars and formwork stacks |
| Phase-one houses | no mapped part | three stepped blocks across the southern work lane | not ours: site `noho_strip` builds all three |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| H05 west | Przyokopowa | 270 | refs/wola_d19/street/map_611989026860050.jpg (2021-06-04) | yes | Broad smooth white fields, wide recessed loggias and timber panels beside the doors; the old works stand across the street |
| H10 west | the path and lawn west of the estate | 270 | refs/wola_d19/street/map_295118768941537.jpg, refs/wola_d19/street/map_166212522000379.jpg | yes | Pale stone lattice of deep loggias with warm reveals and glass rails, shops behind stone piers |
| H07 street | the inner street | 90 | refs/wola_d19/street/map_319709056361491.jpg | yes | Sand wall between pale floor lines, windows of two widths that jump from storey to storey, dark red folding shutters, a dark glazed ground floor |
| H11 east | the inner street towards the east green | 90 | refs/d19_estate/streetview/qeBoQ9rrn6M48IxLvEX60Q_h254.jpg | yes | 8 storeys of beige wall between pale floor lines, punched windows of two widths, loggias with rust-brown folding shutters, a dark glazed ground floor |
| H06 south | the inner square | 0 | refs/d19_estate/streetview/ViFpZ3fEjGa2nb87H9j4Bg_h009.jpg | yes | Dark slate with white windows and stepped white balconies |
| courts and backs of the five houses | inward | 180 | none (the courts are closed to the street cameras) | no | The orbit views show the same windows and loggias carried round into the courts |
| H10 south | ul. Kolejowa | 0 | refs/kolejowa43/streetview/UM8SUyhcWyXsxlCE0cUgzQ_h301.jpg | no | Kolejowa 43, built by its own site and spec |
| `noho` | Kasprzaka | 180 | refs/wola_noho/street/map_1640936440493417.jpg (2026-05-02) | no | Navy board wall, one large dark billboard on posts, and the stepped structures and pale crane seen across the yard |

- Hoarding: 2.4 m navy boards with OHO ONE along Kasprzaka and the east street, galvanised panels
  elsewhere and two gates. The plain billboard stands behind the Kasprzaka boards.
- H05: openings up to 4.5 m wide shift half a bay on alternating rows, with roughly 1 m white
  bands, clear rails and an orange-brown timber panel at the side of each opening. H10 keeps its
  aligned stone lattice and deep loggias.
- Estate: a ground floor of shop glass between piers under a podium roof with gardens; above it every
  upper part gets its house's own front on each wall that no neighbour covers (`_dw_volume`), courts
  included.
- Walls that meet in a corner sink or tuck their piers by a few centimetres, so nothing flickers.

## 4. Roof

Cool grey estate decks vary slightly by house, with long rows of air handlers and low connecting ducts.
H07 and H11 keep their plant behind a second parapet. Podiums carry gardens. The cabin row
is the largest roofed structure in the yard.

## 5. Colour and material

Open yard: concrete #b8b5ae, hoarding navy #242e45, galvanised panels #8e9497, pale cabins and
red-and-white or pale cranes. Estate: H05 white #e6e5df and wood #a5623a; H06 slate #83878b
and white #e3e2dc; H07 sand #c9c1b2 and red #7a4238; H10 stone #dcd6ca and wood #b08a60; H11 sand #bdb6a8 and
red #6b3d36; deck base #77797a, garden #6a7752, glass #51656e.

## 6. Ground

The two pairs of ruts on each work route follow the terrain. Sample yard props and hoarding in
place, and leave the two fence gates open. The laser-scan trees on the cleared plot are dropped.
The estate's blocks and the fence runs have car collision.

## 7. Night and hours

Night check: no night photo (Street View and 3D Tiles are daylight only; F's photos are not on this Mac), family default

Family: residential grid, neon and letters

Profile: flats_warm

The estate's windows are lit one by one by the kit's home profile; the building site keeps its signs and
crane lamps.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| letters | OHO ONE on the hoarding | the signs' own colours | all night | neon_signs LANDMARK_WORDS |
| aviation | a lamp on top of each of the three cranes | red | all night | _red_lamp |

By day and in rain: low sun catches the pale loggia rims and the cabin roofs; on a wet night the inner streets mirror the lit windows and the red crane lamps.

## 8. Detail level and budget

L2, with a block-size exception for the five houses on `d19`. Triangle budget 37779 for `d19`
(31482 measured) and 4919 for `noho` (4099 measured). Geometry goes into the loggias, roof plant
and visible yard activity.

## 9. Parts table

| Part | Shape | Size | Position (u, v) | Material | Feature |
| --- | --- | --- | --- | --- | --- |
| Concrete pad | slab with starter bars | 23 × 22 m | (138, 80) | concrete, steel | work in progress |
| Cranes | masts, jibs and counter-jibs | 39, 45 and 50 m masts | (26, 157), (119, 136), (174, 119) | red-and-white and pale steel | lamps above the southern edge |
| Yard | cabins, formwork, container, skip, heaps, excavators and cars | cabin row 42 × 6 m | along the service lane and across the plot | grey roofs, timber, steel, insulation | low construction activity |
| Tracks | paired compacted wheel ruts | 2.4 m across | from the gates through the yard | earth | traffic pattern visible from above |
| Hoarding and billboard | boards with a separate plain panel on posts | 2.4 m hoarding, 15 × 4.85 m billboard | Kasprzaka and around the site | navy boards, galvanised panels | OHO ONE and two gates |
| Estate houses | mapped volumes on podiums | 5 houses, 4.3-34 m | D19_HOUSES | stone, slate and sand walls, loggias and windows | one look a house |
