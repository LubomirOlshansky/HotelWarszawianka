# Konwiktorska 7, Association of the Blind

## 1. Identity

The pale three-storey association building is distinguished by a steep red hip, cream quoin strips, pediment-like hoods on the first-floor windows and a small tiled entrance canopy. [Association access guide](https://pzn.org.pl/deklaracja-2026/)

## 2. Massing

3D check: refs/konwiktorska_frontage/3dtiles/konwiktorska_frontage_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1563,-2256,-1508,-2210 --heights`.
Retain the 62 m street wing and the daylight gap toward no. 9. The dated street capture shows a rusticated base and the recessed canopy at the approach.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 7, −1541, −2231 | Named 850 m² shell, 62 × 14 m, OSM 10.9 m, LoD2 14–16 m roof bands | Three tall rows above a visible stone foot. Long terracotta hip and pale walls | fixed: 11.5 m eave and 15.9 m ridge |
| Hip and chimney line | Included in the above roof bands | Broad red slopes, sunlit street side and dark court side, recurring light stacks | fixed: real long hip, seven pale stacks |
| Entrance roof | No separate mapped volume | Small matching pitched canopy facing Konwiktorska | fixed: short red hip above the glazed vestibule |
| Link at −1513, −2242 | 36 m², LoD2 about 5 m | Low small service element in the gap | not ours: its own shell |
| Rear piece at −1526, −2215 | 98 m², OSM 4.3 m | Low independent courtyard element | not ours: separate yard structure |

## 3. Facade

Konwiktorska has 19 principal axes. From the west use `[0.9, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1.1, 1, 1, 1, 1, 1, 1, 1, 0.9]`; the west end has `[1, 1.15, 1]` and the east end `[1, 1, 1]`. Use a pale paired sash and box hoods on the middle row where the stone projects. The ground render carries fine courses and a dark foot. Put the shallow tiled canopy and reception at the eleventh axis. Rear windows are plain and regular.

## 4. Roof

Red-brown tiled hips meet a long ridge with low light-coloured masonry stacks. There is a small red entry hip below the main cornice.

## 5. Colour and material

Wall `#e3ded3`, stone base accent `#8c8a84`, milky frame `#fffaf0`, subdued glass in M_PANE. M_STONE roof `#a35b4a`; the hoods use pale stone.

## 6. Ground

Put the accessible entrance under the small roof, with the pavement edge clear. Keep the adjoining building separate. Shop lettering is absent in the observed front.

## 7. Night and hours

Night check: no night photo (address searches showed daylight or promotional renderings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | glazing at the covered street entry | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun warms the cream stone and the red slopes. The low vestibule glow shows in the damp entrance pavement.

## 8. Detail level and budget

L2 triangle budget 2360. Use the lean parts below. Review the
north-up and orbit views, then the day, dusk, night and late-night rows.

```sh
python3 -I tools/facade_budget.py casement_dressed:76 tenement_window:19 panes:63 shade:10 chimney:7 --base=624 --budget=2360
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | long prism | 62 × 14 m, 11.5 m eaves | Konwiktorska south side | M_STONE | three levels under the hip |
| roof | hip and stacks | 15.9 m ridge | whole range | M_STONE | terracotta silhouette |
| street | sashes and hoods | 19 axes | north and end faces | M_PANE and M_STONE | central reception and window stonework |
| entry | hip and lobby | one covered axis | Konwiktorska edge | M_PAVILION and M_STONE | warm entrance |
