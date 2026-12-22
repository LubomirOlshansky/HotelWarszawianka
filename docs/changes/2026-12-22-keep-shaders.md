- On Android the game should start faster from the second launch on: it keeps the shaders it built the first time.

## Backlog
- fixed: the Samsung A56 built the same 68 shader pipelines in one 8.5 s frame on every launch. Godot writes its Vulkan pipeline cache only after 3 MB of growth or when the game quits, and Android kills an app instead of quitting it. It is written every 0.25 MB now (project.godot `rendering_device/pipeline_cache/save_chunk_size_mb`)
- found: the log says how much was kept: `pipelines: N KB kept from earlier launches` at the start of the build and `pipelines: N KB on disk for the next launch` at its end. 0 on iPhones: the engine keeps no file on Metal

## Decisions
- ADR-0028

## Evidence
- Samsung A56, main 9012ca20, 22 Dec: `a frame of 8485 ms after hud` on a first launch and 8,559 ms on a warm one, 68 pipelines in each.
- The rule was read in the engine's source (4.7.2, rendering_device.cpp `update_pipeline_cache`). The cloud's software GPU gives no cache data at all, so only a phone can show the gain: not measured yet.
- Guard: `check_tiers.gd` (the cache is on and saved in steps of 0.5 MB or less).
