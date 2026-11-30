# City Gate (Wola)

Site key `city_gate`, a whole-building model in `game/scripts/landmarks/wola.gd`.
The six local obliques in `refs/city_gate/3dtiles/` show the curved north wall,
the folded south elevation and the round plant enclosure on the low east wing.

## 1. Identity

City Gate runs along Wolska just west of the roundabout. White floor bands
frame a wide, bowed dark curtain wall on the road side. On the south side the
glass reads turquoise, with a multi-faceted bay through the middle. The low east
wing ends in a round rooftop enclosure.

## 2. Massing

The named OSM ring (centrum building 7355) spans x −2896.5 to −2782.3 and z
−392.3 to −344.8. The local origin is (−2839.4, −368.55), with u east along
the main south wall, vector (114, −32) normalized, and v perpendicular south.
The plan is about 119 m long and 28 m deep in this frame. The upper body ends
at u ≈26 m and the low east wing continues to u ≈59 m. The central roofhouse
runs roughly u −39 to 8 m. The curve follows the mapped north edge. The
small south-facing folds retain the direction changes visible in the obliques.

The map tag is 47.2 m. GUGiK run 1015 puts the east wing roof at y ≈38,
the main roof at y ≈63.2 and the central roofhouse at y ≈67.7. With local
ground near y 11 the model uses +29.6, +52.2 and +56.7 m, respectively. The visible
wing storeys account for the higher east deck.
The buildings north and south of the east wing have separate map outlines.


3D check: refs/city_gate/3dtiles/city_gate_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| City Gate 7355 | h 47.2 m (LoD2), 61 corners, 119 × 28 m, 2265 m² | Bow, folded rear and stepped east wing on one joined footprint | match mapped footprint |
| Main bowed shaft | LoD2 main roof band 53 m | p50 53.2 m, with tall dark central curtain and banded ends | match model deck at 52.2 m |
| Roofhouse and plant | LoD2 upper band 58 m | Inset roofhouse and plant, sample p90 57.7 m and max 60.1 m | match model roofhouse at 56.7 m and plant at 59.0 m |
| East wing | LoD2 bands 32 and 35 m collectively cover the wing and drum | Seven banded office levels above street glass, with an open terrace below the drum | fixed: lifted the wing deck from 27.0 to 29.6 m and added its seventh office row |
| East drum | Within 7355, upper part of the 32–35 m LoD2 bands | Round open-topped screen over a lower glazed ring | match open drum, resized to retain the original roof envelope |
| North wedge and south buildings | Separate outlines outside 7355 | Roadside pale wedge and south street blocks crowd the gap around the east wing | not ours: the wedge and south blocks |

## 3. Facade, base to top

The base has a 4.6 m lobby followed by seven ribbon levels at about
3.57 m. Dress the lobby and the next three floors on the main bow, east
street wing and long south fronts. The last six office rows use continuous
shaft bands, with a taller pane in the uninterrupted bow and the south
fold. On the roofhouse use `[-2, 1, 1, 1, 1, -2]` for its one south-facing
row. Flat panes on the lower returns share the base rhythm.

- **Ground and lower levels in bow-to-south edge order**
  0 `[1, 1, 1]` · 1 `[1, 1, 1]` · 2 `[1, 1, 1]` · 3 `[1, 1, 1, 1]` · 4 `[1, 1, 1, 1]` ·
  5 `[1, 1, 1, 1]` · 6 `[1, 1, 1, 1]` · 7 `[1, 1, 1, 1]` · 8 `[1, 1, 1]` ·
  9 `[1, 1, 1, 1, 1, 1, 1, 1, 1, 1]` · 10 `[1, 1, 1]` · 11 `[1, 1]` · 12 `[1, 1]` · 13 `[1, 1, 1]` ·
  14 `[1, 1, 1, 1]` · 15 `[1, 1]` · 16 `[1, 1, 1, 1, 1, 1, 1]` · 17 `[1, 1, 1]` · 18 `[1, 1.45, 1]` ·
  19 `[1, 1, 1, 1, 1, 1]` · 20 `[1, 1, 1, 1, 1, 1, 1]` · 21 `[1, 1]`.
- **Upper division, with continuous ribbons between the detailed rows**
  0 `[1, 1, 1]` · 1 `[1, 1, 1]` · 2 `[1, 1, 1]` · 3 `[1, 1, 1, 1]` · 4 `[1, 1, 1, 1]` ·
  5 `[1, 1, 1, 1]` · 6 `[1, 1, 1, 1]` · 7 `[1, 1, 1, 1]` · 8 `[1, 1, 1]` · 9 `[1, 1, 1, 1, 1, 1]` ·
  10 `[1, 1, 1, 1, 1, 1, 1]` · 11 `[1, 1, 1]` · 12 `[1, 1.45, 1]` · 13 `[1, 1, 1, 1, 1, 1]` ·
  14 `[1, 1, 1, 1, 1, 1, 1]` · 15 `[1, 1]`.

Blue-grey wall `#475961`, pale slab fascia `#d8dedd` and dark aluminium
frame `#39474d` distinguish base, shaft and openings. The south glass
reads brighter teal `#6d9996`. The dark plinth and shade below the glass
lintel and roof edge continue along the street. Office strips light by
row on each face, and the south entrance has lit glass.

## 4. Roof

Dark flat decks with pale coping. The tallest roof carries clustered air
handlers and two short stacks. The east wing carries a roughly 12 m diameter
drum with a recessed dark centre and a low pale rim, reaching about 33.5 m.
Equipment sizes and positions are read approximately from the obliques.

## 5. Colour and material

Cool white slab edges, dark blue-grey backing and coal-grey roof use
`M_STONE`. Kit panes use `M_PANE` in blue-grey on the north, with teal and
a few greener strips on the south. The round enclosure has a dark glazed foot.

## 6. Ground and night

Use one terrain datum and sink the walls 0.7 m to cover the ground under
the footprint. Collide the mapped outline. The kit varies the lit panes at
night and the flat roof surfaces feed the roof grid.

## 7. Detail level and budget

L3, triangle budget 3500. Use curtain bands in the shaft, and frame glazing
at street level and at the crown.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| mass | two joined prisms | 119 m x 28 m, roofs at 29.6 and 52.2 m | mapped ring | M_STONE | bowed main block and low east wing |
| glazing | kit casements, curtain strips and doors | 4.6 m base, 13 upper rows | all outer faces | M_PANE / M_STONE | turquoise glass, white ribbons and dark central bow |
| crown | tier and slit | 47 m long and 4.5 m high | centre of the main deck | M_STONE / M_PANE | raised grey roofhouse |
| plant | boxes, stacks and a round rim | drum 12 m across, plant up to 59 m | on the three roof levels | M_STONE / M_PANE | mechanical equipment and recessed eastern rotor |

## 9. Left out

Tenant signs, individual roof grilles and the rotor's fine radial fins. Small
glazing folds, coping depth and plant layout are estimated from the obliques.
