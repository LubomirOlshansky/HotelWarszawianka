# Cube House: spec

Site key `cube_house` in `game/scripts/landmarks.gd` (`_find_cube_house`, `_build_cube_house`).
Written 2026-11-02 in a cloud thread from the OpenStreetMap outline and height; no photo and no
LoD2 here. It replaces the plain block.
Rebuilt 2026-12-26 from Google's 3D view (eight sides and the top) and open street photos, all local refs only.

## 1. Identity

Cube House, a block of flats on Topiel by Leszczyńska in Powiśle. Card: "Cube House", PL "Biała
wieża przy Topieli. Kostka tylko z nazwy, za to z ceglaną koroną na dachu."

## 2. Massing

3D check: refs/pw_lipowa/3dtiles/pw_lipowa_top.png 2026-12-26 (and the eight side views)

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| tower | near square, 14 by 17.5 m, a shallow bay on one face, 27.4 m | the same | match |
| "cubes" on the faces | none | none, plain walls and one balcony stack | fixed: the 28 stepped bays of the first version are gone |
| roof enclosure | none | a brick-red T of service walls | fixed: built, 2.85 m high |

## 3. Facade, base to top

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| north-east | Lipowa's upper end | 135 | refs/cube_house/street/map_1346990125684937.jpg, refs/cube_house/street/map_517429812745576.jpg | yes | a pale tiled wall with a few small windows, balconies at the corner |
| south-east | the yard and Topiel | 45 | none (trees and parked vans, 3D view only) | no | three window columns, a dark balcony stack |
| north-west | the lower wing's yard | 225 | none (closed yard, 3D view only) | no | a dark wall with five window columns |

Pale plaster walls, a dark north-west wall, a dark balcony stack in the narrow south-east face, a grey parapet.

## 4. Roof

Flat and dark inside the grey parapet; the brick-red T of service walls under a pale cap, four small vents.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Walls | #e7e3dd | M_STONE |
| North-west wall, stack | #4a494c | M_STONE |
| Service walls | #8b5144 | M_STONE |
| Parapet, roof | #4e545a | M_STONE |

## 6. Ground

Car collision follows the mapped outline; the pavement and the garden come from the map.

## 7. Night and hours

Night check: no night photo (the open photos of 2020 and 2021 are by day), family default

Family: residential grid

Profile: flats_warm

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| none | lit windows and the ground floor's glass only | none | all night | none, the real house has no facade light |

By day and in rain: the pale gable is the brightest wall on the slope; the red roof walls catch the evening sun.

## 8. Detail level and budget

L2, 452 triangles, budget 550. Shots: from Leszczyńska (default yaw), day and night, both paths.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| tower | walls, panes | 27.4 m | mapped outline | M_STONE | 2 massing |
| parapet | walls | 0.64 m | mapped outline | M_STONE | 4 roof |
| stack | slabs and rails | 8 floors, 0.48 m deep | narrow south-east face | M_STONE | 3 facade |
| service walls | prism | 9.3 x 6.8 m, 2.85 m high | middle of the roof | M_STONE | brick-red T |
| vents | boxes | 0.6 m | roof | M_STONE | 4 roof |
