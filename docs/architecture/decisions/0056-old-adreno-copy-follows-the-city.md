# ADR-0056: The old Adrenos' shader copies follow the city's data and are proven on a phone

- Status: accepted
- Date: 2026-12-31
- PRs: #2297 (lands with map batch 3, #2331)
- Area: graphics
- Owner: game/scripts/gpu_quirks.gd (who gets the copies), game/shaders/old_adreno/ (the copies)
- Guards: game/tools/check_shader_budget.gd (`OLD_COSTS`: neither copy may cost more; `is_old_adreno`), verify step `shaderids` (constants the copies share); whether a driver links them only a phone can show

## Context

The Adreno 6xx driver (the Nothing Phone 1) fails to link a fragment shader past a control-flow ceiling, and then draws no houses or no ground, with no error a player sees. Since 24 December those phones got copies frozen as build 21 shipped them, the last ones known to link.

On 31 December the baked city changed what a wall means: UV.y counts from the pavement in front of the wall, window axes are fitted to each wall, and doors have modelled steps and canopies that stand where the shader paints the door. The build 21 copy reads the same data by its old rules, so it would draw doors beside their steps and keep flat windows and white shop glass.

## Decision

The copies are no longer build 21's. They stay separate files, but they follow the city's data:

- A change to the meaning of the baked wall or ground data (UV, UV2, the door and shop picks) goes into the main shader and into its copy in the same pull request.
- A look that needs no new data stays out of the copies unless it fits their budget. `OLD_COSTS` only goes down.
- No const table is indexed per pixel in a copy; tables come in as uniforms (`give_building`).
- A pull request that touches a copy is not merged before the Nothing Phone has drawn ground and houses on its normal path, at High and at Best, with no link error in its log.

## Consequences

The Nothing Phone shows the same windows and doors as other phones, and doors match their steps. The price is the lost safety of a shader that is known to link: every change to a copy costs a phone run. The build 21 copy is in git at 52e6d19f if a driver refuses the new one, but it would draw doors away from their steps on the new city.

Proof so far (31 December, commit f5abb64ba, whose shaders are the same as in a47cdbed7): eight of eight pictures on the Nothing Phone, Behind, day and night, at High and at Best with soft shadows off, show ground, roads and houses, with no link error. Best with soft shadows on loses the city on that phone with the older shaders too; that is another fault with its own fix. Still owed: the view from above on that phone, and any other Adreno 6xx, before a store upload.

## Revisit when

A driver fails to link a copy, or Adreno 6xx phones drop out of the supported ones.

## History

- 2026-12-31: first version.
