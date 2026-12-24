- Houses are back on phones with an older Adreno graphics chip, such as the Nothing Phone 1.

## Backlog
- fixed: the Nothing Phone 1 (Adreno 642L) drew no houses at all, first with link errors, then (build 21's frozen shader) without any error. Cause: const tables that a pixel indexes. The old copy now takes the house rows as uniforms from today's `building.gdshader` (`gpu_quirks.gd` `give_building`) and works out its dither; `check_shader_budget.gd` keeps const tables out of that copy
- found: that phone's good frame rate on builds after 22 was measured on a city without houses; measure again with houses
- found: on old Adrenos the 23 December glass profiles, home rooms and bridge night profiles are not drawn until one shader works on every phone
