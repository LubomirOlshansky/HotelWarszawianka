- The city's first moments after the loading screen should stutter less: the graphics prepared while it loads are no longer thrown away just before you drive.

## Backlog
- fixed: the build's end set the sun's soft-shadow filter again under the title (main.gd `_set_quality` at the 0.99 mark), and Godot 4.7.2 clears every scene shader's pipelines on that call even when the value is unchanged (renderer_scene_render_rd.cpp `directional_soft_shadow_filter_set_quality` -> `_update_shader_quality_settings` -> scene_shader_forward_mobile.cpp `set_default_specialization` -> `clear_pipelines`), so the first city frame recompiled what the warm-up had compiled. The extras now have one owner, `Tiers.apply_render_extras` (tiers.gd, the quality-extras owner per docs/architecture/extending.md), which sets the filter only when it changes and is applied before the warm-up draws
- fixed: the warm-up drew with MSAA off and Ultra / Max (and the Mac from High) switched to 4x at the build's end; MSAA is in every pipeline's key, so those pipelines were compiled for the wrong target. The warm-up now draws with the level's final MSAA
- found: the launch log has a `pipelines: warm end` and a `pipelines: first city frame` line (mesh / surface / draw / specialization compilations, the second with its growth over the first); compare them before and after on the iPhone 11 and the Nothing Phone (launch-time plan v2 item 1)
- found: the warm-up still draws with the sun's shadows and glow allowed (time_of_day.gd defaults) until `_set_quality` at the 0.99 mark; on Low (Auto's level on the Nothing Phone) that compiles shadow-pass pipelines the level never uses. Applying the level's shadows and glow before the warm-up is the next small candidate, after the counters show this one
- found: the race signals' `disable_receive_shadows` feature key (launch-time plan C7) is left for a measured pilot

## Roadmap
- added: "[ ] Launch time item 1: warmed pipelines kept (filter skip, final MSAA before the warm-up); before/after `pipelines:` lines on the iPhone 11 and the Nothing Phone"

## Decisions
- ADR-0028

## Evidence
- Guard: `check_tiers.gd` `_check_render_extras` (verify step `tiers`): a level applied twice, at every level, phone and Mac, with and without `--gfx=` overrides, makes no pipeline-clearing call; a level change makes one only when the filter changes; the project's own filter is never set again; no script but tiers.gd calls the clearing setters; main.gd applies the extras in `_build_world` before `_warm_under_title`.
- No ADR: a fix with its guard; it applies ADR-0028 (shaders compile during the build) and adds no owner or pattern across systems.
