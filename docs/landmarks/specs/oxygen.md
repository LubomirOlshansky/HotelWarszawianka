# Oxygen (Wola)

Site key `oxygen`, a whole-building model in `game/scripts/landmarks/wola.gd`.
The seven local obliques in `refs/oxygen/3dtiles/` show the nearly square
courtyard, curved street walls and open roof terraces.

## 1. Identity

Oxygen is a courtyard block with round corners and deep, pale horizontal
bands on the street. The inner elevations have a warmer colour and more
vertical balcony stacks. The map tags it as apartments, matching the court
balconies and repeated terraces visible in the references.

## 2. Massing

The named OSM outer ring (centrum building 12682) spans x −2731.5 to
−2652.0 and z −128.5 to −45.6. The local origin is (−2691.75, −87.05)
and u runs east along vector (60, −17) normalized. Axis v points south
perpendicular to u. The mapped sides bow gently, with tighter curves at
all four corners. The estimated court spans about 44 by 42 m at u −21 to
23 and v −21 to 21. The lower terrace deck reaches 27.5 m, while the
main roof and recessed top-floor volumes reach about 30.7 m, the OSM
height tag. Oxygen is in `keep_osm`, so its generic mass comes from
the OSM outline in the supplied bake.


3D check: refs/oxygen/3dtiles/oxygen_top.png 2026-11-28

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Oxygen 12682 | h 30.7 m (OSM tag only), 60 corners, 84 × 72 m, 5340 m² | One rounded square loop with an open landscaped court | match outer shape |
| Courtyard | No hole in the mapped outer ring | Broad square court below a continuous upper rim | match the model keeps a real roof opening and court walls |
| South and west top tier | Same outer map tag, 30.7 m | Full-depth L-shaped upper roof with small vent groups, sampled p90 31.4 m | match 30.7 m roof |
| North and east terraces | Same outer map tag, 30.7 m | Stepped-back rooms and smaller projecting terrace volumes above the 28 m band | match 27.5 m deck and setback volumes |
| Roof plant | Small features inside 12682, no separate map tags | Sparse vents on the broad strips and larger equipment on the inset roof, sampled max 33.1 m | match model max 31.9 m within one storey |
| Southeast part at −2653, −48 | h 14.2 m (LoD2), 8 corners, 12 × 11 m, 127 m² | Small adjacent older building near the rounded corner | not ours: separate southeast building |

## 3. Facade, base to top

The 3.55 m base has a glazed door on edge 4. The seven upper ribbon
rows repeat the exterior lists at roughly 3.42 m pitch. The Wronia and
Grzybowska street base uses central mullions, and the detailed panes over
it have dark frames. Back bands are flat panes at the same axes. The four
court fronts use `[2, 1, -0.4, 2, 1, -0.4, 2, 1, -0.4, 2, 1, -0.4, 2, 1]`
on their seven rows, with the wide bay’s lower sill carrying a paired
balcony door and a higher sill for the narrow window. The north and
east projecting rooms each use one framed bay `[1]`, with five rooms
on the north deck and four on the east.

- **Exterior in outline order, base and seven ribbon rows**
  0 `[1]` · 1 `[1, 1]` · 2 `[1, 1]` · 3 `[1, 1, 1, 1]` · 4 `[1, 1, 1.2, 1, 1, 1]` · 5 `[1, 1, 1]` ·
  6 `[1, 1]` · 7 `[1, 1]` · 8 `[1, 1, 1, 1, 1]` · 9 `[1, 1, 1, 1, 1]` · 10 `[1, 1]` · 11 `[1, 1]` ·
  12 `[1, 1, 1]` · 13 `[1, 1, 1, 1, 1]` · 14 `[1, 1, 1, 1]` · 15 `[1, 1]` · 16 `[1, 1]` ·
  17 `[1, 1, 1]` · 18 `[1, 1, 1, 1]` · 19 `[1, 1, 1]`.
- **Upper tier**. The full-depth roof strip follows the outer and courtyard
  rhythms. The main north setback uses `[1, 1, -0.5, 1, 1, -0.5, 1, 1, 1]`
  and the east setback `[1, 1, 1, -0.5, 1, 1, -0.5, 1, 1]`.

Use grey-beige wall `#a8a6a2`, pale concrete bands `#d1cbc0` and
charcoal-blue frames `#414d56`, with warm court walls and a grey
`#65635f` plinth. The ribbons have shallow shadows instead of deep
projecting trim. Court balcony rails remain on the two detailed sides.
Apartment lighting groups about 6 m of glazing, and the lobby door glows.

## 4. Roof

Pale gravel on the broad south and west roof strips. Darker terrace paving
on the north and east, with pale coping and short walks between the rooms.
The vents are grouped above the long roof strips and the recessed top floor.
The roof wraps the court without bridging it.

## 5. Colour and material

Grey-beige stone on the street, warmer cream within the court, pale concrete
on the rims and pale warm-grey gravel on the roof. Stone and concrete use
`M_STONE`; blue-grey street ribbons and slightly warmer inner openings
use the kit's `M_PANE`.

## 6. Ground and night

Set a common ground datum from the mapped outline. Sink the facade feet
0.7 m and give the outer outline and the court walls collision.
Keep the court floor open to the terrain. The shared kit lights panes
in approximate apartment groups at night.

## 7. Detail level and budget

L3, triangle budget 3500. Use lean frames at the street base, flat ribbon
panes higher up, and spend geometry on the court and upper terraces.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| mass | rounded ring around a rectangular opening | about 84 x 72 m, deck at 27.5 m | mapped outline | M_STONE | rounded street frontage and open court |
| glazing | kit casements, ribbon panes and doors | seven main rows and partial crown rows | street facades and court walls | M_PANE / M_STONE | narrow street ribbons and tall inner balcony openings |
| terraces | high roof strips, recessed tier and glazed rooms | about 3.2 m above the deck | north and east terraces, south and west roof | M_STONE / M_PANE | stepped top floor |
| plant | coping and grouped boxes | vents up to 1.2 m | long roof strips and top floor | M_STONE | pale rims and scattered vents |

## 9. Left out

Subdivision of every terrace, roof vents too small to read in the obliques,
and interior rail details. The courtyard dimensions and terrace partitions
are estimated from the rooftop views.
