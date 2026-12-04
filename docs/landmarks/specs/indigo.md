# Smolna 40

## 1. Identity

The hotel occupies the 1903 Branicki tenement on Smolna. Two ornamental
white street faces meet under a silver mansard punctuated by blue-green
roof boxes. The renovation added a contemporary east wing and roofed the
interior courtyard to make an atrium. Read the Smolna corner photo and
rear service views in `refs/indigo/photos/`.
[Warsaw architectural award archive](https://www.nagroda-architektoniczna.pl/nominations/przebudowa-i-rozbudowa-zabytkowej-kamienicy-przy-smolnej-40-na-hotel-i-biuro/)

## 2. Massing

3D check: refs/indigo/3dtiles/indigo_top.png 2026-12-01

The supplied source manifest dates this capture 2026-12-04.
Survey: `python3 -I tools/massing_parts.py -246,111,-135,188 --heights`.
The 31 m Smolna facade starts from (−195.2, 163.9) and runs east.
The 39 m west side bends slightly inward at the corner. Keep the
paired rear projections and the recess between them. Use 3.7 m as the
floor-height basis. The high historic base and upper rooms bring its
four wall levels to the measured eave near 20 m. The LoD2 run
centre at (−187.06, 143.34) falls inside the named ring. The OSM
plan encloses the atrium but has no separate roof or height for it.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Historic Smolna range and west return | Named 42-corner outline, 1190 m², OSM 14.2 m, main LoD2 bands 20–24 m | Four full historic levels and a tall mansard storey. The long west range wraps into the approximately 31 m Smolna frontage, with two shallow projecting bays. Light zinc slopes sit over a darker skirt | fixed: split off the modern wing; set the main eave at 19.6 m and zinc ridge at 24.6 m |
| East wing and rear projecting end | East arm of the mapped ring, roof run shared with historic wings | Dark slate wall face behind the white party wall, ground level and four hotel/office levels (3.7 m basis plus taller base); rectangular rear risalit and flat upper deck with raised mechanical strip. The long party wall facing the next court is pale | fixed: separate 23.5 m flat-topped wing with a 24.8 m plant spine, deeper rear end and narrow setback |
| Atrium and rear infill | Interior between the two arms, with a notch open behind it | Blue-grey barrel skylight bridges the wings roughly two metres below the mansard ridge, with a lower rear closure between the two projections | fixed: infill from grade and set a shallow segmented roof at 21.4–22.7 m |
| Four prominent roof boxes | Not individually mapped | Blue-green upper faces interrupt the dark mansard, two above Smolna and a pair along the west range | fixed: place plain roof volumes with blue-green caps in the matching positions |
| East adjoining part at −164, 133 | OSM 14.2 m, 1005 m²; LoD2 14–19 m | Lower white tenement with dark pitched roofs and its own enclosed yard | not ours: includes the adjoining Smolna frontage, which keeps its own model |
| Further east at −136, 127 | OSM 10.9 m, LoD2 8–16 m | Lower roof group beyond the adjoining tenement | not ours: separate city block |
| Pałac Branickich at −221, 162 | OSM 10.9 m, LoD2 14–16 m | Low pale palace across the open lane to the southwest | not ours: retains its street block and roof |
| Part at −226, 114 | OSM 7.6 m, LoD2 about 9 m | Shallow northern service building beyond the parking court | not ours: outside the hotel |

## 3. Facade

Smolna has nine main upper axes read west to east in the 341° face.
Use `kit_rhythm` weights `[0.9, 0.9, 1.5, 0.9, 0.9, 0.9, 0.9, 0.9, 1.5]`.
The 071° west face has ten upper axes south to north, with two wider
projecting bays. Use `[1.55, 1, 1, 1, 1, 1, 1.55, 1, 1, 1]`.
Use a tall ground base and three rows of ivory cross-bar casements
above it. Group a triple opening at each projecting bay with stacked
stone balcony runs. Keep the Smolna entrance as a single arch beneath
the central sashes. Use `kit_tenement_window` with hood and gable heads
where the photos show stone, and shade beneath the cornice and main
balconies. The historic rear end has two pale sash axes per row.
The modern rear end uses `kit_curtain` for two broad glazed modules
with a blind seam (`[1.2, 1.2, -0.4]`), over a pale service base.
The dark aluminium wing follows `office_rows`. The east party wall is
blind and the small rear end of the historic wing has sparse panes.

## 4. Roof

The top view `refs/indigo/3dtiles/indigo_top.png` shows a dark and silver
two-slope mansard wrapped around a central blue-grey barrel roof. Four
large box dormers have oxidised blue-green tops. Give the west roof's
north end a darker shallow hip. Along the east boundary use a flat deck
with a longitudinal plant bank, a short raised rear box and a lighter
rim. Leave the neighbour's roof east of the party wall with the city.

## 5. Colour and material

Historic wall `#e8e4dc`, shadowed stone accent `#a9a296`, ivory frames
`#fffdf7` and muted blue glass `#596e80`. Mansard slate is `#65707b`,
upper zinc `#939ca5` and the dormer caps `#72969a`. Rear wing walls
use `#59636b`, the flat deck `#71777d` and the atrium roof `#596f84`.
Use M_STONE for massing, M_PANE for windows and M_PAVILION at the lobby.

## 6. Ground

The Smolna arch sits within the front recess. The west service lane and
the recess between the projecting rear ends remain clear. The west wall
carries a small vertical HOTEL SMOLNA sign in warm ivory on dark metal
near the corner.

## 7. Night and hours

Night check: no night photo (hotel, architect and address searches found daylight exteriors and interiors), family default

Family: neon and letters, residential grid

Profile: hotel_grid

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | arched Smolna entrance | pale warm cream | all night | kit_lobby with M_PAVILION |
| letters | on the west face near the Smolna corner | warm ivory | dusk to dawn | kit_edge_line in M_LAMP |

By day and in rain: The west plaster catches the low sun while the atrium roof reflects the blue sky. The warm arch and fictional hotel letters make small pavement highlights in rain. Scattered hotel room lights remain late.

## 8. Detail level and budget

L2 triangle budget 1950. The full plan estimates 1722 triangles before
the build. Review the atrium and stepped roof in the top pair first,
then look at the street facades against the daylight and four-hour
sheets after shape review.

```sh
python3 -I tools/facade_budget.py tenement_window:12 casement_dressed:62 curtain:4:10 panes:18 balcony_run:6 gateway:1 shade:11 --base=460 --budget=1950
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| historic | L plan prism and two-slope mansard | 31 m by 39 m envelope, 19.6 m eave | Smolna and west return | M_STONE white plaster and zinc | Old shell wraps the atrium |
| modern | stepped flat prism and plant bank | 23.5 m deck and 24.8 m plant | east and northeast | M_STONE smoke-blue cladding | Distinct dark rear wing |
| atrium | setback closure and low barrel roof | about 10 m wide, 22.7 m high | between east and west ranges | M_STONE in blue-grey | Recessed blue roof fills the old open court |
| dormers | four flat-capped volumes | roughly 4 m wide | two on each historic front | M_STONE and M_PANE | Blue-green boxes in the mansard |
| street | kit_tenement_window, kit_casements, kit_balcony_run and kit_shade | nine and ten axes | white street faces | M_STONE and M_PANE | Projecting triples and pale sashes |
| entry | kit_gateway, kit_lobby and fictional sign | one tall opening and short vertical sign | Smolna and the west corner | M_STONE, M_PAVILION and M_LAMP | Warm door and readable hotel marker |
