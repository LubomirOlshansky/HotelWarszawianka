- Testers can try four small driving changes in DEV → "Driving feel": a steering slider whose centre stays put, a wheel that straightens quicker when you let go, softer arrow taps with quicker reversals, and a camera that shows more road ahead when you speed up (one at a time or all together; this session only).

## Backlog
- found (Astra 6.3 controls pass, 2026-12-13): the slider's floating centre moves past 42 pt, so 60 pt out and back left "straight" steering ~27 % the other way; the faster unwind only ran through the centre, never on a plain release; arrows restart their 300 ms ramp on every reversal; the look-ahead grows at 0.035 of the view a second, so a launch outruns it (2.3/3.9/6.2 m at 50/70/90 km/h vs 3.9/6.7/7.9 m at 0.065). Each now has a DEV step to try (feel_tune.gd TRIAL); the one F's phone route keeps becomes the game's in the next PR
- measured: a half-lock turn let go at 50 km/h still turns 1.7° (Cruise), 1.1° with the trial's release; at 20 km/h 3.9° → 2.5° (check_handling)

## Roadmap
- added: "Driving feel: promote the controls trial's winners (centre, release, arrows, look-ahead) after F's phone route"
