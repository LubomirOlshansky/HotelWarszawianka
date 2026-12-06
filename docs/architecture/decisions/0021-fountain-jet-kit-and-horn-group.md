# ADR-0021: Fountains share one jet kit; the horn reaches places through one group; game code never reads a shader global back

- Status: proposed (lands with #1380)
- Date: 2026-12-06
- PRs: #1380 (Park Fontann)
- Area: city
- Owner: game/scripts/fountain_jets.gd (the kit), game/scripts/buses.gd (`HORN_GROUP`), game/scripts/places.gd (joins the group)
- Guards: game/tools/check_fountain_show.gd (the park reads the lights from the clock's owner, never `global_shader_parameter_get`), game/tools/check_spire_motion.gd (the Spire's jets on the kit), tools/check_architecture.py (main.gd's line ratchet)

## Context
Park Fontann needed about 150 jets that answer the car, the horn and an evening show. The Spire
already had 20 jets in its own shader. Each jet as a node, or a particle system, would cost a draw
call or GPU particles per jet on the phone. The horn's handlers lived in main.gd, which is at its
7,448-line cap. And the park's first dark test read the `lights_on` shader global back with
`RenderingServer.global_shader_parameter_get`. That call is editor-only: in the game it prints an
error and returns null, so the show never started by itself.

## Decision
- Every fountain's jets are one opaque mesh per fountain, built with `fountain_jets.gd` and moved
  in `fountain_jets.gdshader`'s vertex stage (per-vertex foot, phase, kind, reach). The car, the
  horn and a show are uniforms written by the place. The Spire uses the same kit. A new fountain
  adds rows, not a shader.
- The player's horn reaches anything outside buses.gd through `Buses.HORN_GROUP`: nodes in the
  group get `honk(at)` after the buses' rate limit. Places joins it; main.gd gains no new handler.
- Game code knows the time of day from `time_of_day.gd` (through ctx "clock" or its owner), as
  ADR-0008 says. It never reads a shader global back.

## Consequences
- Two draw items for the whole park (jets and screen); the cloud bench showed 614 draw calls at
  the park before and after.
- A jet's motion is GPU-only: the CPU can't ask where a jet's top is (nothing needs it today).
- `fountain_jets.gd` is a city input (the bake reaches it through the Spire).

## Revisit when
A fountain needs per-jet physics or collisions (wading, the "Fountain beat" game), or a second
listener needs the horn before the buses' rate limit.

## History
- 2026-12-06: written with #1380.
