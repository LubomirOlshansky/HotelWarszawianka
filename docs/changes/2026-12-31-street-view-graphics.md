- Behind and Inside soften jagged edges. On stronger devices, choosing Blocks, Low or Medium by hand gives those views a sharper picture, and Blocks and Low follow your frame-rate setting.
- From Behind and Inside, cars and walkers stay in view farther down the road. Benches and static crowds follow the street view’s detail level, and rally parking stays visible to the near edge of each lot.
- Blocks street views have quieter grain and edges, clearer lane paint and windows, and solid tree crowns when seen from below.
- On strong devices that are not Android, Best gives Behind and Inside trees shaded for the view from below: layered crowns nearby, and real branches as the leaves fall.
- Tram poles, traffic signals and the Royal Route’s lanterns have finer shapes in every view.

## Backlog

- fixed: hand-picked Low had a smaller street image and forced 30 fps even on strong devices
- fixed: street views followed the hidden overhead zoom for fine detail, pedestrians and wide-view governor rules
- fixed: VHS used a name reserved by the canvas shader and could fail to compile
- fixed: G5, Blocks crowns were open underneath
- fixed: G6, ambient cars and walkers could pop in or out past 120 m in the clear street view
- fixed: G7, rally parking lots could disappear while the nearest cars were still in range
- found: traffic signals are unlit at night (the same dull red, amber and green as before)
- found: on a doorway close ahead (Tamka) the headlight draws a hard-edged, cut disc from Behind
- found: parked cars' wheels read as thin black strips from Behind (Świętokrzyska)
- found: street shading on the plain crowns (`--gfx=lens_trees=0`) for Medium, High and Android, once the A56 run is under +0.12 / +0.25 ms
- found: layered near crowns for single trees (not whole batches) could come back to phones, not measured

## Evidence

- The enhanced street image applies to hand-picked Blocks, Low and Medium. It stays available at the player's 30 fps setting. At 60 fps, reported moderate heat (in any view) or a sustained slow moving window (behind the car or inside) restores the ordinary budget for the session.
- The projection handoff updates the filter, outline and street detail. The container keeps one image size during camera travel.
- The longer street guard applies to pool changes. The 120 m simulation sight band still selects car update detail. Forward replacement samples can extend past the clear lens, with the population target calculated from the original band.
- High, Behind, Marszałkowska, seed 17. Each pinned headless run drove 1,000 m over 90 seconds with a scratch runtime index and geometry-only mode. Across two baseline and two final runs, cars within 60 m averaged 5.84 → 6.17 and median script time fell from 3.847 to 3.723 ms per frame (−3.2%).
- Max on the same route averaged 5.84 → 6.13 nearby cars. The isolated pair took 3.800 → 3.650 ms of script time per frame (−3.9%). Two earlier pairs run alongside other Godot checks had a median increase of 5.5%.
- Both crowd trials passed the 0.1 ms per-tick limit on the committed city sites. Across two runs, the largest measured increase was 0.066 ms at Ultra and 0.036 ms at Max. The mean active site counts rose from 17.4 to 22.2 and 28.8 respectively.
- The Blocks crown uses 32 triangles and one surface. The shader source control-flow counts held at 130 for buildings, 137 for ground, 37 for foliage, and 36 for Blocks storefronts. Orthographic shaders select the original palette. Blocks and High from above match main in pictures of the same places, apart from the thinner poles.
- Tree meshes reuse the existing city batches, with the original meshes in Classic. The crown's shadow twin takes the crown's shape: with another one the shadow cut saw-teeth into the faces, and a bare tree threw a full crown's shadow. The fixture meshes use their original batches and the tram tubes stay in the city wall surface.
- The layered near crowns first ran from Low up. A batch is 256 m wide, so they reached some 400 trees at once: +1.58 ms at the median on the Galaxy A56 (High) and +2.73 ms on the Nothing Phone 1 (Low), all of it from the crowns (tested part by part with `--gfx=lens_trees=`). So Low, Medium, High and every Android level keep the ordinary crown, the form measured on both phones: the A56 +0.10 / -0.07 ms (p50 / p95, High), the Nothing Phone -0.32 / +0.05 (Low). The plain shape with street shading (`lens_trees` 0) has main's triangle count in autumn and winter and fewer in summer, and stays behind the flag until the A56 has measured it.
