# Grób Nieznanego Żołnierza (the Tomb of the Unknown Soldier) and its two planters

## Identity

`grob`, Plac Piłsudskiego's west edge at (-865.75, -768.70), axis `GROB_AXIS` (plac.gd,
`_find_saski`'s else branch, `_build_grob`). The three surviving arches of the Saxon Palace's
colonnade (1842; the palace blown up in 1944), the Tomb's slab, the eternal flame and the guard's
posts under the middle arch. Since 2026-12-03 the site also owns the two square planters that flank
the arcade on its axis, which the map had as 2.5 m black "buildings" drawn as boxes with lit windows
(F's frame, 2026-12-03 23:18). In the reel's 1930 and 2030 eras the site is not found: the whole
palace (`palac_saski`) stands there instead.

## Massing

3D check: refs/saski_reel/3dtiles_ground/plac_ground_top.png 2026-12-03 (the Tomb's forecourt, both planters as dark-framed shrub beds about 7 m square, 15 m to each side of the arcade on its axis)

| Volume | Map | 3D view | Verdict |
| --- | --- | --- | --- |
| Arcade (4 piers per row, 2 rows, attic) | OSM parts round (-866, -769), 4.7-6.3 m | three arches with the attic over the middle | match: `_build_grob` |
| Tomb slab, flame, flag posts | OSM parts 0.3-0.8 m under the arcade | under the middle arch | match: `_grob_memorial` |
| North planter | OSM building 2.5 m, black, (-874.2, -786.2)..(-865.6, -781.0) | low dark frame, clipped shrubs | fixed: 0.45 m granite frame, 0.4 m shrub mound (`GROB_PLANTERS`), not a 2.5 m box |
| South planter | OSM building 2.5 m, black, (-866.9, -757.2)..(-858.3, -751.9) | same | fixed: the same build |
| Forecourt paving | ground shader (the square's field, its west arm) | granite field to the arcade | not ours: `ground.gdshader` |

## Facade and exposed faces

| side | faces | view | photo | hero | shows |
| --- | --- | --- | --- | --- | --- |
| Square front | Plac Piłsudskiego | 90 | refs/grob/5.jpg, refs/grob/4.jpg | yes | Three arches on four sandstone piers, white attic, a balustrade between the stubs of four columns. |
| Garden front | Saxon Garden | 270 | refs/grob/2.jpg | yes | The same three arches and four column stubs, guards' posts to each side. |
| Ends | north and south | 0 | refs/grob/3.jpg | no | One open arch, the stubs at both corners. |

The piers are pale sandstone with darker plinths; the arches open on both rows; the attic is plain
with a lighter cornice. The planters' frames are the arcade's dark granite (`GROB_GRANITE`), their
tops a dark clipped green (`GROB_SHRUB` #3f5a34), lighter on top.

## Roof

White attic and balustrade (`GROB_PLASTER` #eceae2) round a sunk blue-green sheet roof (`GROB_COPPER` #6d9a9c), with
the stub of a column over each of the eight piers (photos 2 and 5, 3D view 2026-12-26); the planters are open beds.

## Colour and material

`M_STONE` throughout: sandstone `GROB_STONE`, granite `GROB_GRANITE`, bronze bowl `GROB_BRONZE`,
the flame `M_LAMP`. No new material or draw call: the planters join the site's merged mesh.

## Ground

The forecourt is the square's paving (the field's west arm). The planters sit on the terrain at
their centre's height, their frames 0.2 m into the ground so no gap shows on a slope.

## Night and hours

Night check: refs/saski_reel/photos/tomb_unknown_soldier/ 2026-12-03 (the arcade floodlit, the flame burning)

Family: floodlit stone

Profile: public_dark

| Element | Where | Colour | Hours | Kit call |
| --- | --- | --- | --- | --- |
| flood | the whole arcade, inside and out | warm white | all night | `kit_flood(FLOOD_WARM)` |
| flood | the eternal flame's bowl before the slab | warm orange | all night | `M_LAMP` pyramid |

By day and in rain: the planters stay unlit; their frames read as dark stone, the shrubs as a dark
mass beside the pale arcade.

## Detail level and budget

L2. Budget 340 triangles (`check_mesh_quality.gd` BUDGET `grob`): built 334, of which the two
planters take 40.

## Parts table

| id | shape | size | position | material | feature |
| --- | --- | --- | --- | --- | --- |
| plinth | box | 15.2 x 8.8 x 0.8 m | GROB | M_STONE granite | base |
| piers | 8 boxes + caps | 1.3 m square, 4.7 m | GROB_PIERS x 2 rows | M_STONE sandstone | arcade |
| arches | 6 arches | 2.4 m span | between the piers | M_STONE sandstone | arches |
| attic | 2 boxes | 12.6 x 7.5 x 2.3 m | over the middle | M_STONE sandstone | attic |
| memorial | slab, posts, bowl, flame | 2.4 x 1.6 m | under the middle arch | M_STONE, M_LAMP | Tomb |
| planters | 2 x (frame prism + shrub prism) | ~7 m square, 0.45 + 0.4 m | GROB_PLANTERS | M_STONE granite, green | planters |
