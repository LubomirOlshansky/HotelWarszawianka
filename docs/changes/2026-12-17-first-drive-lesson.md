- The first drive now teaches GAS, BRAKE and reversing with a clear card and a ring on the real pedal. It stays until you try the control or tap elsewhere.

## Backlog
- fixed: the first-drive control cue was barely visible and never taught that BRAKE also reverses.
- found: check_hud and check_first10 passed while hud.gd had parse errors (the checks only log SCRIPT ERROR); worth a guard that fails on parse errors.

## Roadmap
- none: part of the first-minutes work.

## Decisions
- none: uses the hud.coach family and first10.gd owners.

## Checks

check_hud, check_first10, check_ui_kit; the sequence and the phone-only risks are in the PR.
