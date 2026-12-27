# Plan: the National Stadium drift game, rebuilt from scratch (2026-12-26)

## The ask
F, 2026-12-26, with a link to the browser game Drift Fun: "this is how I want the drift at the National Stadium to feel" and
"so remake the game from scratch". Read as: the drift game inside the stadium (Bokiem na Narodowym), not the city's driving.
We take the feel. Code, cars, art and sounds are our own.

**The player gets** a car they really drive: they throw it sideways, hold it, swing it over, catch it or lose it.
**Why today's game can't be tuned into that:** `drift_model.gd` moves the car along a painted line (`state.s`); the thumb only grows
or shrinks an angle. There is no steering and no way off the line.

## Measured on the reference (a rear-drive car, "a little" help, empty pad, its own test clock, 26 Dec)
| What the driver does at ~65 km/h, gas down | What the car does |
|---|---|
| Steers left 0.5 s | nose starts at 0.4 s, 23 deg at 1.0 s, straight by itself at 2.2 s; speed 83, 75, 87 |
| Keeps left held | 11, 28, 46, 60, 70, 85 deg over 2.7 s; speed 75 to 43; then it stops sideways |
| Left, then right | -23 to +29 deg in 1.2 s with no loss of speed |
| Lifts the gas in the slide | straight in 0.9 s |
| Turns with no gas | a lazy slide of up to 19 deg, stops in 3 s |
| Handbrake 0.4 s + left | 33 deg at once, then 50 to 75 |
The front wheels countersteer by themselves (they follow the direction of travel), the gas is trimmed to about 0.75 in a slide.
The camera sits high behind the car and follows where the car TRAVELS, so the slide is seen from the side. Big numbers: the angle,
the speed. Points come from angle and speed with a multiplier; a contact takes points.

## Our car (`drift_body.gd`, new, pure)
A flat four-force body: front and rear tyre curves with a peak, a rear wheel that spins, weight shift, two helps (countersteer, gas trim).
Fitted to the table: within about 5 deg and 5 km/h on average for the seven manoeuvres (check_drift_free F keeps them as ranges).

## The player's minute
1. Darek's call and the gate as today. Inside: the camera drops behind the car, the bowl around it, crowd, floodlights.
2. Left thumb steers (slide it left or right), right thumb: GAZ (big), RĘCZNY and HAM. Keyboard: arrows/WASD and Space.
3. Warm-up (part 2): Lena's tips say one thing at a time: gas, steer, hold it, swing it over.
4. Drift = points now. The multiplier climbs while the slide lasts; the pile is kept if you straighten for under 1 s between slides
   (a linked transition), banks when you drive straight, and is lost on a spin; a wall costs half.
5. Run: from the start line round the figure eight and over the finish, then the card. ZONA boards and KLIP cones pay extra.
6. Final (part 2): two runs with Hrabia, in the same car physics. BLISKO pays him or you as before.
Leaving, failing, rematch, prize and saves: as today (`drift_event.gd`).

## Kept / new
- Kept: the stadium (drift_venue, drift_paddock), the line's geometry (drift_line), the quest's shell, call, prize, saved keys.
- New: body, controls, camera, scoring, driver, HUD, checks. Deleted in part 2: drift_model.gd, the wedge, the kick boxes, tap-tap.
- Camera: behind the car in here only (a closed venue, as F's 23 Dec pick "race view in races"). The city's view stays as it is.

## Parts
Two pull requests, so that F can feel the car before the quest is moved onto it.
1. **The car and a run** (about 1 agent-day): body, controls, camera, points, walls, knockable boards, a test driver, checks.
   Open from the DEV page (BOKIEM) and `--drift=free`. The quest and its practice stay on the old game.
2. **The quest on it** (built the same day, before F had driven part 1): warm-up tips, qualifying numbers, the final with Hrabia,
   Lena's lines; then the old model, its input and its checks are deleted. Hrabia drives a recorded run of the same car, not a live one:
   a live bot that has to react to the player was the critique's main risk.
Not in build 24 (cut today 10:00).

## Guards
Part 1: `check_drift_free` (feel, determinism, walls, points that blind thumbs can't earn, thumbs, a visit that gives everything back)
and `drift-free-run` in the whole game. Part 2: `check_drift_event` moves to the new car.
Budget: the stadium's own draws stay under today's gate (20 main, 8 shadow).

## Only the phone can show
The steering thumb's range, and the frame rate with the bowl seen from inside (more of it on screen than from above).
