- Nobody gets lost on the first delivery: stand still or drive the wrong way and the game shows the way back, then the customer walks over to your road.
- The first steering tip comes up well before the turn.
- Say LATER to Kebabulo and there is something to do at once: a quick race or a short kebab run nearby.
- When Kebabulo rings again he has something new to say.

## Backlog
- fixed: LATER to Kebabulo's call led nowhere: only the checks called `first10.gd` `later_choice`, the game never did

## Evidence
- `first_drop` now carries `door_m` and `helps`, `session_end` carries `first_m` when the player left during the first delivery, and `guide_beat` has `first_lost` and `later` (docs/STATS.md)
