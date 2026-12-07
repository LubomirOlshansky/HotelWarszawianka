# ADR-0026: The city's shader pipelines compile during the build under the title, never all in the first drawn frame

- Status: proposed (lands with #PRNUM)
- Date: 2026-12-07
- PRs: #PRNUM (the first-launch wait, F 2026-12-07)
- Area: performance
- Owner: game/scripts/main.gd (`_warm_under_title`, `WARM_SCALE`, `_launch_frame`)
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
- Under the title the hidden view's SubViewport draws every frame the build yields
  (UPDATE_ALWAYS) at WARM_SCALE (0.25) of its 3D size. Each part's pipelines compile as the part is
  added, on the engine's workers while the build continues. When the build is done the view's
  defaults come back (UPDATE_WHEN_VISIBLE, scale 1) and the view is shown.
- Test runs (no title) build in one go and draw nothing early, as before.
- `launch: first city frame N ms · P pipelines (D compiled on draw)` is printed on every launch
  through the title; a launch log over the budget fails check_phone_bench.py.

Chosen against:
- The shader baker (export option): measured 7 Dec on the iPhone 11, no gain; it refused 31 shaders
  ("compiled with argument buffers enabled, but this device does not support them"), costs 11.6 MB
  and can't run under `--headless` exports. It only skips the source-to-intermediate step; pipeline
  creation stays on the device. Worth one more test on an A14+ iPhone (argument buffers).
- Showing the city a few nodes per frame after the build: the same total time, only a moving bar.

## Consequences
- The build's yielded frames each pay a small 3D draw (a quarter-size image) under the title.
  On the software GPU that made the build slower (it draws on the CPU); on a phone the draw is a few
  ms and the compiles run on the spare cores.
- Pipelines the build doesn't show (sectors streamed in later, effects added in play) still compile
  when they first appear, as before; they are a few per sector, not the whole city.
- The cloud test: first city frame 46 s -> 4 s; the title's wait then ran frames and ended on its
  own limit. Phone numbers go in History when measured.

## Revisit when
- A Godot upgrade precompiles pipelines for code-built meshes and material overrides at load
  (the "Mesh" step), or the shader baker works on the oldest supported iPhone.
- The first city frame on a fresh install goes over the budget again.

## History
- 2026-12-07: written (the first-launch freeze, iPhone 11 fresh install 18.9 s frame).
