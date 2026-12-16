- After Kemal's counter opens by itself on the first kebab run, the car no longer keeps driving with GAS held, and the stop assist no longer brakes you towards the finish during Kebabulo's race.

## Backlog
- fixed: Astra hunt 14 Dec B01 (kebab stand hold_world did not release the HUD's held GAS) and B02 (Tajny's stop_spot returned the race target, so the stop assist braked the race). Guards: check_kebab_stand, check_kebabulo_race (both fail on the old code).
- found: B04 (assist holds the car within 10 m but the Tajny arrival needs 9 m) stays open as S3.

## Roadmap
- ticked: none
