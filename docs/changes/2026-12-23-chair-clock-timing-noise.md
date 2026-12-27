## Backlog
- fixed: CI's `chair3dclock` step could go red on a busy machine (main, 23 Dec: v2 tick p99.9 1.541 ms over 1.5 ms) with the race code unchanged

## Evidence

The check timed 6000 ticks once, so its p99.9 was the 6th slowest wall-clock sample and a few
stalls of a shared machine decided it. It now runs the same deterministic race three times and
takes each tick's fastest time. The 1.5 ms budget is unchanged.

4-core cloud container, headless, `check_chair3d_clock.gd`, p99.9 of the worse of reference and v2:

| runs | before | after |
|---|---|---|
| quiet | 1.23 to 1.80 ms, 3 of 6 failed | 0.72 to 0.89 ms, 0 of 4 failed |
| with 4 busy loops | 0.83 to 8.75 ms, 5 of 6 failed | 0.73 to 1.16 ms, 0 of 6 failed |

A real slowdown still fails: a 2 ms busy wait added to every 500th tick in `race.gd` gave p99.9
2.51 ms (reference) and 2.55 ms (v2), both FAIL.
