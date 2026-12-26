- Stadion Narodowy has a quilted roof, a Polish flag above the pitch and two NARODOWY signs that light up after dusk. Most Poniatowskiego has its stone towers with stairs and a soft light after dusk, and rounder arches over the river. Behind its ramp stand 44 Saska Kępa houses with their own roofs, colours and balconies. By the river road there is a new hall with two lit KEBAB FM 87,3 boards and a small club with a terrace.

## Backlog
- fixed: The stadium's mast lights picked up automatic red tower halos and the stair lights looked orange in daylight.
- fixed: The riverside hall stood on the site of an older, taller model (`m36`), now retired in favour of `nar_wybrzeze`.
- found: Saska Kępa's houses south of z -190 (Berezyńska to Zwycięzców) and two orange ones on Finlandzka near (1730, -322) and (1730, -290) are still plain.
- found: Running `front_set.py roofs` again on a finished street set overwrites hand-set roof shapes.

## Evidence
Triangles: stadium 9052 to 16234 (budget 19480), bridge towers 4574 to 10658, bridge spans 47408 to 53716, the 44 houses about 19700, five small sites about 3700. All of it goes into the sectors' shared building surfaces.
Checks on the joined tree: check_sites, check_fronts (44 houses), check_mesh_quality, check_facade_kit, check_spec, check_roads, check_architecture.
Two independent looks by the art-director agent, one round of fixes each.
Not in this change: the ground round these places (trees, parked cars, lawns), which comes with the joint map batch.
