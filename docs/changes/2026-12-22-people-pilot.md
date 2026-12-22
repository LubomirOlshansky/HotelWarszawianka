# People: a new walker figure with bags, backpacks, phones, coats and long hair

**Player line:** People in the streets look more varied. Some carry a tote or a backpack, some walk with a phone at the ear, and some wear a coat or have long hair.

- The pedestrian figure (models.gd `PERSON`, from #1734's one builder) gains knees, elbows and shoes, plus five looks: a tote, a pack, a phone forearm, long hair and a coat skirt. Every person mesh carries all of them, and actor.gdshader folds away the rows a person doesn't have, using the person's look stored in the instance alpha's 16s (`Models.person_look`). There are no new draw calls and no new materials. Walkers get a look at birth from a birth count, so the walker RNG's draws don't change. Bus-stop waiters get a look per slot. Every other user of person_mesh (crowds, trains, clubs...) keeps alpha under 16, so it shows the plain figure.
- Triangles: 190 per person (was 84), 18 boxes with the looks folded to points when off.
- The shader's leg swing now tests `alpha mod 16 < 2` and only the rows marked ±1, so looks don't swing. `pose_alpha` and `walk_alpha` keep the look through a dive.
- Guard: check_kukuryznik asserts that a look survives a dive and the walk back, that the family pick and swing test still read the walker's own alpha, that each look bit appears among 1000 people (but not on all of them), and that the figure's look rows are marked.
- The A1 pilot sheet (`game/tools/people_sheet.gd`) now also draws a row through the game's own shader path. Found in the pilot: at the driving zoom, silhouette (bags, phone, sitting) carries far more than detail.
- Next (not here): crowds' sitters on benches with knees (`Models.PERSON_SIT`), and winter coats tied to the season.
- Roadmap: livelier places A2 (production people).
- Bench (cloud, llvmpipe, Marszałkowska default view, High, traffic Low), main → this branch: main pass 54 → 54 draws, shadow pass 36 → 36, triangles 1.61 M → 1.69 M, people script 1.30 → 1.34 ms, GPU 459 → 488 ms (software renderer, noisy). The total draw count went 137 → 138 and objects 172 → 173, but the main and shadow passes are unchanged. Phone row 22zzpeoplelooks1.
