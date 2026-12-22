- The game loads faster: the loading screen no longer keeps stopping the work to redraw a city you cannot see yet.

## Backlog
- fixed: the build let a frame through after every 12 ms of work, and each of those ~400 frames waited for the display and drew the whole hidden city (the shader warm-up, ADR-0028). Now the title moves at about 30 frames a second, a slow frame buys the build three times its own length of work (load_yield.gd `gap_after`), and the hidden city draws twice a second
- fixed: the warm-up compiled its shaders for the engine's default light; the level's shadows and glow and the launch's hour were set at the build's end and compiled a second set in one frozen frame. They are set before the warm-up starts (time_of_day.gd `warm`), on top of the pipelines kept by #1760
- fixed: Tamka tested each of ~5,000 bollard spots against every road in the area. The roads now lie in a 16 m grid: the place builds in about 320 ms instead of 1,600 ms in the cloud, with the same 4,140 bollards and 57 plates byte for byte
- fixed: the decorated places, the fans' kit, the wellness props and the cassettes no longer read their meshes back from the graphics chip (`SurfaceTool.append_from`, `surface_get_arrays`), which stops the renderer on each call: 350 reads for the places alone. `Place.pour` takes the SurfaceTool, `Models.append_arrays` adds a prop's arrays
- found: `Place.pour` and `pour_summer` now take a SurfaceTool, not a mesh: a branch that calls `pour(st.commit(), ...)` must drop the `.commit()` after merging main (grep `pour(` and `pour_summer(`; on 21 Dec only #1815 did). A place built alone in a check now honours `pour_summer`'s `shadows` as the game's merge already did. `LoadYield.mark` is gone; main.gd's steps use `LoadYield.step`
- found: if a phone's first launch gets worse, take back the pacing alone: in load_yield.gd GAP_MS 12, WORK_SHARE 1 and WARM_EVERY_MS 0; the rest stands by itself
- found: the launch log says what the loading bar costs (`loading bar: N frames let through, M ms in them`) and names each frame over a second with the pipelines compiled in it; read both on the iPhone 11 and the Nothing Phone, first and second launch
- found: with the driver's cache kept and only Godot's own shader cache cleared, a cloud launch took about 2 s more. Shipping a baked shader cache looks worth little on Android; the driver's pipelines are the cost, so fewer of them (TD-48) comes first
- found: a baked file for the places (launch-time plan v2 step 5, 4 to 6 days) is not needed for speed any more; the largest parts left in a headless build are the pedestrians' footways (1.2 s), the tram stops (0.7 s), the missions' roofs (0.7 s) and the notebook (0.6 s)

## Roadmap
- added: "[ ] Launch time: loading bar pacing, the warm-up in the final light, places without read-backs; first and second launch on the iPhone 11 and the Nothing Phone, before and after"

## Decisions
- ADR-0028

## Evidence
- Cloud, software GPU (Mesa llvmpipe, 4 cores), prebuilt city, 640x360, so read the direction and not the size. Warm caches, two runs each: city built in 60.9 and 68.4 s before, 36.0 and 34.2 s after; first city frame 815 and 649 ms before, 468 and 416 ms after; 119 pipelines with 12 compiled on draw before, 94 with none after. Cold caches: the build's last frame 24 s with #1760 alone, 2.7 s with the final light.
- Places: old and new geometry compared array by array over all sector meshes: same structure, largest difference under 0.01 (the old path's normals and colours were rounded by the read-back).
- Guards: `check_tiers.gd` (the light before the warm-up, the bounded share of the frames), `check_place_scripts.gd` (no read-back in the places and their neighbours), `check_tamka.gd` (the grid answers as the plain test).
