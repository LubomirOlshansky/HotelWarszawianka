# Syrenka na Powiślu: spec

Site `syrenka_powisle` in `game/scripts/landmarks/river.gd` (`_build_syrenka_powisle`, `_powisle_wall`,
`_powisle_slopes`, `_syrenka_powisle_figure`); the square behind her is the place `syrenka_plaza.gd` and the
paving is laid by `tools/bulwar_syrenka_ground.py`.
Rebuilt 2026-12-23 (F: can the part with the mermaid and the fountains be made better?). The version of
2026-11-20 stood on a pedestal about twice too tall and faced the river; the ground under her was one slope.

Sources (reference only, never committed or shipped): street photos and panoramas of 2019 to 2026 from the square,
from her platform and from the plaza below (refs/syrenka_powisle/), GUGiK's current orthophoto from x 520
eastwards (refs/bulwar_syrenka/), the monument's Wikipedia article (statue 2.75 m; Ludwika Nitschowa, 1939; basin by
Stanisław Pomian-Połujan). The 3D Tiles view (2026-12-23) shows the bank
during the boulevards' construction, before the square was paved and the water mirror built: it confirms the basin's
size and where she stands in it, nothing more. The aerial stops at x 520, so the far half of the water mirror stands
on street photos and OpenStreetMap alone.

## 1. Identity

The riverside Mermaid: a green bronze mermaid kneeling on her scaled tail on a wave base, the round shield on her
left arm turned to the square, the broad sword level over her head, the tail curling up behind her into a
fluke. She kneels low, at the edge of the upper boulevard, and looks along the river to Most Świętokrzyski. From the
square only a low sandstone basin shows; from the plaza below, a tall rough sandstone wall with three arches.

## 2. Massing

Frame: origin (550.8, -692.0) (the centre of the mapped basin), `u` to the river (0.755, -0.656), `v` along the bank
to the metro. `g` is the square's ground, `foot` the plaza's (about 3 m lower).
Basin u -2.75..1.9, v ±5: rim to g + 0.5; the platform she stands on 3.5 x 4.9 m to g + 0.78, close to the middle
(v -0.3); two dressed blocks on the river side. Pedestal: a tapering block to g + 1.42, a slab to
g + 1.76. Wall base u 1.9..2.45, foot to foot + 1.15 with a ledge. The figure as cast (2.75 m) drawn 1.15 times:
the sword at about g + 4.9. The drop from the square to the plaza is map_builder.gd SUNKEN `sy_foot`, `sy_north`,
`sy_corner`.

3D check: refs/syrenka_powisle/3dtiles/syrenka_powisle_top.png 2026-12-23

| volume | map | 3D view | verdict |
| --- | --- | --- | --- |
| basin | mapped `water` ring and wall, 10.2 x 4.8 m | a stone box of that size, its corners higher | match |
| figure | not mapped | a peak near the middle of the basin, on a stepped block | fixed (v -1.2 moved to -0.3) |
| river wall | a mapped wall line | a tall wall straight down from the basin | match |
| slopes | none | a stone slope on each side of the wall | match |
| square and water mirror | mapped after 2020 | grey ground and lawns, the bank still a building site | differs (the view is older than the square: photos and the aerial are used) |

## 3. Facade

The wall: rough sandstone in courses of uneven height with staggered joints and four tones; the ledge; the base
with three low wide arches ringed in paler stone, a film of water falling in each, a 2.6 m strip of water at the foot
behind a low kerb.

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| south-west | the square and the water mirror | 315 | refs/syrenka_powisle/sv/an_90.jpg, refs/syrenka_powisle/sv/da_0.jpg | yes | the low basin, the shield, the tail to the right, the sword level |
| north-east | the plaza and the river | 135 | refs/bulwar_syrenka/pano/1390166063246474.jpg, refs/syrenka_powisle/sv/g17c.jpg | yes | the rough wall, the ledge, three low arches, sett slopes, her back and tail |
| north-west | the bridge | 225 | refs/syrenka_powisle/sv/g17a.jpg | no | her front from the side, the wall's end, the slope |
| south-east | the metro stair | 45 | refs/syrenka_powisle/sv/an_0.jpg | no | the basin's end and the hedge |

## 4. Roof

None. The setts and the water strip lie on the ground out of the roof grid.

## 5. Colour and material

| Part | Colour | Material code |
| --- | --- | --- |
| Sandstone | #cdb48a, light #dcc8a2, shade #b39a73 | M_STONE |
| Rough wall stones | #c2a26c #a58a5e #8d8069 #cdb48a, mortar #5f5140 | M_STONE |
| Dressed tops at night | the stone's own colour | M_STONE_LIT |
| Basin water and strip | #3f6c86 | M_STONE |
| Falls and basin jets | #a9c6cf | M_STONE_LIT (a soft glow at night) |
| Sett slopes | #8a8782 #6a6b6d #9a827c #7b706b | M_STONE |
| Plaque's block | granite #7f8186 | M_STONE |
| Bronze | #55806f, shade #3b5f53, light #7fae9a | M_STATUE_LIT |

No new material or draw call.

## 6. Ground

Card "Syrenka na Powiślu" (PL and EN). One collision ring round the basin and the wall. Setts slope down either side
from the map's own clipped hedges. Behind her a dark granite carpet about 10 m wide runs to the water mirror, pale
slabs either side, grey bands towards the bridge that continue the plaza's below. The mirror is a slate-blue film of water
with two lines of jets and light strips laid along it.

## 7. Night and hours

Night check: refs/bulwar_syrenka/pano/1390166063246474.jpg 2026-12-23

Family: floodlit stone

Profile: public_dark

| element | where | colour | hours | kit call |
| --- | --- | --- | --- | --- |
| flood | the figure, from the square and the bridge side; from the river she is nearly a silhouette | white, slightly warm | all night | M_STATUE_LIT, eggs.gd's halo |
| edges | the basin's jets and the falls in the arches, the light strips in the plaza and the mirror | pale blue, warm white | all night | M_STONE_LIT, M_LAMP |

By day and in rain: low sun picks out the rough stones and the fluke; the wet dark carpet reflects the strips.

## 8. Detail level and budget

L2. Budget 2300 triangles (`check_mesh_quality.gd`); built 2252. Turntable: `tools/turntable.sh syrenka_powisle`.

## 9. Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| basin | body, four rims, two blocks | 4.65 x 10 m, rim 0.44 m | u -2.75..1.9 | M_STONE | 1 fountain basin |
| platform | box | 3.5 x 4.9 x 0.7 m | u -0.5, v -0.3 | M_STONE | 1 fountain basin |
| wall | stones in courses | 10 m wide, about 2 m high | u 1.9 | M_STONE | 2 river wall |
| base | box, ledge, three arches, falls | 10 x 1.15 m | u 2.45 | M_STONE, M_STONE_LIT | 2 river wall |
| strip | water, kerb | 2.6 x 10 m | u 2.45..5.05 | M_STONE | 2 water at the foot |
| slopes | setts on the ground | v ±5 to -19 and 10 | u -1.3..2.45, -1..8 | M_STONE | 2 slopes |
| pedestal | frustum, slab | 1.72 x 2.84 m | u -0.5, v -0.3 | M_STONE | 3 pedestal |
| figure | lofts, beams, a domed shield | 2.75 m x 1.15 | on the slab | M_STATUE_LIT | 4 bronze |
