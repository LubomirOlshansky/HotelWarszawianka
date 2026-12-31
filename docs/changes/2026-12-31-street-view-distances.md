- From Behind and Inside, cars and walkers stay in view farther down the road. Benches and static crowds follow the street view’s detail level, and rally parking stays visible to the near edge of each lot.
- Blocks street views have quieter grain and edges, clearer lane paint and windows, and solid tree crowns when seen from below.

## Backlog

- fixed: G5, Blocks crowns were open underneath
- fixed: G6, ambient cars and walkers could pop in or out past 120 m in the clear street view
- fixed: G7, rally parking lots could disappear while the nearest cars were still in range

## Evidence

- The longer street guard applies to pool changes. The 120 m simulation sight band still selects car update detail. Forward replacement samples can extend past the clear lens, with the population target calculated from the original band.
- High, Behind, Marszałkowska, seed 17. Each pinned headless run drove 1,000 m over 90 seconds with a scratch runtime index and geometry-only mode. Across two baseline and two final runs, cars within 60 m averaged 5.84 → 6.17 and median script time fell from 3.847 to 3.723 ms per frame (−3.2%).
- Max on the same route averaged 5.84 → 6.13 nearby cars. The isolated pair took 3.800 → 3.650 ms of script time per frame (−3.9%). Two earlier pairs run alongside other Godot checks had a median increase of 5.5%.
- Both crowd trials passed the 0.1 ms per-tick limit on the committed city sites. Across two runs, the largest measured increase was 0.066 ms at Ultra and 0.036 ms at Max. The mean active site counts rose from 17.4 to 22.2 and 28.8 respectively.
- The Blocks crown uses 32 triangles and one surface. The shader source control-flow counts held at 130 for buildings, 137 for ground, 37 for foliage, and 36 for Blocks storefronts. Orthographic shaders select the original palette. Pixel comparison is pending a renderer.
