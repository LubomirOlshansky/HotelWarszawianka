# Konwiktorska 9, Association of the Blind

## 1. Identity

A three-level modernist association building in pale grey concrete with thin piers and white repetitive window frames. The recessed street door and shallow grey roof with a raised east box are the main breaks. [Association entrances](https://pzn.org.pl/znaczniki-elektroniczne-systemu-totupoint-na-konwiktorskiej/)

## 2. Massing

3D check: refs/konwiktorska_frontage/3dtiles/konwiktorska_frontage_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1510,-2274,-1444,-2224 --heights`.
Keep the long rectangle and its small west notch. The older ground survey yields a near-zero relative number because the lowest sampled vertex is on the roof. The orbit and street view give three visible levels.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 9 at −1479, −2248 | 984 m², 54 × 18 m, OSM 10.9 m, LoD2 roof y about 13 m datum | Three rows across a rectangular slab, shielded partly by hedges, grey roof | fixed: 11.7 m eaves, very shallow centre valley |
| Raised east roof box | Within the same outline | One near-square pale roof plant box and a few low vents | fixed: single inset 2.4 m rise and small grey vents |

## 3. Facade

The north face has ribbons of narrow square openings in four groups of `[8, 7, 8, 7]`, split by thin piers. The end faces use `[1, 1, 1, 1]` on the east and `[1, 1, 1, 1]` on the west where seen. Preserve the darker vestibule and low shelter at the eastern half of the front. The yard-facing ribbon is simpler and carries the same white frames.

## 4. Roof

Two very shallow grey planes drain down to a longitudinal valley behind the pale edge. An east plant box breaks the top line. Place only the larger vent groups.

## 5. Colour and material

Wall `#b8b5a9` in M_STONE, charcoal base `#686b66`, frame `#e4e2d7` in M_STONE and glazing `#535a5c` in M_PANE. Roof grey `#656b73`.

## 6. Ground

The main entrance is off Konwiktorska by a low dark canopy. Keep the parking and sidewalk outside the footprint. No confirmed shopfront belongs to this building.

## 7. Night and hours

Night check: no night photo (address searches showed daylight or promotional renderings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Konwiktorska entrance beneath canopy | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low light catches the upper ribbon and the dark door. The small warm reception reflection stays below the window brightness.

## 8. Detail level and budget

L2 triangle budget 1760. Use the lean parts below. Review the
north-up and orbit views, then the day, dusk, night and late-night rows.

```sh
python3 -I tools/facade_budget.py ribbon:12:8 casement:24 panes:54 canopy:1 lesenes:4:28 chimney:5 --base=590 --budget=1760
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | notched prism | 54 × 18 m and three levels | Konwiktorska east of no. 7 | M_STONE | low long slab |
| roof | shallow valley planes and box | 11.7 m edge, box to 14 m | east end and deck | M_STONE | fine grey planes |
| front | ribbon groups and piers | 30 modules across | Konwiktorska | M_PANE and M_STONE | tight vertical rhythm |
| entry | door and canopy | one recessed axis | street foot | M_PAVILION | warm reception |
