# ADR-0044: The helicopter steers by heading

- Status: accepted
- Date: 2026-12-20
- PRs: #1731 (on #1729)
- Area: gameplay
- Owner: game/scripts/main.gd (`_read_heli_input`), game/scripts/heli.gd, game/scripts/follow_camera.gd (`follow_heli`)
- Guards: game/tools/check_heli_handling.gd, game/tools/check_heli_view.gd, game/tools/check_ev_tow.gd

## Context

In F's 2026-12-20 playtest, pushing to the side kept the helicopter flying across the screen in a fixed direction. F wanted sustained turning and the camera to come round behind it, as in the car's Classic steering.

## Decision

Horizontal input commands up to 80°/s of yaw with a 0.15 s easing time constant. Centring the horizontal axis holds the current heading. Vertical input sets forward speed along that heading, or brakes to 0.5 m/s forward before engaging reverse at up to 10 m/s. The flight camera uses Classic's `turn_towards` and `TURN_GAIN` at every flight speed, including hover. It uses the helicopter's yaw rate to keep up and can catch up at 100°/s.

## Consequences

Player steering is independent of camera yaw, so the camera can follow through a held turn. Autopilot, demo flight and `--heli-stick=X,Z` still issue world-space course commands. The roof lift and horizontal speed easing from ADR-0026 still apply.

## Revisit when

Phone or gamepad playtests show that turning or reversing makes landing on rings harder.

## History

- 2026-12-20: supersedes ADR-0026 after F's playtest.
