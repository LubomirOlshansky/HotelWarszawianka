## Backlog
- found: every Android build since PR #1348 (rows 84-86) crashes about 10 s after launch on the Galaxy A56 and the Nothing Phone (a loader runs out of memory loading the landmark scripts); no Android build to Play until it is fixed (docs/builds/phone-check-2026-12-06.md)
- found: the iPhone 11 at Auto (High ×1) is down from 60 fps (loop G1b) to 34.7 on the bench and 25-49 standing; video memory 400-650 MB against ~336 then; needs a bisect over iPhone builds
- found: Rondo ONZ at night is the slowest spot on the iPhone 11 (25 fps, 1 % low 12.5, video 646 MB)
- found: the Varso car park (sector s_-4_1) holds ~40 MB more static memory than any other spot on the iPhone 11 (494 MB against 446-464) and the run's longest frame (112 ms)
- found: on the phone, a shots run with `--spots=NAME:X,Z,H;...` does not move the car (every spot prints `spot: 0.0, 330.0`)
