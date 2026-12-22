- Phones without a notch: the garage, QUESTS and the title screen keep a margin from the edge of the glass, and PICTURE and ACCESS in Settings show every row whole.
- The full map: roomier filter buttons, and "Hold the map to jump there" stands on a dark plate you can read.
- The minimap: a bigger car arrow, and quieter side streets so the main ones stand out.

## Backlog
- fixed: UI critique of 21 December: garage flush with both sides, QUESTS run off the foot, PHOTO and Left-handed cut in half on a 667 x 375 pt phone; filter words touching their pills' ends
- fixed: the NEXT line searched for the nearest job (about 10 ms) every 3 s while the car stood still; now once per stop (audit of PR 1850)

## Decisions
- none: margins stay with `screen_points.gd` (`menu_area`, `above_foot`); the critique's darker minimap ground was dropped, because it would lower the contrast of the streets and the amber route.
