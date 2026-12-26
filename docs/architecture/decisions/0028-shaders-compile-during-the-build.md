# ADR-0028: The city's shader pipelines compile during the build under the title, never all in the first drawn frame

- Status: accepted
- Date: 2026-12-07
- PRs: #1436 (the first-launch wait, F 2026-12-07), #1760 (pipelines kept)
- Area: performance
- Owner: game/scripts/main.gd (`_warm_under_title`, `WARM_SCALE`), game/scripts/load_yield.gd (which frames draw, `launch_frame`)
- Guards: tools/check_phone_bench.py (verify step `phonebench`): a launch log's `launch: first city frame N ms` over `_launch_first_city_frame_ms` in tools/phone_bench.json (3,000) fails

## Context
A fresh install of the iPhone 11 (2026-12-07, 614900a3, release-type build) took 50.7 s from tap to
"tap to drive"; the second launch 24.6 s. A diagnostic run split the difference: after the build,
the title's wait was ONE frame of 18,853 ms, with no sector work in it. The 8 s limit of the wait
(TITLE_WAIT_MS) could not cut it: the limit is checked once per frame and no frame ran.

The cause: since the loading bar (5 Nov), the 3D view is hidden under the title until the build is
done, so the engine saw none of the city's surfaces until the first frame that drew them, and that
frame built every shader pipeline at once. A cloud run on a software GPU (lavapipe, cold cache)
counted it: 111 surface pipelines + 30 specialisations, all in the first frame (46 s there). The
second launch is quick because the driver's pipeline cache keeps them.

Godot 4.4+ compiles a surface's pipelines on worker threads when a frame is about to be drawn and
the surface is new in the scene (docs: tutorials/performance/pipeline_compilations, "Surface"). So
the pipelines only have to be seen earlier, while the build is still going.

## Decision
- Under the title the hidden view's SubViewport draws twice a second and at the end of each build
  step (LoadYield asks with UPDATE_ONCE; until 2026-12-21 every yielded frame drew it) at WARM_SCALE
  (0.25) of its 3D size, in the launch's own light and level (`TimeOfDay.warm`). Each part's pipelines compile as the part is
  added, on the engine's workers while the build continues. When the build is done the view's
  defaults come back (UPDATE_WHEN_VISIBLE, scale 1) and the view is shown.
- Test runs (no title) build in one go and draw nothing early, as before.
- The engine saves the built pipelines every 0.25 MB (project.godot `save_chunk_size_mb`, 2026-12-22;
  Vulkan only). Its default is 3 MB or a clean exit, and a phone's app never exits cleanly.
- `launch: first city frame N ms · P pipelines (D compiled on draw)` is printed on every launch
  through the title; a launch log over the budget fails check_phone_bench.py.

Chosen against:
- The shader baker (export option): measured 7 Dec on the iPhone 11, no gain; it refused 31 shaders
  ("compiled with argument buffers enabled, but this device does not support them"), costs 11.6 MB
  and can't run under `--headless` exports. It only skips the source-to-intermediate step; pipeline
  creation stays on the device. Worth one more test on an A14+ iPhone (argument buffers).
- Showing the city a few nodes per frame after the build: the same total time, only a moving bar.

## Consequences
- The compile time is not hidden, only moved: on the iPhone 11 the build steps grew from 16.6 s
  to 35.2 s while the frozen frame went from 18,853 ms to ~195 ms, so a fresh install still takes
  ~50 s to "tap to drive", now behind a moving bar instead of a frozen screen. Shortening it needs
  fewer pipelines (fewer distinct shaders/variants) or pipelines that come pre-made.
- Pipelines the build doesn't show (sectors streamed in later, effects added in play) still compile
  when they first appear, as before; they are a few per sector, not the whole city.
- The cloud test: first city frame 46 s -> 4 s; the title's wait then ran frames and ended on its
  own limit.

## Revisit when
- A Godot upgrade precompiles pipelines for code-built meshes and material overrides at load
  (the "Mesh" step), or the shader baker works on the oldest supported iPhone.
- The first city frame on a fresh install goes over the budget again.

## History
- 2026-12-07: written (the first-launch freeze, iPhone 11 fresh install 18.9 s frame).
- 2026-12-07: A56 (cold 45.4/44.4 s, warm 39.4, PSS peak 2.39 GB, first city frame ~300 ms) and Nothing (cold 77.1/74.1 s, warm 48.0, PSS 1.25 GB, other apps closed by Android on cold runs, game not killed); no freezes, no kills. Reducing the count: TD-48.
- 2026-12-07: iPhone 11, two fresh installs of #1436: launch to title ready 49.6 / 50.3 s (before
  47-51 s); build steps 35.2 / 35.3 s (before 16.6); first city frame 198 / 191 ms, 115 pipelines,
  12 compiled on draw; start sectors 2.5 / 2.7 s (before 18-19). Freeze gone, total unchanged.
- 2026-12-21: the warm-up drew the whole hidden city in each of ~400 yielded frames, and in the
  engine's default light, so the level and the hour set at the end compiled a second set of
  specializations in one frame. Now it draws twice a second, in the final light. Cloud, software GPU:
  a launch with warm caches built the city in 34 to 36 s (61 to 68 s before); on cold caches the last frame of the
  build went from 24 s to 2.7 s. Phones not measured yet. Tried and dropped, no gain in the cloud: asking
  for the pipelines with the camera seeing nothing, and starting the shaders in boot.gd.
- 2026-12-23: on a launch with no saved Vulkan pipelines the warm-up looks at nothing until the build's
  last steps (load_yield.gd `first_launch`, `_away`): the engine asks for a new surface's pipelines all
  the same, and no frame waits for them. Dropped in the cloud on 12-21 (lavapipe compiles at the draw),
  measured on the A56: longest frame 10.3 s to 4.7 s, city built 4.5 s sooner; on every launch it cost
  5.5 s with the pipelines kept, so later launches and Metal draw the city as before.
- 2026-12-23: compiling beside the build made the engine save its pipelines while workers added more, and
  such a file has bytes its header doesn't count, so the next start turned it away (A56: the 9.8 s frame
  came back on launch 2). `mend_pipelines` cuts them off 4 and 60 s after the city is first shown.
- 2026-12-25: whether a launch is a first one is told by a note the last launch left beside a file that
  was good when last looked over (`look_over`, every second), not by the file as the build begins: on the
  A56 that said "0 KB" at every launch, and each later one took the first launch's way, 6 s longer.
  A save made while workers compile can come out almost empty, so the last whole one is kept beside it
  and put back (`GOOD_COPY`).
  And once nothing compiles for a second, and
  when the app is left, the engine is asked for a full save (`_save_pipelines`, `leave`).
