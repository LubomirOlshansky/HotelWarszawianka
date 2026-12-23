- The very first start after installing the game is a few seconds shorter on Android, and its longest still moment about half as long.

## Backlog
- fixed: on a first launch the loading stood still in one frame while the shaders of everything built so far were compiled. The hidden warm-up view now looks at nothing until the build is nearly done, so they compile beside it (load_yield.gd `_away`). Only when the engine starts with no saved pipelines: with them the empty view made each launch longer
- found: the iPhone 11 has the same still frame on a first launch (14 s), but the game can't see on Metal whether the shaders are kept, so the iPhone stays as it was

- fixed: after some launches the next one could not use the saved shaders and compiled them all again (9.8 s in one frame on the Samsung A56's second launch). The engine asks the driver for the size of its pipeline cache and then for the data; when a worker adds a pipeline in between, the saved file has bytes at its end that its header does not count, and the engine turns the whole file away at the next start. The game now cuts that end off after the launch (load_yield.gd `mend_pipelines`), and a file with it counts as no file
- found: that is a fault of Godot 4.7.2 (`pipeline_cache_serialize` returns the longer buffer), worth a report upstream

## Decisions
- ADR-0028

## Evidence
- Samsung A56, main against an empty view on the first launch only, two fresh installs each. Launch 1: city built 22.5 / 22.4 s against 26.6 / 26.9 s, longest frame 4.2 / 4.3 s against 9.8 / 10.1 s. Launch 2: 21.8 / 21.5 s against 10.1 / 10.1 s, the turned-away file. Launch 3 equal. The mended version is not measured on a phone yet.
- The engine on a software GPU: a saved file with 100 bytes too many is "Invalid Vulkan pipelines cache header" at the start; the same file after `mend_pipelines` loads.
- Guard: `check_tiers.gd` (`_check_first_launch`).
