# Kościół Stygmatów św. Franciszka

## 1. Identity

The Franciscan church at Zakroczymska 1 has a late-Baroque basilica behind
Boretti's classically ordered twin-tower front. Two copper spires, a
rounded west apse and intersecting green roofs identify the church from
above. Its attached red-tiled friary encloses a court against the north
side. [Franciscan history](https://warszawa.franciszkanie-warszawa.pl/przewodnik/historia-kosciola/)

## 2. Massing

Use the named church and friary outlines. The local origin is
(−1204.5, −2164.65), with the nave pointing to the Zakroczymska entrance
along (0.976, −0.218). Heights are local to each building's foot. The
church reads as two tall architectural tiers, with about 22 m to the high
eaves. The friary shows three levels where the grade exposes its low
ground tier (about 3.2 m per level).

3D check: refs/stygmatow/3dtiles/stygmatow_top.png 2026-12-04

Survey with `python3 -I tools/massing_parts.py -1255,-2245,-1155,-2130 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Church, −1204, −2165 | 32 corners, 49 × 24 m, 1051 m², tagged 14 m | Full church from apse to twin street towers, with a stepped roof cross section | fixed: retain the named footprint and split it by roof and wall height |
| Nave and chancel | LoD2 high bands about 23–25 m | Long green gable running about 41 m from apse spring to street front | match: 22 m eaves and 26.3 m ridge |
| Crossing and north and south transept arms | LoD2 upper bands; arms fall within the church ring | Equal green hips at the ends of the transverse ridge, intersecting the main roof at its height | fixed: hipped arms on the rebuilt church; the wartime dome is absent from the present roof |
| West apse | Rounded west end in named ring | Full-height cream semicircular end with a green half-cone | match: 11.2 m across, same spring and crown as the nave |
| Four low side ranges | LoD2 bands about 14–16 m | North and south lean-tos either side of the transept; plain green slopes | match: shed roofs climbing from 13.3 m at the outside to 16 m at the nave |
| Central Zakroczymska front | Shallow steps in the east end of the named ring | Two tall cream tiers capped by a triangular crown between tower shafts | fixed: approximately 14 m across with a 26.5 m crown |
| North belfry and spire | Projecting corner in the church outline; LoD2 spire samples to about 30.5 m | Square belfry set back above the lower shaft, dark green stepped helm and narrow lantern; the daylight street photo resolves the ribs and finial | fixed: 4.8 m lower shaft and 4.3 m upper shaft to 26.6 m, with a bulb, lantern and needle to 37 m |
| South belfry and spire | Matching projection at the other corner of the church | Matching square belfry, bulb, lantern and needle | fixed: mirror the north tower profile at the south corner |
| Friary, −1208, −2189 | 10 corners, 42 × 36 m, 1010 m², tagged 14 m | U plan attaches to church to enclose the open court | match: replace with three ranges and preserve the void |
| Friary west range | LoD2 roofs about 11–13 m | Long red gable by the lane behind the apse | match: 9.5 m eave and 13.8 m ridge |
| Friary north range | Same named ring and roof bands | Red transverse gable closing the court | match: 9.5 m eave and 13.8 m ridge |
| Friary east range | Same named ring and roof bands | Red gable on Zakroczymska reaches the north tower | match: 9.5 m eave and 13.8 m ridge |
| Friary court roof projection | Inside the named friary zone | Small shallow gray-green canopy on the inner east side near the north end | fixed: add the shallow canopy while leaving the central court open |
| Kamienica Fontany, −1159, −2175 | 17.5 m tag, LoD2 20–21 m | Tall pale building opposite the church | not ours: across Zakroczymska |
| −1168, −2196 | 14.2 m tag, LoD2 14–16 m | Small red-roofed range opposite the friary | not ours: separate property |
| −1169, −2142 | 14 m tag, LoD2 14–16 m | Turn in the red-roofed block south of Franciszkańska | not ours: street housing |
| −1190, −2136 | 14 m tag, LoD2 12–16 m | Red-roofed housing south of the transept | not ours: across Franciszkańska |
| −1214, −2237 | 10.9 m tag, anomalous LoD2 height band | Red-tiled Zakroczymska terrace north of the friary | not ours: separate row across the street toward the palace |
| −1210, −2224 | 6.6 m tag, anomalous LoD2 height band | Low end of the same separate group | not ours: beyond the friary's north wall |
| −1249, −2132 | 3.5 m tag, 27 m², OSM only | Small independent structure southwest of the grounds | not ours: separate plot |

The current roof description confirms the intersecting gables. The wartime
record describes the loss of the dome and drum in 1944. [Roof description](https://www.zabytkowekoscioly.net/mazowieckie/282-warszawa-kosciol-stygmatow-sw-franciszka-franciszkanow), [wartime account](https://www.centrumjp2.pl/wp-content/uploads/2024/10/Warszawa-miasto-wielu-religii_przewodnik.pdf#page=11)

## 3. Facade

On Zakroczymska the church has three principal axes, `kit_rhythm([1, 2, 1])`.
The center has an arched timber portal, one tall arched upper window and
a small crown opening. The tower faces use a narrow tall arch on the
belfry tier and smaller recessed openings below. Use `kit_gateway`,
`kit_tenement_window` with an arched head where the stone shows, and
`kit_lesenes` for the strong verticals. Keep the two main tier heights
separate with `kit_shade`.

Read the south church front as `[1, 1, 1.4, 1, 1, -0.65]` from apse
to tower: two high openings over the west low range, a larger one on
the crossing arm, two over the east range and a blind return at the
tower. The north face reads the same five high openings from the choir
to the first tower. Keep the lower north strip plain against the friary.

The friary's Zakroczymska front has eight sash axes in the street oblique,
`[1, 1, 1, 1, 1, 1, 1, 1]`, with a modest door occupying a lower bay.
Use `kit_casements` with crossbars and smaller upper sashes. Follow the
ten axes visible along the western lane as `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1]`,
with the southern end joining the church wall. The inner court takes plain panes in regular rows.
The street oblique is
`refs/stygmatow/photos/map_900826430766276.jpg`. [Skarbiec Mazowiecki front view](https://skarbiecmazowiecki.pl/co/kosciol-pw-stygmatow-sw-franciszka-serafickiego-ostrowski-chrystusa-dobrego-pasterza-warszawa-zakroczymska-1-55/1/1)

## 4. Roof

The top and orbits show copper green on the nave, transept hips,
lower sheds and half-conical apse. Keep the 26.3 m ridge intersection,
two octagonal copper bulbs under ribbed lanterns and needles, and the
lower central crown. Each needle reaches 37 m, 10.7 m above the nave
ridge. Use deep muted green on the tower roofs. Use warm red clay for
the three friary roofs and a small gray-green shallow cover on the
east court side. The friary roof keeps the three broad tile ranges at this
detail level, with the triangle allowance concentrated on the tower caps
and the Zakroczymska front.

## 5. Colour and material

Use light warm plaster `#e3d4b6` on the church, slightly warmer
`#d9c49e` on the front and `#d6bf9a` on the friary. The stone accent
is `#a49a84` and the frames are dark brown `#53443a` on the church
and light painted wood `#eee6d3` on the friary. Copper is `#7b9e8a`, tower
copper `#526c63` and the clay tile `#a05a49`. Use shared M_STONE
for the massing, M_PANE for ordinary glazing.

## 6. Ground

The church portal opens onto the small Zakroczymska forecourt. Keep a
clear margin along the south pavement and follow the descending grade
around the apse and outer friary walls with continuous building
collision. Keep the friary court open above grade.

## 7. Night and hours

Night check: no night photo (name, address and illumination searches found daylight views), family default

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | Zakroczymska front, towers and entrance surround | warm cream | dusk to dawn | kit_flood(FLOOD_CREAM) |

By day and in rain: Morning light warms the entrance and the south wall catches low afternoon light. In rain the small forecourt may catch a soft warm reflection below the entrance.

## 8. Detail level and budget

L2 triangle budget 1400. The pre-build estimate is 1256, including
480 for the phase-one massing and roof. The taller tower helms use
part of the allowance reserved for the facade. The side arches use
flat kit openings, and the ordinary sash bars and sills are simplified
where the view hides them. Use the top and orbit pairs and the day, dusk,
night and dead-of-night facade sheet.

```sh
python3 -I tools/facade_budget.py tenement_window:8 casement_dressed:20 casement:30 panes:40 gateway:3 lesenes:2:12 shade:16 --base=480 --budget=1400
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| nave | rectangular prism and gable | about 41 × 11.2 m, 22 m eave | long axis | M_STONE cream and copper | High green ridge |
| crossing | transverse prism and hips | 12.5 × 24 m, 26.3 m ridge | center of roof cross | M_STONE cream and copper | Intersecting rebuilt roofs |
| apse | half-round prism and half cone | 11.2 m wide, 6.2 m deep | west end | M_STONE cream and copper | Rounded sanctuary |
| sheds | four lean-to ranges | 13.3 to 16 m roofs | either side of nave and transept | M_STONE cream and copper | Lower aisles and chapels |
| front | wall volume and triangular roof crown | about 14 m across | Zakroczymska | M_STONE warm cream | Central crown between the towers |
| towers | paired square shafts, bulbs, lanterns and needles | about 4.8 m each, 37 m tips | street corners | M_STONE cream and dark copper | Twin spires |
| friary | three prisms with pitched tops and an inner roof projection | 9.5 m eaves, 13.8 m ridges | north of the church | M_STONE pale plaster and clay | Open cloister court |
| openings | kit_gateway, kit_tenement_window and kit_casements | three main church axes and regular friary sashes | both street fronts | M_STONE and M_PANE | Tall arches and small friary panes |
