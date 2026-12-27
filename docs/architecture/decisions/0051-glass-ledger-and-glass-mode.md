# ADR-0051: One glass profile ledger, and a glass_mode global per tier

- Status: accepted
- Date: 2026-12-21
- PRs: #1804 (on #1747)
- Area: graphics
- Owner: game/data/glass_profiles.json + tools/glass_profiles.py (IDs and the generated shader constants), game/shaders/building.gdshader (optics), game/scripts/tiers.gd (`glass_mode`), game/scripts/main.gd (`_set_quality` writes the global)
- Guards: tools/glass_profiles.py --check (verify step `shaderids`), game/tools/check_shader_budget.gd (`_glass_variant_problems`, budget 386), game/tools/check_tiers.gd, game/tools/check_night_kit.gd (KEEP sites 0 px)

## Context

The towers plan (F, 20 Dec) gives each glass tower its own pane module, tint and night use. A per-building material would add draw calls, which the phone pays for; per-building shader constants typed by hand drift from the models that use them. Reflections cost fragment time that Low and the lite (Adreno, iPhone 11 sampler-limited) path cannot pay, and the lite copy must stay under the Adreno link limit.

## Decision

Glass looks live in one ledger, `game/data/glass_profiles.json`. `tools/glass_profiles.py` assigns the IDs and writes the constant tables into `building.gdshader` between markers; a model asks for a profile by name and the shared building material carries it in the `M_GLASS` code as 12 + id/128, so no material or draw call is added. Pane optics (sky gradient, skyline lines, reflection) run only when a fragment has a pilot profile AND the global `glass_mode` is above 0. `glass_mode` is 0 on Low and whenever the lite shader is in use, 1 on Medium, 2 on High and up; the lite copy strips the optics blocks entirely. The default of the global is 0, the old look.

## Consequences

New glass towers add a ledger row, not a material. A ledger edit without regenerating fails `shaderids`. The building shader budget is a ratchet (386, measured 384 full / 379 lite) instead of the old 505 ceiling: the plan stages each step's cost, so room is spent on purpose. The Adreno hardware limit (lite passed at 508) is unchanged.

## Revisit when

Profiles outgrow the 128 slots of the code's fraction, or a phone bench shows Medium's reflections cost more than the tier's budget.

## History

- 2026-12-21: first version, with towers A1a-A2.
- 2026-12-23: the optics and tables are compiled out of both shader copies on every tier (`NO_GLASS_TABLES` in building.gdshader): +0.88 ms of GPU on the Galaxy A56 with `glass_mode` on or off. Bringing them back on Ultra and Max needs its own phone test.
