- The helicopter rescue rows in QUESTS wait until HELI is unlocked, so a new player is no longer sent to a roof they cannot reach.
- Bartek's tow now hands you on to DESKA even while you are still flying.
- Closing the game while Janusz rolls up no longer loses her race offer, and PÓŹNIEJ on a chapter call keeps its full minute after a restart.
- Old Town: the ice rink's way in is open again (no invisible wall) and its boards and the skate hire stop a car; the Powiśle club's glass annex stops a car; trams stop for a car standing across the rails.
- A rival win counts as the first win for the guide, and a drag rematch win is recorded.

## Backlog
- fixed: code review 13 Dec, S1 rescue offered before HELI unlock (missions.heli_open); S2 first-win guide ignored a rival win, Janusz offer lost on restart, PÓŹNIEJ delay not saved, wrapped meet greeting lost its offer events, hidden roadside offer took M, drag rematch not banked, tow handoff blocked while flying
- found: still open from the review (S2): CO DALEJ closed before the chapter_done event (tajny_klient), rival loss not tracked when the app closes on the result card; platform and tools S2s in /mnt/project-files/code-review/log.md

## Roadmap
- ticked: none
