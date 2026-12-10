# Most Poniatowskiego's gate over Kruczkowskiego (site `kruczk_towers`)

Written 2026-12-10 for F's Powiśle reel (and build-20 map row M3: "the viaduct's stone towers are
plain beige houses"). Built in `landmarks/river.gd` (`_build_kruczk_towers`), reusing the Powiśle
gate towers' parts (`_pwt_tower`, `_pwt_arcade`) and adding the stone piers under the deck
(`_krt_pier`). The concrete arch over the street is map_builder's viaduct arcade (`_build_powisle`).

## 1. Identity

The third gate of the Poniatowski viaduct (1904-1914, Stefan Szyller's neo-Renaissance hand, the
same family as the river towers and the pair over the cross-city line by Warszawa Powiśle), where
the deck crosses Leona Kruczkowskiego / Al. 3 Maja on its big concrete arch, 60 m east of the
Klubokawiarnia's saucer. Two tall crenellated stone towers on the south edge, one either side of
the arch, each with an arcaded wing along the deck; two crenellated arcade pavilions on the north
edge. Under the deck each stands on a stone pier with round-arched portals.

## 2. Massing

3D check: refs/poniatowski_kruczk/3dtiles/poniatowski_kruczk_top.png 2026-12-10 (and its 8
orbits at pitch -35; Cesium ion, Google Photorealistic 3D Tiles, reference only).

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| part at 453, 8 (north-west) | h 10.9 m (OSM tag only), 14 x 3 m | a crenellated arcade pavilion on the deck, ~14 x 4 m, its crest ~6.5 m over the walk | fixed: arcade pavilion on a stone pier, 1.3 m wider outwards |
| part at 462, 34 (south-west) | h 10.9 m (LoD2), 14 x 3 m | a tall tower at the arch's end (~6 x 6 m, crown ~17 m over the walk) with a lower arcaded wing to the west | fixed: tower 6.2 m square at the east end, wing 7.5 m, both from the street |
| part at 489, -4 (north-east) | h 10.9 m (OSM tag only), 13 x 3 m | a crenellated arcade pavilion on the deck | fixed: as the north-west one |
| part at 498, 22 (south-east) | h 10.9 m (LoD2), 13 x 3 m | a tall tower at the arch's end with its wing to the east | fixed: tower at the west end, wing to the east |

## 3. Facade, base to top

- Piers under the deck (street to walk, ~9-10 m): render in large blocks, two rusticated bands,
  a round-arched portal in the middle of each outer face and end, small arched windows either side
  on the long faces, a row of small arched windows high up (photos 17, 19).
- Towers over the deck: the Powiśle gate tower's recipe (`_pwt_tower`): corner piers, two string
  courses, an arched lattice portal on the walk, a small window, a corbelled cornice, the belfry
  with three slit arches a face, the merlon crown and four corner pinnacles; two iron lanterns.
- Pavilions and wings: five (pavilion) or three (wing) round arches with dark lattice on the walk
  side, glazed blind arches outside, an impost band, the scrolled merlon parapet.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| street (under the arch) | the piers' ends | 90 | refs/poniatowski_kruczk/street/map_304134971209438.jpg | yes | the concrete arch between the two piers, each pier's end with round-arched windows, a plaque, a portal |
| south (Al. 3 Maja) | the towers' and wings' outer faces | 180 | refs/poniatowski/19.jpg | yes | tall stone shaft rising from the street past the deck, arched windows in rows, crenellated crown, big arched portal at the foot |
| north (the club's side) | the pavilions' outer faces and piers | 0 | refs/powisle_club/street/map_1623525347842490.jpg | yes | the tower at the arch's end, plain stone pier, the arches running on to the west |
| deck walk | the towers' and pavilions' deck faces | 315 | refs/poniatowski_kruczk/street/map_1489651086010589.jpg, refs/poniatowski_kruczk/street/map_1253832810025125.jpg | no | tall round-arched windows, an ornate cornice, the pavilions' arched openings under a parapet with balls |

Known difference (first pass, 2026-12-10): the street photos give the north pavilions a scrolled
parapet with balls over large arched openings; the build uses the Powiśle arcade's merlons. To
refine once F has picked the reel's view (it shows only if the view comes close).

## 4. Roof

Flat roofs hidden behind the merlon parapets (`_attic`), roof colour #8f8a80; the towers' belfry
stage set in under the crown, pinnacles at the corners.

## 5. Colour and material

Shafts and pavilions cream #e8dfc8 (shade #cfc4a8), the piers a shade cooler #e3dccb (the 2020s
renovation, photo 19 and Mapillary 2025), openings #3a3640, glazed arches #4a5560 (M_PAVILION).
All M_STONE / M_PAVILION / M_LAMP in the one building surface: no new draw call.

## 6. Ground

The street under the arch and Al. 3 Maja's kerbs are the map's. Car collision round every pier
from the street to the walk (`_collide_span`), and round the arcades and towers on the walk.

## 7. Night and hours

Night check: refs/powisle_club/f_photos/night_aerial.png 2026-12-10 (F's night photo: the gate
stands dark behind the trees, its lanterns lit)
Family: floodlit stone
Profile: public_dark

| element | where | colour | hours | kit |
| --- | --- | --- | --- | --- |
| lobby | the iron lanterns either side of each tower's walk portal | warm #ffd27a | dusk to dawn | `_pwt_tower` lantern prisms (M_LAMP) |

By day and in rain: the low south-west sun lights the south towers' cream faces and leaves the
north pavilions' street faces in shade; the wet street under the arch mirrors the portals.

## 8. Detail level and budget

L2, budget 2400 triangles (`check_mesh_quality.gd`; built 2010).

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| pier | stone box + bands + arched panels | the outline + 1.3 m out, street to walk | each of the four outlines | M_STONE #e3dccb | portals under the deck |
| tower | `_pwt_tower` | 6.2 m square, crown 16.6 m over the walk | south outlines, at the arch's end | M_STONE cream | belfry, merlons, pinnacles |
| wing | `_pwt_arcade` | 7.5 x 5.5 m, 5.2 m + merlons | south outlines, away from the arch | M_STONE / M_PAVILION | three arches |
| pavilion | `_pwt_arcade` | 13.7 x 5.5 m, 5.2 m + merlons | north outlines | M_STONE / M_PAVILION | five arches |
