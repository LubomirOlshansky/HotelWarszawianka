- The night meet’s drag dial shows when a shift is perfect, good or late. The result shows your launch and calls out a close finish. There’s one bottle per attempt from night two onward.

## Backlog

- fixed: NM15, NM16, NM17, NM23.

## Decisions

- none: Phase A uses the existing hold-to-rev, throttle and shift controls. The earliest SHORT now gives ×0.40 pull for 1.0 s, easing to full pull across 82–96% of the gauge. The same floor applies below yellow. PERFECT stays open for 120 ms.

## Evidence

Stock hatch, Cruise, 60 Hz car physics at all three display rates, and no-mistake Tadek. Every attended row uses a perfect launch. GOOD taps start at 0.22 s into the green timer and LATE taps at 0.50 s. Baseline `86b2c2f4a074` records frame boundaries. A5 interpolates the 402 m crossings. All times are seconds from green.

| Input | 30 Hz before → after | 60 Hz before → after | 120 Hz before → after |
| --- | ---: | ---: | ---: |
| Night 1 Tadek, sampled crossing | 13.400 → 13.396 | 13.400 → 13.396 | 13.400 → 13.396 |
| Four first-yellow taps | 13.200 → 13.654 | 13.217 → 13.708 | 13.233 → 13.727 |
| Four GOOD | 12.733 → 12.727 | 12.683 → 12.672 | 12.642 → 12.639 |
| Four PERFECT | 11.533 → 11.519 | 11.533 → 11.528 | 11.525 → 11.510 |
| Gas held, no shifts | 15.700 → 15.697 | 15.683 → 15.670 | 15.642 → 15.638 |
| Four LATE | 13.233 → 13.208 | 13.150 → 13.140 | 13.108 → 13.101 |
| Unattended | DNF → DNF | DNF → DNF | DNF → DNF |
| Night 4, four PERFECT and bottle into third | 10.367 → 10.352 | 10.367 → 10.363 | 10.358 → 10.346 |

After A5, first-yellow taps lose by 0.257–0.330 s. Four GOOD shifts win by 0.669–0.757 s, and four PERFECT shifts gain 1.129–1.208 s over GOOD. Night-four Tadek crosses at 10.695 s, 0.332–0.349 s behind the bottle run. Unattended attempts time out at about 19.4 s.

The full 60 Hz street-meet check covers ties on either side of zero and across two frames, launch grades on the result card, the spent bottle after the refill interval, and restoration of a running road bottle. The 30 and 120 Hz input checks, `check_handling`, `check_car_balance` and the real-car guard in `check_race_bench` also passed.
