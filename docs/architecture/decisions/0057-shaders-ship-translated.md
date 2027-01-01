# ADR-0057: Android ships its shaders translated, from a list the game writes itself

- Status: accepted
- Date: 2026-12-31
- PRs: pending
- Area: platform
- Owner: tools/bake_shaders.py
- Guards: the tool stops the export when it makes too few files or didn't bake on Vulkan; check_tiers (verify step `tiers`)

## Context

A Vulkan phone gets a shader in two steps: our text to SPIR-V, the same for every phone, then SPIR-V to its own
chip. Godot did both on the phone at the first start, which held every core during the city's build. Its export
option "shader baker" does the first step ahead, but not in a `--headless` export; it opens every scene of the
city, finds only materials that are files (most of ours are made in code), and hashes the shaders with the
desktop's drawing settings, so a phone would find none of them.

## Decision

`tools/bake_shaders.py` runs before the Android export. The game starts once without a picture and writes a
material for every shader it holds (`game/tools/shader_set.gd`); a small project of our shaders and those
materials, with the phone's settings, goes through Godot's baker; `addons/nw_android_export` puts the files into
the app where the engine looks first. Both number formats (half and full) are included.

## Consequences

The app grows by about 24 MB. A shader that is missing or stale is translated on the phone as before. One
that is there is trusted: the engine finds a file by the shader's text, not by how it was translated. So the
baking editor must run on Vulkan (`--rendering-driver vulkan`, checked in its log): on a Mac's Metal it writes
SPIR-V 1.6 under the same names, and the Nothing Phone then draws no ground and no houses. A changed `.mobile` drawing setting that is part of a shader's hash must be known
to the tool (`PHONE`). A new Godot version needs a look at both.

## Revisit when

Godot bakes in a headless export with the target's settings, or iPhones get the same.

## History

- 2026-12-31: written.
