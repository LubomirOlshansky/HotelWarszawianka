- The helicopter turns to where you push straight away, and when you let go it stops cleanly: it keeps its heading and the view no longer swings round by itself.

## Backlog
- fixed: F's build 21 test (14 Dec), "the heli doesn't turn at once when it starts flying; when I stop it keeps going and starts turning round". Measured: the body chased the velocity at 2.2/s, so it took ~1 s to face a 90° stick (and still turned after the stick was let go); and 0.6 s after a stop the camera swung behind the heading, 80-115° over 2 s, which read as the helicopter turning. Now the body faces the stick at heli.gd TURN_RATE 8/s (0.28 s to 10°) and holds its heading when let go; the camera (follow_camera.gd `heli_yaw`) stays put after a release and turns only while flown ahead (ADR-0026's held-still rule kept). Guarded in check_heli_handling (body within 0.4 s, no turn after a let-go, no camera swing after a release)

## Decisions
- ADR-0026
