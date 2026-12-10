# Apartments at Konwiktorska 4

## 1. Identity

Light stone apartments completed in 2026, with two standing ends bracketing the recessed courtyard face, dark rails, stepped rear terraces and five service units. [Developer completion and construction photographs](https://konwiktorska.pl/dziennik-budowy/)

## 2. Massing

3D check: refs/konwiktorska_frontage/3dtiles/konwiktorska_frontage_top.png 2026-12-04

Map survey `python3 -I tools/massing_parts.py -1459,-2401,-1370,-2318 --heights`.
The 3D Tiles still show the low predevelopment building in this parcel. The July 2026 Street View shows the current frontage; use the mapped U and that photo for the built form. The upper terraces on the rear range come from visible setbacks, the map height and the completed development descriptions.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| No. 4 base and street wings, −1403, −2363 | 1,176 m² U, 59 × 29 m, OSM 24.1 m, no LoD2 on current outline | 3D shows the former low blue-and-white rectangular structure. July 2026 street photos show a glazed foot, four tall rows on pale flanks, and the open recess | differs: current building replaces the former structure on its parcel, five street levels to 16.3 m |
| Recessed court / rear body | Back of the same U | 2026 photos show inner balconies stepped behind the two street shoulders | fixed: open street notch, tiered rear block rising to 24.1 m |
| Upper end terraces | Within the outline, no separate parts | 2026 project evidence shows terraces and setbacks under a flat crown | fixed: grey flat roofs stepping from 16.3 to 20.6 and 24.1 m |
| South fixture, −1445, −2324 | 91 m², LoD2 about 5 m | Low independent building by the sports approach | not ours: sports ground element |

## 3. Facade

Street flanks use `[1.15, 0.8, 1, 1.15, 0.8]` and `[0.8, 1.2, 0.85, 1.15, 0.8]`. The recessed centre uses `[1.3, 1, -0.55, 1.08, 1.25, 1, 1.25]`. The east return uses `[1.1, 1, 0.95, 1.2, 1, 1]`, and the west `[1, 1, 1, 0.9, 1]`. Use tall dark frames, narrow stone panels and four floor-edge shade stripes on the street. Dark metal guardrails trim the tall French windows and the projecting balconies on the returns and two axes in the recess. The five ground service fronts have wide neutral glazing under a pale shoulder. The glazed lobby sits in the recessed middle.

## 4. Roof

Flat decks with pale edges at three levels. Preserve the clear open recess and mark the taller terraces with narrow rail lines.

## 5. Colour and material

Pale limestone wall `#e6e3d9`, charcoal base and rail accent `#585650`, dark grey-brown window frames `#35383a` with blue-grey M_PANE glazing. Flat deck in M_STONE `#777a79`.

## 6. Ground

Keep the open planted patio and separate ground doors. The service bays follow the two street shoulders under a continuous pale head, and the lobby faces the inward recess.

## 7. Night and hours

Night check: no night photo (address searches showed daylight or promotional renderings), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| stairwells | narrow inner landing at the courtyard | warm white | dusk to dawn | kit_stair_strip |
| lobby | recessed glazed entrance | warm cream | dusk to dawn | kit_lobby |

By day and in rain: Low sun catches the white end wings and the dark frames reflect the sky. Wet stone below the terrace recess picks up the warm lobby.

## 8. Detail level and budget

L2 triangle budget 2980. Use the lean parts below. Review the
north-up and orbit views, then the day, dusk, night and late-night rows.

```sh
python3 -I tools/facade_budget.py casement:115 loggia:42 balcony_run:24 shopfront:5 panes:95 shade:24 stair_strip:1:5 --base=610 --budget=2980
```

## 9. Parts table

| ID | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| body | notched U prism | 59 × 29 m, 16.3 m street eaves | Konwiktorska north side | M_STONE | light flanks and open throat |
| tiers | recessed flat roof prisms | 20.6 and 24.1 m tops | behind street shoulders | M_STONE | stepped terraces |
| facades | tall casements, loggias, rail strips | four street floors | street flanks and court | M_PANE and M_STONE | dark rail and tall French windows |
| base | service fronts and lobby | five shops and one entrance | street and recess | M_PANE and M_PAVILION | dark glazed foot |
