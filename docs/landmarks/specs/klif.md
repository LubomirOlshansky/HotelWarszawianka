# Dom Mody Klif i wieża biurowa

## 1. Identity

At Okopowa 58/72 in Wola, a two-storey fashion mall shares a frontage with
Klif Tower and a multi-level car park. Silver diamond facets face Okopowa.
The open north deck and the glass office tower mark the start of the long
curved mall from the air. [Klif complex](https://warszawa.klif.pl/klif-tower/),
[Grupa 5 Architekci](https://www.grupa5.com.pl/projekty/dom-mody-klif)

## 2. Massing

3D check: refs/klif/3dtiles/klif_top.png 2026-11-30

Map query `python3 -I tools/massing_parts.py -3120,-1605,-2840,-1200 --heights`.
The named retail ring has 78 vertices, a vertex mean of (-3046, -1387) and
bounds of 151 × 151 m in world axes. The 96 × 172 m below are measured along
its own axes. The parking and office outlines share edges with the mall or
one another. They are selected inside their respective footprints.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Mall at (-3046, -1387) | Named retail, 10.9 m map height, 96 × 172 m, 12,004 m². Main LoD2 roof 10 m | Two retail levels below a flat south roof. Long west flank, smooth eastern curve and acute southwest corner | match for the plan and main height |
| North parking deck at (-2984, -1514) | Unnamed parking outline, 86 × 48 m, 3,201 m², 7.6 m tag and about 7 m LoD2 deck | Light open upper surface, curved north and east end, striped fascia and a ventilated level beneath | fixed: join the mapped parking outline to the retail hall and open the parking level |
| Parking ramps | No distinct OSM outline or elevated route | Two inclined runs feed the parking levels, with a visible opening near the eastern edge | fixed: rebuild the lower approach and the open ramp to the roof |
| South roof hall and plant | LoD2 has about 925 m² at 13 m near (-3014, -1379) | Bean-shaped light-grey hall south of centre, flat mid-grey roof with grouped ventilation boxes and dark sloped light nearer the deck | fixed: separate the raised hall, pitched rooflight and plant banks |
| Office tower at (-3027, -1508) | Unnamed office outline, 38 × 16 m, 586 m², 53.8 m tag. LoD2 levels near 56, 60 and 61 m | North-west end of the deck. About 14 regular window rows over a tall columned base, with a crown and stepped roof plant | fixed: take the mapped tower into this site and use the LoD2 crown and plant heights |
| East apartment rows | Slabs of 17.5 m along the access lane and shorter 37.3 m tower plans farther east | Four parallel residential slabs between the mall and taller flats | not ours: the access lane separates them from the mall |
| South school at (-3050, -1276) | Unnamed school outline, 14.2 m, 1,272 m² | School and pitches across the southern service lane | not ours: separate school grounds |
| Southwest tower blocks and the southern point blocks | Outside the three outlines. Several 37.3 m point blocks in the extended query | Residential towers beyond the sharp southern tip | not ours: separate residential sites |
| North school at (-2983, -1565) | School outline, 10.9 m map height with LoD2 levels from 7 to 14 m | Separate angled buildings beyond the curved parking end | not ours: separate plot across the drive |

## 3. Facade

The Mapillary approaches in `refs/klif/photos/SOURCES.md` establish the
parking-side hierarchy. The loading edge and curve use the 3D obliques.
The west wall is mostly silver folded metal. It rises over a dark glazed
base with breaks for entrances. Put the steel canopies and lit doors
within the glass runs. The east curve reads as a cool-white ribbon above
grey service walls. The parking deck has two narrow white stripes across
its dark, open level. At the office, the longer elevations use grey
spandrels and continuous dark-blue window bands. The narrow ends have
taller pale-blue curtain glass. Silver columns hold up the projecting
shaft around a set-back lobby.

| Front | Rhythm from the parking and street approaches |
| --- | --- |
| West mall, south to north | Long folded bands over three runs: `[1,1,1,2,1]`, two `[1,1,2,1,1]` groups, and `[1,2,1,1]`. Wide bays mark entries or anchor glazing |
| South and east mall | Long solid service runs, with local `[1,2,1]` glass and doors below the white band |
| Parking | Continuous openings between posts, with closer spacing around the curved end |
| Office | Fourteen repeated window bands on the wide faces, grouped into 9 bays per row. Narrow curtain ends have 5 bays over the lobby |

## 4. Roof

The local 3D Tiles top view shows a mid-grey membrane, a lighter drive deck
and a small white-edged tower roof. Group mall plant into about a dozen
banks, leaving broad areas of plain membrane. The bean hall has a rounded
south end and a pinched north shoulder. A separate pitched dark rectangle
sits on the north third of the membrane. The deck uses paved aisles, short
white stall ticks and thin perimeter rails.

## 5. Colour and material

Use cool-white fascia (#e0e4e6), medium silver outer panels (#a4acb4), and
charcoal frames (#343d47). Blue-grey mall glass and green-blue tower end
glass sit within those frames. The roof membrane is mid-grey (#868c95).
The paved parking surface is lighter (#acb1bb). Use the existing shared
building and glazing materials.

## 6. Ground

The west entrance canopies face the mapped surface parking and tram road.
Klif lettering sits above the prominent entrances. The tower's glass base
is set back behind slender columns. Collision follows the mall's solid
perimeter and the tower and parking cores, with individual boxes at supports.

## 7. Night and hours

Night check: refs/klif/night/klif_night_1.jpg 2025-11-30 and refs/klif/night/klif_night_2.jpg 2025-11-30

Family: screens and shop glass, office tower

Profile: retail_podium for mall and parking entries, office_rows for the tower.

The 2025 evening photos show the pale mall front behind bright car-park
lamps and a mostly dark tower with a few warm office rows. Use a subdued
cool wash on the silver west face and a restrained office-family crown.

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | West diamond cladding | Cool soft white | All night | `kit_flood(FLOOD_COOL)` |
| edges | Parking-deck lamp heads and entrance canopy strips | Cool white | All night | `M_LAMP`, `kit_edge_line` |
| letters | Above the main retail entrances | Rose red | All night | Shared sign lettering in `M_LAMP` |
| lobby | Retail entry panes and west office lobby | Warm white | All night | `kit_lobby` |
| crown | Narrow band below the tower roof | Dim cool blue | All night | `kit_crown_band` |
| aviation | Tower plant and upper rim at about 61 m | Steady red | All night | `kit_aviation` and the shared aviation halos |

By day and in rain: The west silver folds catch the low sun. The tower's
blue-grey glazing reflects the sky. After dark the wet forecourt picks up
the lamps, rose letters and warm entrance glass.

## 8. Detail level and budget

L2, triangle budget 2900, fixed before modelling. The prebuild estimate is
2560 triangles including shell, roof details, cladding folds and lights.
One mesh shares the building material. Compare the first massing turntable
with the aerial references before applying the fronts. Review the final
close-ups by day, at dusk, at night and late at night.

```sh
python3 -I tools/facade_budget.py ribbon:28:9 curtain:2:86 curtain:2:20 shopfront:20 canopy:4 shop_band:9:6 --base=1130 --budget=2900
```

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| mall | Simplified mapped prism and white fascia | 96 × 172 m along its axes, 10.4 m high | Retail outline south of deck | Silver, charcoal and `M_STONE` | Long low mass and the curving white rim |
| roof | Bean-shaped hall, pitched block and grouped boxes | 2–3 m above the main roof | South centre and north third of mall | Mid-grey membrane, dark glass | Recognisable roof plan from above |
| parking | Stepped slabs, light rails, piers and two inclines | 86 × 48 m, deck at 7.6 m | North end | Pale concrete, asphalt and `M_LAMP` | Open car park and white rim |
| west | Folded triangles, `kit_rhythm`, `kit_shop_band`, `kit_shopfront`, `kit_canopy` | Two-storey front with three glazed groups | Okopowa car park | White and silver metal, charcoal frames, blue-grey glass | Diamond facade and lit entrances |
| returns | `kit_shop_band` and `kit_shopfront` | Selected bays below the white fascia | South and east | Cool grey and dark glass | Shop and service breaks on the curve |
| tower | Columns, `kit_lobby`, `kit_ribbon`, `kit_curtain`, `kit_crown_band` | 38 × 16 m, 61 m to plant | North-west attachment | Grey panels, silver and blue glass | Columned entrance and glazed office grid |
