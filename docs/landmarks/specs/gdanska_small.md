# Small houses by Dworzec Gdański

## 1. Identity

Low houses between Arkadka and the station, one script and four sites: `carwash_slominskiego`,
`gdanska_huts`, `gdanska_sheds` and `inflancka_small`.

1. A bright green car wash with yellow letters, three pale glass vaults and a round office behind.
   MOKRA FURA is an invented name.
2. Twin service huts by the viaduct: buff walls, dark red roof edge, a sprayed wall and coloured bins.
3. A long white shed under a crimson gable, not on the map, and a grey hut by the station's car park.
4. One-storey pavilions round the Inflancka pools. The map tags them 14 m, and the game drew them
   four storeys high.

## 2. Massing

3D check: refs/carwash/3dtiles/carwash_top.png 2026-12-26, with refs/dworzec_gdanski/3dtiles/dworzec_gdanski_top.png and refs/inflancka_pools/3dtiles/inflancka_pools_top.png

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Car wash, street bar | south part of the 569 m² outline | 6 m deep, about 5.4 m high, a seam on the roof | match, seam kept |
| Car wash, two halls | rest of the outline | the west hall stands forward | match, follows the mapped steps |
| Car wash, office | 24 map points on the north | half drum, same height | match, drawn with eight sides |
| Two huts | 66 and 67 m², 4.3 m tag | one storey, flat, dark roof | match, 3.85 m |
| Red-roofed shed | not mapped | 15.4 x 5.7 m, low gable | fixed: added from the view from above |
| Grey hut | 71 m², 4.3 m tag | one storey, flat | match, 3.4 m |
| Pools, north pavilion | 331 m², 14 m tag | one storey, grey deck | fixed: 3.9 m instead of the tag |
| Pools, stand | 202 m², 14 m tag | white roof slab on beams | fixed: 3.8 m and open to the pool |
| Pools, changing rooms | 148 m², 14 m tag | one storey beside the pool | fixed: 3.3 m instead of the tag |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| East hut, east | the viaduct | 270 | refs/gdanska_huts/street/map_1893346684949743.jpg | yes | November 2025, from the footway above: buff wall, wide dark flat roof with a dark red edge, one dark window, blue and white spray paint, a yellow, a blue and a green bin. The 3D view is older and shows red walls |
| Huts, other sides | the station yard | 0 | none (the station and the viaduct hide them) | no | guess: a steel door between two barred windows |
| Car wash, street front | Słomińskiego | 0 | none (trees and a hedge hide it from the open street photos) | no | 3D view: green wall, yellow letters, dark narrow slots in pairs |
| Car wash, west end | the drive-through | 90 | none (trees hide it) | no | 3D view: the wash mouth at the street corner; the brushes are a guess |
| Car wash, yard | the service loop | 180 | none (a closed yard) | no | guess: three glazed hall doors west of the office |
| Shed, south | the car park | 0 | none (no street photo reaches the grass by the tracks) | no | 3D view: white wall under the crimson pitch; door and windows are a guess |
| Grey hut, east | the car park | 270 | none (trees and parked vans hide it) | no | 3D view: pale wall; the door is a guess |
| Pavilions, pool side | the big pool | 0 | none (press photos show the children's pool only) | no | 3D view: white roof and beams, pale walls; doors, windows and the blue band are a guess |
| Pavilions, back | the thicket | 180 | none (trees and the fence hide it) | no | guess: the same rhythm continued |

## 4. Roof

- Car wash: dark felt 0.3 m below the green coping, three white-ribbed vaults over the bar, eight small roof lights on the halls.
- Huts: dark felt, the edge 0.35 m out; one flue and one metal box on each are a guess.
- Shed: a 1.5 m gable with an overhang. Grey hut: a deck 0.3 m below its coping.
- Pavilions: grey decks below a white coping; the stand has a white slab with seven beams.

## 5. Colour and material

Car wash #2fa37c, coping #22c08c, letters #e9c33a, felt #5f666b. Huts #a8907a, edge #6d3a33.
Shed and hut walls #cdc9bd, shed roof #97323f. Pavilions #dcd8cc, band #3f86a8, decks #8d908d.
The shared building material only.

## 6. Ground

The car wash has a pale foot and a clipped hedge in three runs. The huts stand on a granite foot. The
shed and the grey hut stand on grass. Three concrete steps lie under the stand's roof. Cars collide
with every outline.

## 7. Night and hours

Night check: no night photo (every open photo that shows one of them is a daylight one), family default

Family: screens and shop glass, residential grid

Profile: retail_podium (car wash), service (huts and sheds), public_dark (pools)

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| screen | car wash slots, mouths and hall doors | shop white and amber | retail hours | `kit_display_window` and `kit_window` under `retail_podium` |

By day and in rain: the green coping and the crimson shed roof catch the low sun first. On a wet evening
the car wash's lit mouths leave small warm patches on its yard.

## 8. Detail level and budget

L2, triangle budget 3000 for the four sites together; each site's own limit is in
`game/tools/check_mesh_quality.gd`.

## 9. Parts

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| wash | prism with coping | 569 m², 5.4 m | map outline | green render | 1 |
| vaults | `kit_glazed_barrel` | 5 x 2 m | three across the bar | pale glass | 1 |
| letters | `kit_letters` | 1.55 m high | street front | yellow | 1 |
| huts | prism, overhanging slab | 6.5 x 10 x 3.85 m | map outlines | buff render, felt | 2 |
| shed | prism and gable | 15.4 x 5.7 m | (-2112, -2723) | render, sheet roof | 3 |
| pavilions | prisms with coping | 36 x 7 and 41 x 4 m | map outlines | render | 4 |
| stand | slab on posts, steps | 29 x 7 m | map outline | white steel, concrete | 4 |
