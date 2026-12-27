- Stadion Narodowy has a quilted roof, a Polish flag above the pitch and two NARODOWY signs that light up after dusk; at night its stands and pitch are floodlit, the roof glows round the opening and the stairs shine gold. Most Poniatowskiego has its stone towers with stairs and a soft light after dusk, and rounder arches over the river. Behind its ramp stand 49 Saska Kępa houses with their own roofs, colours and balconies. By the river road there is a new hall with two lit KEBAB FM 87,3 boards and a small club with a terrace.

## Backlog
- fixed: The stadium's mast lights picked up automatic red tower halos and the stair lights looked orange in daylight.
- fixed: The riverside hall stood on the site of an older, taller model (`m36`), now retired in favour of `nar_wybrzeze`.
- fixed: Eight older places round the stadium where a car drove through a wall are closed (its kerb is solid now).
- found: Saska Kępa's houses south of z -190 (Berezyńska to Zwycięzców) are still plain.
- found: Running `front_set.py roofs` again on a finished street set overwrites hand-set roof shapes.

## Evidence
Triangles: stadium 9052 to 17014 (budget 19480), bridge towers 4574 to 10658, bridge spans 47408 to 53716, the 49 houses about 20800, five small sites about 3700. All of it goes into the sectors' shared building surfaces.
Checks on the joined tree: check_sites, check_fronts (49 houses), check_mesh_quality, check_facade_kit, check_spec, check_roads, check_architecture, check_night_kit, check_shader_budget, check_sector_weight, check_aviation.
Sector files: s_1_-1 +11 %, s_2_-1 +12 %, s_3_-1 +17 % in bytes, recorded in tools/sector_weight.json; nodes and pieces stay inside the slack.
Two independent looks by the art-director agent, one round of fixes each.
Not in this change: the ground round these places (trees, parked cars, lawns), which comes with the joint map batch.
Drawn at five fixed cameras round the stadium, bridge and houses (prebuilt, High, 1266x585), before and after: 68 to 180 draw calls became 70 to 190 (+0 to +10), triangles +3 to +8 %. No phone number yet.
