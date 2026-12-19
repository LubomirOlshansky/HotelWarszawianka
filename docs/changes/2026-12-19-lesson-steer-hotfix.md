- The steering step of the first-drive lesson now works without holding GAS, the screen is no longer greyed for it, and the early steps move on faster.

## Backlog

- fixed: build 21 STEER only counted a swipe while the car was driving above 3 m/s with GAS held, so a stopped car ignored the swipe; the step also dimmed the whole screen, which looked disabled; it now greys nothing and says where to swipe. Key and pad cues no longer say to hold W or RT.
- fixed: GAS and STEER confirmations were 1.2 s each, which felt slow; holds are now 0.5 / 0.7 / 0.9 / 1.1 s for GAS / STEER / BRAKE / REVERSE.
- checked: an open lesson at the kebab stand is paused by the pickup instruction, returns on the same step, stays hidden during the order and ends with the first win (guard in check_first10).

## Decisions

- none: lesson-internal behaviour; the architecture doc row is updated.
