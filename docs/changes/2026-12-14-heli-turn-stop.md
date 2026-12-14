- The helicopter turns to where you push straight away, and when you let go it keeps the way it faces instead of turning on after its drift.

## Backlog
- fixed: F's build 21 test (14 Dec), "the heli doesn't turn at once when it starts flying; when I stop it keeps going and starts turning round". Measured: the body chased the velocity at 2.2/s, so it took ~1 s to face a 90° stick and still turned after the stick was let go. Now it faces the stick at heli.gd TURN_RATE 8/s (0.28 s to 10°) and holds its heading when let go. Guarded in check_heli_handling (body within 0.4 s, no turn after a let-go)
- kept on F's call (card, 14 Dec): the camera's swing behind the heading 0.6 s after a stop (80-115° over 2 s from a sideways or backwards flight); the option to hold the view after a release was offered and declined

## Decisions
- ADR-0026
