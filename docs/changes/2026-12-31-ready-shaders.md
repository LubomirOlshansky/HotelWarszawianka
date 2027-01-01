- The game loads faster, most of all the first time after it is installed, and the loading screen freezes less.
- The street no longer goes missing for a few seconds when you skip the opening flight on older Android phones.

## Backlog
- fixed: the Nothing Phone's first start drew no ground for 2.5 to 4.5 s when the opening was skipped (3 of 3 starts)
- found: iPhones still translate every shader on their first start; Godot's baker refused 31 of them on the iPhone 11 (7 Dec)

## Decisions
- ADR-0056

## Evidence
Where a first start's time went (main a21b45f9c, 31 Dec: Nothing Phone 80 s, A56 57 s to TAP TO DRIVE):

- every shader was translated from our text on the phone. The Android export now does it (`tools/bake_shaders.py`,
  141 files, 24 MB) and the engine finds them in the app;
- the shaders for the view behind the car were asked for after everything else: two frames of 7.2 and 5.3 s on the
  Nothing Phone. A first launch now asks for them as the warm-up starts, so they compile beside the build, and the
  warm-up's empty view has an empty world of its own, so its frames no longer wait for the compiling workers;
- 77 script files were read one by one on the main thread during the build, on every launch. They are read on a worker now.
- the title then waited 3.2 to 3.4 s, on every launch, for the 12 sectors round the start, read one after another. Their
  files are now read on a thread of their own while the city is built (`SectorStreamer._read_early`).

The missing ground: behind the car the ground and the houses change to shaders of their own, and Godot draws a new
one with its large all-purpose pipeline until the small one is compiled. On the Adreno 642L that large one draws
nothing, without an error. The change now waits until what was asked for is compiled (`LoadYield.settle`); until then
the shaders from above, which are ready, draw the street.

Cloud, release engine, four cores: without a renderer "city built" 13.2 and 15.9 s before, 8.6 s after (two runs each);
with software drawing, first start, 105 s before, 80 s after. The wait for the sectors, software drawing, a frame of
about 130 ms: over 10 s before (it ran into its limit), 3.4 s after, one start each.

Phones, 31 Dec and 1 Jan, icon to TAP TO DRIVE, main against this (f0f89a2e3): Nothing Phone first start 82 to 54.5 s,
later starts 40 to 44 down to 37.8 to 39.1 s; A56 first start 62.5 to 41.6 s, second 34.9 to 32.0 s. No errors; 25 MB more
memory in play on the A56.

The first phone build drew no ground and no houses (18 link errors): exported on a Mac, whose editor draws with Metal,
the baker wrote SPIR-V 1.6 instead of 1.4 under the names the phone looks for. `bake_shaders.py` now asks for Vulkan
and the phone's renderer and stops the export when something else ran.
