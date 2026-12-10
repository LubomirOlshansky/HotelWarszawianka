# Targowa, east frontage from Ząbkowska to Białostocka

## 1. Identity

The row starts at the corner court of no. 62. Its three restored stepped gables
lead into the long plain cornice of no. 64, the paired houses and alley of
no. 66, and the taller 1990–91 corner infill at no. 68. Across Białostocka,
the railway housing at no. 70 sets its main entrance back behind a
terracotta-roofed guardhouse and two projecting wings. The station parcel
continues north to aleja Solidarności. The Ząbkowska houses are separate sites.
[Heritage inventory](https://bip.warszawa.pl/documents/d/biuro-stolecznego-konserwatora-zabytkow/aktualny-wykaz-zabytkow-ujetych-w-gminnej-ewidencji-zabytkow-19-12-2024#page=159)
· [Targowa 62 restoration](https://przegladpraski.pl/jest-jedna-z-najpiekniejszych-na-pradze-kamienica-przy-targowej-odzyskala-dawny-blask/)
· [Targowa 68 construction](https://www.twoja-praga.pl/praga/ulice/2626.html)
· [Targowa 70](https://zabytek.pl/pl/obiekty/g-225409)

## 2. Massing

3D check: refs/targowa_east/3dtiles/targowa_east_top.png 2026-12-04

Survey: `python3 -I tools/massing_parts.py 810,-2270,970,-2040 --heights`.
The local origin is (858.8, −2143.0), positive u runs south along Targowa
(0.568, 0.823), and positive v points into the block. Heights are above the
local pavement. The floor count gives the height order at 3.2 m per residential
storey. Taller shop levels, historic floor heights and roof rises use the
street views and LoD2 height bands. Three-sided court wings follow the mapped
property lines. Keep the open courtyards and the alley at no. 66.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| 70 railway housing (856, −2214), north wing | One H/E-shaped outline, 2,920 m², h 20.8 m, LoD2 20–24 m | Five levels (about 16 m before roof adjustment). Long terracotta ridge runs towards the station, with a hip at Targowa | fixed: 17.8 m eave, 22.1 m ridge |
| 70 crossbar at the head of the forecourt | West-to-east waist of the same outline | Five levels. Matching tiled ridge across the sunken-in-plan entrance elevation | fixed: 17.8 m eave, 22.0 m ridge, retain forecourt depth |
| 70 middle rear wing | Centre arm of the same outline | Five levels under a shorter tiled hip, between two rear yards | fixed: 17.5 m eave and 21.4 m ridge, both yards open |
| 70 Białostocka wing | South arm of the same outline | Five levels, long terracotta hip to the rear, light street end | fixed: 18.0 m eave and 22.8 m ridge |
| 70 outer-wing cross-gables | Roof features within the LoD2 20–24 m bands | Two large gables interrupt each long outer roof edge towards the station and Białostocka | fixed: paired solid masonry gables on those roof faces |
| 70 Kordegarda (830, −2196) | Separate 232 m² outline, h 7.6 m, LoD2 8–12 m | Two levels (about 6.4 m) including roof accommodation. Red hip and small central street gable. Narrow gateways either side | fixed: 6.2 m body, 10.5 m hip and front gable |
| 70 garage (892, −2239) | 192 m², h 4.3 m, LoD2 about 4 m | Low one-level service range at far end of the rear court | match: retain the city garage |
| 70 fixture (825, −2189) | 6 m², h 4.5 m, marginal LoD2 | Small street-edge fixture beside guardhouse; roof uncertain | not ours: separate public-realm feature |
| 70 fixture (829, −2211) | 5 m², h 4.3 m | Small low forecourt fixture by the north end | not ours: separate fixture in the forecourt |
| 68 corner infill (887, −2149), Targowa | L-shaped 1,022 m² outline, h 24.1 m, LoD2 about 23–26 m | Seven levels (about 22.4 m), top row in the red mansard. Recessed corner balconies and broad staggered masonry bays | fixed: 20.3 m eave and 25.1 m roof, stepped masonry bays and a stack of five projecting balconies |
| 68 Białostocka wing | Long return of the same L | Seven levels. Red outer pitch and greyer flatter inner roof. High grey square cap at the east end | fixed: retain the L and darken the inward slope, with the grey end cap |
| 68 Białostocka attic bays | Integrated with the higher LoD2 roof band | Largest attic projections rise over the broad masses along Białostocka | fixed: three solid gabled roof projections |
| 68 metro fixture (856, −2168) | 12 m², h 3.2 m | Small separate piece beside the Białostocka crossing | not ours: metro infrastructure |
| 66 north house (893, −2123) | 425 m², h 17.5 m, LoD2 21–22 m | Ground shops plus four residential rows (about 16 m). Upright square front under a low red hip | fixed: 17.9 m eave and 21.0 m ridge |
| 66 north court wing | Narrow rear arm of the same outline | Lower wing under a thin red roof strip | fixed: 16.0 m eave and 19.3 m ridge |
| 66 south house (910, −2112) | 446 m², h 17.5 m, LoD2 about 22 m | Matching five-level frontage on the other side of the 7 m alley | fixed: 18.0 m eave, 21.1 m ridge, alley stays open |
| 66 south court wing | Long arm of second outline | Slender rear range with red ridge alongside the court of no. 64 | fixed: 16.0 m eave and 19.4 m ridge |
| 66 alley retail (905, −2110) | 34 m², h 4.3 m, weak LoD2 | Small low element behind the pavement line | not ours: independent kiosk volume, retain city geometry |
| 64 street range (931, −2099) | Solid 1,833 m² outline, h 14.2 m, LoD2 main band 19 m | Four levels (about 12.8 m before adjustment), flat cornice line and shallow charcoal roof | fixed: 15.1 m eave and 18.6 m ridge |
| 64 north wing | Side of same solid outline | Narrow charcoal sloping range between neighbouring court walls | fixed: open court, 14.5 m eave and 17.0 m ridge |
| 64 south wing | Side of same solid outline | Wider pitched range between courts at nos. 62 and 64 | fixed: open court, 14.7 m eave and 17.6 m ridge |
| 64 rear range | Back of same solid outline | Dark shallow ridge across the courtyard end | fixed: rear cross-range at 14.0–17.0 m |
| 62 street range (949, −2069) | Solid 1,844 m² outline, h 14.2 m, LoD2 18–19 m | Four levels (about 12.8 m before adjustment), pale grey-blue roof from the renovation capture | fixed: 15.5 m eave and 19.0 m roof, use zinc grey |
| 62 three stepped gables | Included in street range, no separate outlines | Restored in the August 2026 street images, the middle and two end crowns break the cornice | fixed: three solid stepped crowns reaching about 19.5 m |
| 62 north wing | Side of same solid outline | Grey lower court range shares party line with no. 64 | fixed: keep the court open, 14.2–17.0 m |
| 62 Ząbkowska wing | Other side of same solid outline | Long zinc-grey return with a slight taper along the street | fixed: 14.7–17.7 m |
| 62 rear range | Back of same solid outline | Grey hipped crosswing closes the open court | fixed: 14.0–17.0 m |
| 62 court part (955, −2078) | 12 m², h 4.3 m | Small fixture visible low in the yard; heritage listing records a shrine on the gate axis | differs: keep this small mapped part, with no footprint change |
| Białostocka 4 (921, −2184) | 799 m², h 14.2 m, LoD2 17–19 m | Independent grey corner court block inboard of no. 68 | not ours: its own Białostocka address |
| Białostocka 6 (944, −2193) | 310 m², h 17.5 m, LoD2 20–21 m | Independent taller grey street house | not ours: beyond the Białostocka return |
| Białostocka 6 rear (947, −2177) | 102 m², h 17.5 m, LoD2 20–21 m | Narrow grey rear range | not ours: Białostocka 6 yard |
| Białostocka 8 (961, −2211) | 285 m², h 14.2 m, LoD2 about 17 m | Lower grey street house | not ours: beyond the Białostocka return |
| Rear housing (967, −2137) | 269 m², h 14.2 m, LoD2 locally about 20 m | Tiled rear range beyond the Targowa yards | not ours: separate inboard outline |
| Rear commercial (958, −2159) | 1,399 m², h 7.6 m, LoD2 7–10 m | Low pale commercial roof and long dark ribbed bays | not ours: behind the row |
| Service part (930, −2153) | 14 m², h 4.3 m | Minor ground piece at rear boundary | not ours: inboard service part |
| Service part (919, −2144) | 27 m², h 3.5 m | Shallow rear annex next to the tall house | not ours: separate mapped projection at rear court |
| Service part (925, −2153) | 24 m², h 3.5 m | Another low piece by the inboard passage | not ours: separate mapped part |
| West building (826, −2056) | 205 m², h 17.5 m, LoD2 20 m | Separate pitched house west of the tracks | not ours: opposite frontage |
| West building (817, −2079) | 1,440 m², h 14.2 m, LoD2 18–19 m | Separate west-side court block | not ours: opposite frontage |
| West building (838, −2054) | 743 m², h 14.2 m, LoD2 18–19 m | Grey roof of another west-side building | not ours: opposite frontage |
| Station and shopping centre | Named outline centred at 926, −2347, beyond the survey box | Large silver decks and round roof lantern occupy the Solidarności corner | not ours: station parcel |
| Ząbkowska north frontage and Bazaar | Separate sites south and east of the survey front | Fronts visible along Ząbkowska, behind the turn at the end of the row | not ours: separate lanes |

## 3. Facade

The August 2026 street views and the 3D obliques show the following rhythms.
Read Targowa north to south. A negative unit is a narrow opaque stair or
wall interval in `kit_rhythm`. Carry the upper rhythm to each full storey,
using the shop and gate plan for the ground floor.

| face | kit_rhythm | floors and emphasis |
| --- | --- | --- |
| 70 Targowa, north and south wing ends | `[1, 1.2, 1]` each | Four upper rows over the tall ground floor. Centre the end balcony on the broad axis |
| 70 court head visible from Targowa | `[1, 1, 1, 1.2, 1, 1, 1]` | Four upper rows and a centred taller entrance |
| 70 Białostocka | `[1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1]` | Four upper rows, with wider groupings where the wall steps |
| 70 station-side return | `[1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1.2, 1, 1, 1, 1.2, 1, 1, 1]` | Four upper rows, with groups aligned to the tiled roof breaks |
| 70 guardhouse street face | `[1, 1, 1.2, 1, 1, -0.45, 1]` | One tall arched row with an end door. Three narrow attic openings in the central gable |
| 68 Targowa | `[1.6, 1, 0.7, 1.25, -1, 1.4, 1.25, 1.13]` | Five main residential rows, then smaller dormer row. Wider corner loggias, a recessed blind interval and groups aligned to the projecting masonry |
| 68 Białostocka | `[1.6, 1, 1, -0.45, 1, 1.1, 1, 1, -0.45, 1.15, 1, 1, 1, 0.85, 1.1, 1]` | Five main rows, then red dormer band. Deep brown openings below |
| 66 north and south fronts | `[0.9, 1.15, 1.15, 0.9]` each | Four upper rows. Balcony run over the two middle openings |
| 64 Targowa | `[0.8, 0.8, 1, 1.15, 1, 1.15, 1, 1.15, 1, 0.8, 0.8]` | Three upper rows. Paired end bays, two balcony stacks, tall arch at the shop base |
| 62 Targowa | `[0.85, 1.2, 0.85, 0.85, 0.85, 0.85, 1, 1.4, 1, 0.85, 0.85, 0.85, 0.85, 1.2, 0.85]` | Three upper rows. Roof crowns above the three wider axes, restored iron balconies at those axes |
| 62 Ząbkowska | `[-1.7, 1, 1, -1.0, 1, 1, 1, -0.8]` | Mostly plain return, with a blind corner and groups of smaller openings farther east |

Heritage fronts use pale frames with tee bars at the railway wing ends
and mullions on simpler sashes. No. 62 uses round heads at the crown
groups and no. 64 uses a mix of hoods and lintels on its first residential
floor. Cornices, balcony lines and plinths break the taller walls.
The corner balconies at no. 68 sit in front of dark loggias and the
projecting masonry carries grouped glazing. Courtyards and the station-side
wall of no. 70 use simple punched panes. The Białostocka side receives
frames and shaded reveals, with the longer runs simplified to suit the
site budget.

## 4. Roof

Read `targowa_east_top.png` and the west orbits. No. 70 has three long red
crosswise hipped ranges and a red transverse ridge at the forecourt head.
The outer railway wings carry pairs of cross-gables. The guardhouse has a
red low hip and central street gable. No. 68 has the
steeper terracotta street pitches and broad muted charcoal inner slopes,
with solid gabled attic projections and a flat grey eastern cap. The two no. 66 ranges have red street and
courtyard roofs. The two full court rings to the south use dark grey (64)
and grey zinc (62). The pale areas on no. 62 in the capture are consistent
with the renovation stage. The model uses the zinc colour and rebuilt
stepped gables seen from street level. Eighteen chimney groups sit along
the historic ridges and the inner roof edges.

## 5. Colour and material

Walls and roofs use shared `M_STONE`. The table gives wall, trim or balcony
accent, and window frame separately. Windows and shops use scheduled
`M_PANE` glazing. The railway court and guardhouse entrances use
`M_PAVILION` lobby glass.

| range | wall | accent | frames | roof |
| --- | --- | --- | --- | --- |
| 70 housing and guardhouse | warm limestone `#c2af97` | dark stone `#817064` | pale ivory `#f0e8d7` | terracotta `#a8614c` |
| 68 | dusty brown pebble dash `#8b6656` | dark balcony concrete `#524238` | off-white `#e4dcd0` | muted red `#a05e51`, inner charcoal `#53545a` |
| 66 | grey-beige `#aaa597` | muted grey `#716e65` | ivory `#e5e0d4` | muted rust `#96685c` |
| 64 | warm putty `#b7ad9a` | cool dark base `#66696a` | white `#ece6db` | charcoal `#575a62` |
| 62 | ochre stone `#c5ad8b` | dark iron `#655348` | creamy white `#f2ead8` | grey zinc `#79828b` |

## 6. Ground

Use collisions at the building ranges and keep the neck of the no. 66 alley
clear. At 62 and 64, the high arched openings read as `kit_gateway`; the
gate axis at 62 leads to the shrine. At 70 the tall central door and the
two gaps beside the guardhouse lead to the front court. The `yard_finder.py`
survey found a 397 m² forecourt and a connected 1,125.5 m² rear yard at 70
using the baked OSM outlines. The solid baked rings at 62 and 64 hide their
courts from that pass. The top view and heritage survey establish those
courts and the gateway locations. The arched tenement gates read as
closed or dark passages with the building collision behind them. The
station approach and metro entrances stay clear. The 29 shop openings
use `kit_shopfront` with coloured fascias and plain glass.

## 7. Night and hours

Night check: no night photo (address searches and street captures show the row in daylight or twilight; the wet-night drive faces the station junction), family default

Family: residential grid, screens and shop glass

Profile: flats_warm

The wet-night frame at the station junction shows the amber street spill
and strong reflections used for pavement context. The target buildings'
windows use the housing family default. Shop glazing takes the existing
ground-floor `public_dark` profile, with fewer panes lit late. The
December 2019 daylight pass shows warm shop glass below the darker brick
base of no. 68.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | warm glazed door at the head of 70's front court | amber cream | dusk to dawn | kit_lobby |
| lobby | guardhouse entrance and flanking panes toward Targowa | warm amber | dusk to dawn | kit_lobby and kit_crown_band |
| lobby | selected tram-side shop bays at 62, 64, 66 and 68 | warm white | dusk to 01:00 | kit_shopfront for the glass; timed shop closure needs a kit control |
| stairwells | no. 68 court-side entrance stacks | muted warm white | dusk to dawn | kit_stair_strip with flats_warm |

By day and in rain: Late sun warms the tram-facing plaster and the red
roof edges at no. 70. The pavement picks up small pools from the shop glass
and street lamps, with scattered upper panes thinning out late.

## 8. Detail level and budget

L2 triangle budget 6500. Block-size exception for five properties sharing
one site budget. The pre-build facade estimate is 5892 including
650 triangles for the massing and silhouettes. The block uses shared
city meshes. Keep the three gables, the court voids and the roof colour
breaks at driving zoom. Review the isolated top and orbit sheet for phase
one and the driving-zoom day and night sheet after the facade pass.

```sh
python3 -I tools/facade_budget.py casement_dressed:221 casement:75 tenement_window:24 panes:170 balcony_run:26 loggia:14 shopfront:29 gateway:3 shade:35 stair_strip:4:5 chimney:18 --base=650 --budget=6500
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| railway | four joined pitched ranges | 65 × 82 m envelope, 22.8 m high | 70 | M_STONE limestone and tile | Three red parallel roofs and deep entrance court |
| guardhouse | hipped low block with gable | 25 × 9 m, 10.5 m high | street edge of 70 | M_STONE limestone and tile | Freestanding low gatehouse |
| infill | tall L with two roof pitches and one cap | 33 × 64 m envelope, 25.1 m high | 68 and Białostocka | M_STONE pebble dash, tile and slate | Corner step and court open to the south |
| pair | two L-shaped ranges and red hips | 13 × 48 m each, 21.1 m high | 66 | M_STONE plaster and tile | Matching tall fronts separated by the alley |
| plain court | four ranges around void | 32 × 62 m, 18.6 m high | 64 | M_STONE plaster and charcoal | Long straight cornice above the gateway |
| gabled court | four tapered ranges and three stepped crowns | 34 × 58 m, 19.5 m high | 62, Ząbkowska end | M_STONE ochre plaster and zinc | Three gables over an open courtyard |
| openings | casements, balcony runs, loggias and court panes | counted by face | housing elevations | M_PANE and M_STONE | Heights and relief from the street photographs |
| ground | shopfronts, stairs and arched gateways | shop height, one ground level | tram front and courts | M_STONE and M_PAVILION | Continuous pavement and clear gates |
