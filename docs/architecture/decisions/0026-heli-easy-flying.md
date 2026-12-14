# ADR-0026: The helicopter lifts itself over roofs ahead, brakes harder than it speeds up, and its camera waits under a held stick

- Status: proposed (lands with #1432)
- Date: 2026-12-07
- PRs: #1432, #1613
- Area: gameplay
- Owner: game/scripts/heli.gd (`_lift_step`, `_lift_slow`, `_ease_rate`), game/scripts/follow_camera.gd (`heli_yaw`)
- Guards: game/tools/check_heli_handling.gd (verify step `helihandling`; with `auto_lift` off a tower still stops it), game/tools/check_heli_switch.gd, game/tools/check_landmarks.gd (flies with `auto_lift` off: a guard probing roof solidity is not lifted by the feature it probes)

## Context
Players said the helicopter was hard to fly (F, 2026-12-07). Three causes in the code: the cruise
height (45 m) is under every tower in the centre and a roof taller than the skids stopped it dead
until the player found the climb pad on the second thumb (Autopilot PT-70 met it with a car on the
sling); one ease rate (1.3/s) for speeding up, braking and turning, so it slid 26 m past every
pad; and the camera turned under a held stick while the held way kept its old world direction, so
the way flown drifted away from the thumb and each 20° correction re-read the turned screen (a
spiral after its own camera). An Astra critique of the plan found the third.

## Decision
- The lift: every 0.1 s heli.gd reads the roof grid along its velocity and the stick, from under it
  to 4.5 s ahead (at most 150 m), 2 m wider than the fuselage. The tallest top plus 8 m (plus 12 m
  for a car on the sling) is a floor the height may not go under, held 1 s after the last tall
  read. It climbs up to 26 m/s for a lift and slows (never under 20 % of top speed) when even that
  can't clear in time. The player's own height (`alt_target`) is kept apart from the lift, so past
  the tower it comes back down. Off while landing, under 8 m/s, and, while the player sinks on
  purpose, for roofs below the skids. A push into a wall the read missed lifts over that wall.
- Speeding up eases at 1.6/s, everything else (braking, a smaller stick, turning, letting go) at 3.2/s.
- The helicopter's camera goes through `FollowCamera.heli_yaw`: it waits while the stick is held
  (flown ahead it comes round, below), never through a `waits=false` call. Since 2026-12-14 it also
  stays put after a release (History); it no longer eases round 0.6 s after one.

## Consequences
- Roof-grid reads only, about 25 nine-sample reads every 0.1 s while moving; no physics queries.
- A rescue or quest roof next to a taller one is still reachable slowly or by sinking; a fast pass
  next to a tower may lift it more than a player expects.
- Autopilot's helicopter (main.gd `_autopilot`) climbs on `blocked`; it now rarely gets blocked.

## Revisit when
Phone players still miss pads (then: a landing assist, one-thumb height), or a quest needs a fast
low pass between towers.

## History
- 2026-12-07: written with #1432.
- 2026-12-10 (build 20, B20-14): a hold counts only past the stick's dead zone (a resting thumb held
  the camera the whole flight), and a hold within 60° of the screen's top (flying ahead) lets the
  camera come round behind a turn at a gentle 0.8/s (`FollowCamera.aims_ahead`); the held way keeps its
  world direction, so the turn ends there. A sideways or backwards hold still waits (the spiral).
  Top speed 35 → 50 m/s with EASE_BRAKE 3.6 and LOAD_SLOW 0.45; the stop check is in seconds of top speed.
- 2026-12-14 (#1613, F's build 21 test: "when I stop it keeps going, starts turning round"): the
  release swing is gone. 0.6 s after a stop the camera turned 80-115° behind the heading by itself,
  which read as the helicopter still turning; now `heli_yaw` holds the view after a release (it turns
  only while flown ahead). The body faces the stick at heli.gd TURN_RATE 8/s (was the velocity at
  2.2/s, ~1 s to face a 90° stick) and keeps its heading when let go. check_heli_handling guards both.
