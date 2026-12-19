- 3D padel's court draws on the iPhone 11 again, and 3D padel is offered there once more.

## Backlog
- fixed: 3D padel's court and signs drew black on the iPhone 11 (F, 2026-12-18). Its GPU (A13, Metal without argument buffers) has 16 sampler slots in a shader stage, and Godot 4.7.2 puts the anisotropic repeat sampler in slot 17, so Metal refused the pipelines of every surface that sampled that way: the turf shader and three sign materials. Found with a probe scene on the phone, one setting at a time: shadows, MSAA, the environment, lights, the athletes and the crowd all built; only anisotropic + repeat failed, and the same texture with clamp passed. The signs now keep anisotropic filtering with clamp (the board strips are cut into one quad per 3.2 m sign so the sign still runs the whole wall), and the turf wraps its tiling noise by hand (`fract()` + `textureGrad`, so it stays sharp at a slant). iPhone 11: no Metal errors in either hall, 59.3 fps at PALETY and 59.5 at WTS DESKA (about 141 draws, unchanged). Guards: check_shader_budget fails on a spatial shader uniform with an anisotropic filter and `repeat_enable`, and check_padel3d_flow walks the built court for a material with an anisotropic filter and `texture_repeat`, or a clamped texture with UVs past 0..1. Upstream: godot#121404 (4.7.3/4.8) frees samplers for the same limit.
- fixed: Settings "Padel 3D" on Auto offers 3D from High graphics again (it was Ultra only for an evening while the iPhone 11 drew the court black).

## Decisions
- ADR-0043
