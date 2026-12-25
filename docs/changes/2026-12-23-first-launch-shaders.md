- On Android the first start after installing is a few seconds shorter, its longest still moment about half as long, and later starts can be about twice as fast.

## Backlog
- fixed: on a first launch the loading stood still in one frame while the shaders of everything built so far were compiled. The hidden warm-up view now looks at nothing until the build is nearly done, so they compile beside it (load_yield.gd `_away`). Only when the engine starts with no saved pipelines: with them the empty view made each launch longer
- found: the iPhone 11 has the same still frame on a first launch (14 s), but the game can't see on Metal whether the shaders are kept, so the iPhone stays as it was

- fixed: after some launches the next one could not use the saved shaders and compiled them all again (9.8 s in one frame on the Samsung A56's second launch). The engine asks the driver for the size of its pipeline cache and then for the data; when a worker adds a pipeline in between, the saved file has bytes at its end that its header does not count, and the engine turns the whole file away at the next start. The driver may then hand over next to nothing (the A56: 1.97 of 1.98 MB missing), so the game keeps a copy of the last whole save, looks the file over every second on a worker thread and puts the copy back (load_yield.gd `look_over`, `mend_pipelines`). The engine's file is only ever replaced as a whole, never changed in place, so a save under way can't be mixed with a repair. Fixed upstream in Godot's master (one `resize` in `pipeline_cache_serialize`), not in 4.8: this goes when our engine has it
- fixed: a later launch was taken for a first one, about 6 s longer, although the engine had most likely loaded its saved shaders (no frame over 100 ms). The game read the engine's file as the build began. Now the last good look leaves a note beside the file (`KEPT_NOTE`), and the next start goes by the note. The first start after this update has no note yet, so it counts as a first one, once
- found: that is a fault of Godot 4.7.2 (`pipeline_cache_serialize` returns the longer buffer), fixed in its master since

## Decisions
- ADR-0028

## Evidence
- Samsung A56, main against an empty view on the first launch only, two fresh installs each. Launch 1: city built 22.5 / 22.4 s against 26.6 / 26.9 s, longest frame 4.2 / 4.3 s against 9.8 / 10.1 s. Launch 2: 21.8 / 21.5 s against 10.1 / 10.1 s, the turned-away file. Launch 3 equal.
- Samsung A56, the version mended only at 4 and 60 s (4316ef10, 2026-12-25), city built at launches 1 / 2 / 3: 24.8 / 17.8 / 17.4 s and 23.5 / 15.6 / 16.3 s, against 29.9 / 10.4 / 11.0 s and 28.3 / 10.1 / 10.1 s. Longest frame of launch 1: 4.5 / 4.6 s against 10.7 / 10.7 s. "0 KB kept" at every launch.
- Samsung A56, with the note but no copy (449547037, 2026-12-25): 22.3 / 9.9 / 10.1 s and 22.2 / 21.0 / 10.1 s, longest frame of launch 1 3.5 / 4.5 s. The slow one had a file cut to almost nothing at the end of the launch before. The same broken file, planted on a computer, is put right and used at the next start.
- Samsung A56, with the copy (92b79f2d, 2026-12-26), 4 fresh installs, city built at launches 1 / 2 / 3: 25.2 / 12.4 / 10.0, 25.1 / 12.1 / 10.0 (force-stopped), 24.1 / 11.9 / 10.3, 23.7 / 11.9 / 10.4 s (Home, then swiped away). Longest frame of launch 1 4.4 to 4.7 s, none over 100 ms later. Launch 2 is about 2 s behind launch 3: the last whole save of launch 1 misses the late shaders. Two builds without it, closed with Home and a swipe, took 21.4 to 21.9 s at every later launch.
- The engine on a software GPU: a saved file with 100 bytes too many is "Invalid Vulkan pipelines cache header" at the start; the same file after `mend_pipelines` loads.
- Guard: `check_tiers.gd` (`_check_first_launch`).
