# Atrium 2

## Identity

Pereca 1, PRC Architekci for Skanska, completed in 2016. A white rectangular
office slab with a fine grid, broad dark loggia stacks, black recessed glazing
at pavement level, and a silver screen around a crowded flat roof.

## Massing

3D check: refs/atrium2/3dtiles/atrium2_top.png 2026-11-29

Map window from `tools/massing_parts.py -1938,-19,-1840,66 --heights`.
The game bounds measure 63 × 47 m. Along the building axes the six-point outline
is approximately 56 × 34 m. The crown is a service screen within the slab, and
the plaza on the south side is open to the sky.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Atrium 2 at -1902, 28 | h 57 m OSM, 6 corners, 56 × 34 m, 1789 m² | Fifteen levels including the dark base, high white rectangle with shallow plan taper | match: shaft follows outline, office facade to 52 m |
| Ground floor | Included in the outline | Recessed black glass under projecting white storeys, with dark columns | fixed: inset the lobby and leave the overhang open |
| Roof enclosure | Included in the 57 m tag | One silver louvred screen above the white rim around a single roof, plant visible from overhead | fixed: open-topped set-back screen at 56.5 m with equipment behind |
| Part at -1849, 4 | h 20.8 m OSM, 6 corners, 17 × 16 m, 246 m² | Lower portion of the separate office block across Ciepła | not ours: eastern office neighbour |
| Part at -1844, 45 | h 14.2 m LoD2, 5 corners, 41 × 29 m, 1174 m², roof bands 17–22 m | Historic masonry on the avenue side of the block | not ours: southeast neighbour |
| Part at -1912, -15 | h 2.6 m OSM, 4 corners, 5 × 3 m, 13 m² | Low street object across the parking lane | not ours: north-side street element |
| Part at -1902, -17 | h 2.5 m OSM, 4 corners, 2 × 2 m, 5 m² | Small object beside the north-side curb | not ours: north-side street element |
| Part at -1917, 55 | h 2.5 m OSM, 4 corners, 2 × 2 m, 3 m² | Small object off the south edge near the plaza | not ours: detached street element |

## Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north | ul. Pereca | 180 | refs/atrium2_all/street/map_362064388672248.jpg | yes | white bands and close white piers with dark glass between them, over a double-height black base set back under them |
| west | ul. Pereca from the west | 270 | refs/atrium2_all/street/map_310723320493251.jpg | yes | the white grid above the low houses |
| south | the plaza | 0 | none (no street photo reaches the plaza; 3D view f_onz_nw read) | no | the same long face |
| east | ul. Ciepła | 90 | none (no street photo taken towards it; 3D view f_onz_nw read) | no | loggia stacks between white panels |

Since 2026-12-24 the long faces carry 27 white piers over the ribbons: from above the block reads white,
not grey-blue.

Pereca and plaza elevations show thirteen clearly visible white office stripes
above the recessed base and a shallow service transition under the roof. Each
long face uses a ribbon of about 27 close vertical divisions plus the west stack, which reads as two broad
pairs of recessed glass. The side faces read `[-1.8, 1, -0.65, 1, -0.65, 1,
-1.8]` in groups, with three dark loggia stacks split by broad white panels.
Use slim white horizontal bands and dark inner mullions. Keep the south and
north west-end stack aligned at the same corner.

## Roof

`refs/atrium2/3dtiles/atrium2_top.png` shows a light grey membrane, a white shelf
about 2 m deep around the aluminium screen, two long banks of equipment toward
the south, and mixed lift and HVAC groups north and centre. Model the major banks
and roughly a dozen visible raised groups as simple prisms.

## Colour and material

Off-white cladding `#e4e7e7`, silver-grey screen accent `#a6afb7`, and deep
charcoal frames `#343e49`. Dark grey curtain glass `#414a52`, sandy roof
`#b3b1a9`, and dark charcoal at the double-height glass base.

## Ground

Recess the base about 1.2 m. Dark piers support the overhang along Pereca and
the south plaza. Glaze both approaches and mark the Pereca and plaza doors
with short dark canopy blades.

## Night and hours

Night check: no night photo (photographer gallery blocked and search yielded no verified exterior), family default
Family: office tower
Profile: office_rows

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | Pereca and plaza approaches | warm white | all night | M_PAVILION |
| aviation | two diagonally opposed roof screen corners | steady red | all night | M_LAMP |

By day and in rain: low western sun warms the pale short end and rows of
mullions. Wet paving below the overhangs picks up pools of warm lobby light.

## Detail level and budget

L2. **3000 triangles** (2904 measured with the piers). Before building, `facade_budget.py ribbon:26:28 panes:130
casement_dressed:18 shopfront:4 canopy:2 shade:12 --base=380 --budget=2800`
estimated 2508 triangles. Shape turntable first, then day, dusk, night and late
closeups and the night orbit. One shared-material mesh.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| shaft | outline prism | 56 × 34 × 52 m overall | six-point plan | M_STONE | white slab |
| screen | parapet and equipment prisms | about 51 × 28 × 4.5 m | inset roof | M_STONE | silver crown |
| rows | kit_ribbon, kit_rhythm | 13 rows | both long elevations | M_PANE, M_STONE | fine white grid |
| loggias | kit_rhythm, kit_panes | 3 stacks per end | short faces and west corners | M_PANE | dark recesses |
| entrance | kit_ribbon, kit_canopy | 4 m glazing | inset at the pavement | M_PANE, M_PAVILION | dark glazed lobby |
| beacons | lamp boxes | 0.4 m | screen corners | M_LAMP | aviation |
