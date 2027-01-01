- Close the game in the middle of a story mission and it now goes on about 2 seconds after you are back, not after 15 to 40. Until then the corner says the chapter is in progress instead of asking you to call your friend.

## Backlog
- fixed: a mission cut short by a closed app waited for the pause between friends' calls, and the corner said "Call Kebabulo" or "Unavailable to call right now" meanwhile (acceptance play, 1 January)

## Evidence
- Owner: `activities.gd` `may_start`. A pending resume asks the gate for the player's own starts (no loading, chase, card, ride or other mission), not the one for offers. The EV tow keeps its own gate.
- `story_quests.gd` `phone_story` says that the chapter `resumes`; `phone_rules.gd` `next_step` words it for the corner, the pause screen and the map.
- In the real game, Kebabulo's mission cut mid-way: back after 2.0 s, before 17.0 s.
- Guards: `check_activity.gd` (the gate, and an offer that still waits), `check_phone_hub.gd` (the words).
