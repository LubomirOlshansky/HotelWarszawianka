# Meridian (Wola)

Site key `meridian`, a whole-building model in `game/scripts/landmarks/wola.gd`.
The seven local obliques in `refs/meridian/3dtiles/` show the open court, the
balconies and the difference between the two roof levels.

## 1. Identity

Meridian wraps two pale wings around a court open to the southeast. The lower
western wing turns a chamfered corner on the street and has a gently curved
court side. A taller bar turns into the east wing with a broad blank wall at
its court-side tip. The glazing and balcony rhythm reflect the mapped
building's apartment use.

## 2. Massing

The named OSM ring (centrum building 7387) spans x −2691.2 to −2623.7 and z
−348.2 to −263.0. The origin is (−2657.45, −305.6), u runs along the north
bar (52, −30) normalized and v runs perpendicular south. The envelope is
about 70 m by 68 m in this frame. The western wing is ~20 m deep and the
eastern wing ~17–23 m deep. The court widens towards the open end, following
the mapped bow in the western wing.

GUGiK run 689 gives primary roof elevations y ≈37.4 and 43.4, or about 26.2
and 32.4 m above local grade. The map tag is 30.7 m. The higher volume
splits from the low roof on a diagonal from u −15.6, v −25.4 to u −16.4,
v −10.1, then along the north side of the court. The replacement zone
includes the LoD2 run centre in the air above the court opening.


3D check: refs/meridian/3dtiles/meridian_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Meridian 7387 | h 30.7 m (LoD2), 142 corners, 71 × 67 m, 2396 m² | Asymmetric U around a planted court, open to the southeast | match outline and court notch |
| West wing and chamfer | LoD2 27 m roof band, 1,048 m² | Low, curved-wing deck with seven residential rows above the base | match model deck at 26.2 m |
| North bar and east wing | LoD2 33 m roof band, 1,326 m² | Two extra levels, blank wall at the end and a diagonal break across the roof, p50 33.2 m | match body at 32.4 m |
| Upper service bank | Small roof features inside 7387 | Grouped service rooms and a pronounced higher bank, sampled max 36.3 m | fixed: widened the service room and added the lower adjoining bank |
| Southeast building at −2628, −281 | h 14.0 m (OSM tag only), 7 corners, 15 × 13 m, 139 m² | Low separate mass beyond the mouth of the court | not ours: the building southeast of the courtyard |

## 3. Facade, base to top

The 4 m ground floor has the front’s glazed bays, with the low chamfer’s
middle slot occupied by the door. The lower wings repeat the bay axes
across seven residential rows at about 3.17 m. Each bay wider than 3.8 m
contains a wide balcony door left of centre and a narrow pane on the right.
The offset pairs sit at −0.115 and +0.30 of the nominal bay width. A wider
window has a central mullion on the first five detailed street rows. The
two upper rows repeat the axes of the higher bar and its court returns.
The chamfer has a projecting balcony run at each level, and the court-facing
return uses flat panes behind pale horizontal balcony edges.

- **Lower ring, ground and seven residential rows**
  0 `[1]` · 1 `[1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1]` · 2 `[1, 1]` · 3 `[]` · 4 `[1, 1, 1, 1]` ·
  5 `[1]` · 6 `[1, 1]` · 7 `[]` · 8 `[1, 1, 1, 1, 1]` · 9 `[1, 1, 1, 1]` · 10 `[]` · 11 `[1, 1, 1]` ·
  12 `[1]` · 13 `[1]` · 14 `[1]` · 15 `[1, 1, 1, 1]` · 16 `[1, 1, 1, 1]` · 17 `[1, 1, 1, 1]` ·
  18 `[1, 1, 1]` · 19 `[1, 1, 1, 1, 1]`.
- **Higher ring, two residential rows**
  0 `[1, 1, 1, -0.6, 1, 1, 1, -0.6, 1, 1]` · 1 `[1, 1]` · 2 `[]` · 3 `[1, 1, 1, 1]` · 4 `[1]` ·
  5 `[1, 1]` · 6 `[]` · 7 `[1, 1, 1, 1, 1]` · 8 `[1, 1, 1, 1]` · 9 `[]` · 10 `[1, 1]` · 11 `[]`.

Warm wall `#c8beb0`, cream fascias `#e4ded1` and charcoal frames
`#353b40` sit above a taupe plinth `#71695d`. Shade under the exposed
balcony lips and cornices defines the wide bays. Apartment lighting
groups paired openings by approximately 6 m, with a lit chamfer door.

## 4. Roof

Warm-grey membrane with thin pale copings. Both levels carry small vent
clusters. A service room about 7 by 5 m and a lower adjoining bank sit inside
the northeast roof, among smaller plant. The court stays open from top to ground.

## 5. Colour and material

Warm ivory for main walls, pale cream slab edges, warm grey-beige roof and
dark grey-brown for the recesses. Walls and ledges use `M_STONE`, window
and storefront bays use `M_PANE`, and the lower balcony fronts have muted
brown-grey guards in `M_STONE`.

## 6. Ground and night

The mapped ring supplies street collision, including its court returns.
Use one terrain datum, bury the foot 0.7 m, and use the kit's pane lighting.
The roof grid follows the stepped wings.

## 7. Detail level and budget

L3, triangle budget 3500. Use grouped pane pairs, with frames on the key
street bays and real projection on the low street chamfer.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| mass | U-shaped body with an L-shaped upper step | about 70 x 68 m, roofs at 26.2 and 32.4 m | mapped outer ring and court returns | M_STONE | open court and two roof heights |
| glazing | kit casements, panes and balcony runs | 7 or 9 rows above the ground floor | street and court walls | M_STONE / M_PANE | varied bays, deep balconies and pale slabs |
| plant | parapets and boxes | equipment up to 3.1 m high | both roofs | M_STONE | pale roof rims and clustered vents |

## 9. Left out

Individual balcony contents, rail fixings, shop signage and rooftop vent
ductwork. Balcony and bay sizes are inferred from the visible facade rhythm.
