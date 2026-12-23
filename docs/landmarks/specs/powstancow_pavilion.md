# Car park pavilion, Plac Powstańców Warszawy (south)

Site key `powstancow_pavilion` (`_build_powstancow_pavilion` in `game/scripts/landmarks/powstancow.gd`),
2026-12-23. The glass stairs and lift of the underground car park, by the street at the square's south end.

## 1. Identity

1. A **clear glass box** between slim black posts, with grey concrete stairs standing inside.
2. A **thin pale roof slab** that sticks out over the glass.
3. A **frosted green glass box** on top of the slab.

## 2. Massing

3D check: refs/powstancow_pavilion/3dtiles/powstancow_pavilion_top.png 2026-12-23. The 3D view is older than the
car park: a monument and hedges stand where the pavilion is. The shape is from Street View of May 2026, the outline from OpenStreetMap.

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| Glass box, 8.5 x 6.6 m | a closed box, 4.3 m | nothing yet; Street View: glass between black posts, about 3.7 m | fixed: replaces the box |
| Box on the roof | none | nothing yet; Street View: frosted glass, about 1.1 m, set back | fixed: new |

## 3. Facade

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| South | the lawn | 0 | refs/powstancow_pavilion/pav2.jpg | yes | eight glass panes, concrete behind, bikes and scooters by low black posts |
| East | the street | 270 | refs/powstancow_pavilion/pav.jpg | yes | the glass doors under a black transom, a lamp post at the corner |
| North | the garden | 180 | refs/powstancow_pavilion/pav_n.jpg | no | the same glass, a striped panel |
| West | the square | 90 | refs/powstancow_pavilion/pav2.jpg | no | the same glass, seen at an angle |

## 4. Roof

A flat pale slab 0.3 m thick, 0.28 m out over the glass, the frosted box set back 0.75 m on it.

## 5. Colour and material

Posts #25282b, concrete #8fa39d with joints #6d7370, slab #c3c4c2, frosted box #7f9b96. M_STONE, M_STONE_LIT.
Clear glass is drawn as what stands behind it, so no see-through material is added.

## 6. Ground

A 0.3 m granite plinth. Low black posts, two bikes and two scooters along the south side; nine twin-head street
lamps along both kerbs up to the hotel (Street View, May 2026; the map had two for the square) come from the map
(`point_fixes.powstancow_lamps` in `game/data/road_objects.json`).

## Night and hours

Night check: no night photo (Street View is by day), family default
Family: screens and shop glass
Profile: glass_lantern

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| lobby | the stairs behind all four glass sides | warm white | all night | M_STONE_LIT core, M_LAMP ceiling line |

By day and in rain: the low sun draws the posts' shadows on the concrete; the wet paving mirrors the lit glass.

## 7. Detail level and budget

L1, budget 1500 triangles.

## 8. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| core | prism | outline less 1 m, 3.4 m | inside the glass | M_STONE_LIT #8fa39d | 1 concrete behind glass |
| posts | boxes | 0.09 m, 3.4 m tall, every 1.15 m | the four walls | M_STONE #25282b | 1 black posts |
| slab | prism | outline plus 0.28 m, 0.3 m | 3.7 m | M_STONE_LIT #c3c4c2 | 2 thin slab |
| roof_box | prism | outline less 0.75 m, 1.05 m | on the slab | M_STONE_LIT #7f9b96 | 3 frosted box |
| racks | posts, beams, discs | eight posts, two bikes, two scooters | 1.5 m south of the glass | M_STONE | ground |
