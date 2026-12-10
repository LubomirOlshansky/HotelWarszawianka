# Dworzec Warszawa Gdańska

## 1. Identity

The above-ground station at the north end of Muranów has a long pale
forecourt bar, a broad swept hall behind it, low side wings and sloped
glass entrances. The railway and the M1 interchange share the site through
the below-grade concourse. The new western underpass links back to the
existing station and metro circulation.
[PKP PLK project notes](https://www.plk-sa.pl/o-spolce/biuro-prasowe/informacje-prasowe/szczegoly/warszawa-gdanska-gotowa-konstrukcja-nowego-tunelu-pod-torami-10920)

## 2. Massing

Use the named OSM ring centred around x −2009, z −2713. Set the local
origin at the southwest corner (−2023.1, −2683.1) with u = (0.932, −0.362)
and v perpendicular toward the south. Keep the roof swept toward the east
at the north end. The two glass entry roofs occupy the forecourt and the
west end of the rear hall respectively. Dimensions are above forecourt
grade. The check line uses the date requested for this lane. The 3D Tiles manifest
records the supplied set on December 5.

3D check: refs/dworzec_gdanski/3dtiles/dworzec_gdanski_top.png 2026-12-01

Survey `python3 -I tools/massing_parts.py -2055,-2741,-1960,-2670 --heights`.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Forecourt bar at −2010, −2695 | h 7.6 m, 45 × 10 m, LoD2 samples about 9 m | Two visible levels, a recessed lower row below the pale upper casing, dark flat roof | fixed: lower face set back, upper bar tops at 8.6 m, using two civic-height levels and a roof edge |
| Hall at −2008, −2718 | h 7.6 m, swept 26 × 35 m plan, variable LoD2 relief | Tall single hall seen at the tracks, with curved sides and dark broad roof roughly level with the front bar | fixed: keep the plan sweep and a shallow camber, 8.0–9.2 m, equivalent to two tall levels plus roof structure |
| East wing at −1991, −2720 | h 4.3 m, 11 × 25 m, LoD2 about 5 m | One flat-roofed level curving along the hall's east edge with a step near the north end | fixed: stepped plan capped at 4.8 m |
| West wing at −2019, −2715 | h 4.3 m, 29 × 21 m, LoD2 about 5 m | One low flat-roofed service arm and courtyard notch, with red access canopy outside | fixed: keep the two arms and the open notch, 4.8 m roof with a low red weather cover |
| Rear stair cover at −2028, −2726 | h 4.3 m, 14 × 6 m, OSM retail | Steel-blue sloping glass over the approach, lower than the hall, with a pale lift volume | fixed: use the stair canopy and lift mass in place of the retail box |
| North stub at −2001, −2732 | h 4.3 m, 3 × 2 m | Small grey stub at the back of the hall | fixed: keep it as a small side return below the main roof |
| Forecourt metro canopy | No separate roof in named polygon | Sloping blue-grey glass over the west stairs on the station side of the road | fixed: add a roughly 13 × 7 m canopy outside the bar, rising to about 4.0 m at the building end |
| Roof plant | No individual tags, flat LoD2 front roof | Small grey vents on the main bar and a few larger hoods on the hall roof | fixed: one group of low front ventilators and a few hall boxes |
| Rail hut at −1979, −2729 | h 4.3 m, 10 × 7 m detached | Brick-red service unit with black roof by the viaduct | not ours: standalone rail service building |
| Rail hut at −1967, −2727 | h 4.3 m, 10 × 7 m detached | Second red service unit on separate footprint | not ours: standalone rail service building |
| Forecourt box at −2037, −2680 | OSM h 4.3 m, 3 × 2 m | Small pale freestanding volume among the metro accesses | not ours: separate forecourt infrastructure |
| Forecourt box at −2039, −2673 | OSM h 4.3 m, 3 × 3 m round plan | Small round structure on the plaza | not ours: separate forecourt infrastructure |
| Forecourt box at −2051, −2676 | OSM h 4.3 m, 3 × 3 m | Detached plaza vent by planted strip | not ours: separate forecourt infrastructure |
| Tracks, canopies and viaduct | Separate rail, platform and bridge data | Tracks north of the hall and viaduct to the east | not ours: existing rail corridor and bridge assets |

## 3. Facade

The Słomińskiego bar has ten upper grouped bays
`[1, 1, 2, 2, 2, 2, 2, 2, 1, -1]`, including the blank end panel.
Use `kit_rhythm` to divide the clear field, `kit_curtain` for the two
continuous upper glazed groups and shallow `kit_shopfront` pieces at the
recessed ground level. Break the lower row at the deep entrance and the
metro canopy.

The end toward the viaduct is largely blind with three narrow openings.
Use `[-2, 1, 1, 1, -2]` there and `[-2, 1, 1, 1, 1, -1]` on the west
end and return. The west low service face uses `[1, 1, 1, 1, -1]`,
and the other low side has repeated smaller openings. Use `kit_casements`
with no extra surround on these white service walls. Along each long
curve of the hall count roughly ten grouped panes for `kit_ribbon`. The
track-facing tall face uses a slender curtain of about 16 visible
vertical bays `[-1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, -1]`,
with long unlit panes and continuous pale mullions.

## 4. Roof

The Tiles top shows a charcoal flat forecourt bar, two lower decks and
a broad charcoal hall roof with a gentle camber and skewed track-end
edge. The grey wall rim is narrow. Group low ducts in rows on the front
bar and reserve a few larger light-grey blocks on the hall. The two
sloping entrance roofs are dull steel blue, with a small terracotta cover
beside the west wing.

## 5. Colour and material

Use pale warm concrete wall `#c6c4ba`, brown-grey ground accent `#938677`
and dark blue-grey frames `#49585e`. Roof membrane is `#525760` and canopy
roof is `#647b87`. The hall roof is slightly lighter at `#5d6269`. Use
M_STONE for massing, M_PANE for windows and M_PAVILION for bright entrance
glazing.

## 6. Ground

The rail tickets and shops sit under the long upper bar. Keep the footway
open under its lip. Run shallow collision around the occupied volumes
and leave circulation around the plaza and services. The west forecourt
stair cover and rear enclosed access belong to the station silhouette.
Leave the metro platforms, passages below grade and railway platforms to
their city systems. Use the place name on the roof, omitting commercial
marks.

## 7. Night and hours

Night check: refs/dworzec_gdanski/night/dworzec_gdanski_night_1.jpg 2026-12-05

Family: screens and shop glass, neon and letters

Profile: public_dark

The exterior photo shows bright entrance glass and warm light on the
paving. The main hall's glazing is outside the frame. Its hours and the
roof lettering below are game defaults.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | lower rails beneath the sloping forecourt cover | cool-white glass with a warm floor spill | dusk to last service | kit_crown_band with M_PAVILION |
| lobby | recessed centre of front bar | neutral white | while the station is open | kit_lobby |
| letters | roof edge facing Słomińskiego | muted cream | dusk to last service | kit_letters with M_LAMP |

By day and in rain: South-west light warms the pale bar and the sloping canopy reflects the sky. After dusk the entrance reflects in the wet paving. Keep lettering and fixtures above lit glazing, with the wall and reflected spill dimmer.

## 8. Detail level and budget

L2 triangle budget 975. Pre-build estimate 888, including 330 triangles for the massing, roof plant and lighting allowance.

```sh
python3 -I tools/facade_budget.py ribbon:5:10 curtain:3:16 shopfront:9 casement:15 canopy:2 letters:1:64 --base=330 --budget=975
```

Review top and orbit pairs in Phase 1, then four street-scale day and
night looks after the facade and the light rows go in.

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| forecourt bar | box above recessed ground prism | 45 × 10 m, 8.6 m high | south edge of named outline | M_STONE pale concrete and brown-grey stone | Long floating white fascia |
| hall | swept plan and shallow cambered roof | 26 × 35 m, 8.0–9.2 m | between the bar and railway | M_STONE concrete and charcoal | Broad swept station hall |
| side wings | stepped flat prisms | 4.8 m roof level | east and west flanks | M_STONE | One level below main roof |
| covers | two sloped stair roofs and lift prism | forecourt 13 × 7 m, rear 16 × 6 m | south-west and north-west | M_GLASS_ROOF with M_PAVILION stair glass | Metro and rail connection |
| glazing | kit_rhythm, kit_curtain, kit_ribbon and kit_casements | one upper street band, tall track face, small wing rows | bar, hall and low wings | M_PANE, dark frames | Glazed public hall |
| entry and sign | kit_shopfront, kit_lobby, kit_letters | base bays and roof letters | forecourt face | M_PAVILION and M_LAMP | Entrance and station name |
