- The race back to Kemal's now says where to go in words that fit on a phone ("To the church", then "To Kemal's!"); the full route and the chat lines come once as short messages.
- Finishing the first story chapter now says HELICOPTER UNLOCKED, and the start of Bartek's tow no longer tells you to go to the helicopter you are already flying.
- Near a delivery door the mission line and the tip now use the same words: "Stop in the ring", then "Brake in the ring".

## Backlog
- fixed: onboarding pass 19 Dec (real-game walk of the first ten minutes on the prebuilt city): race mission line cut to "2/2  The church on…", chat lines in the mission line; HELI unlock silent on CO DALEJ; "Do śmigłowca!" after LECĘ! had already lifted the player; three door instructions in 4 s ("Stop in the ring", "Pull up inside the r…", "Stop at the door") against the coach's "Brake in the ring"
- found: the guided first order cools like any other, so a learner's first win often shows ★★☆ or ★☆☆ (question to F, 19 Dec)
- found: after Kebabulo is turned down, ŁUBER ride offers come by themselves (~3 and ~5 min) and his re-ring replaces the offer card being read
- found: PLAY 2/7 sets 14:00, lifts the player and pays First steps "Fly the helicopter +50 zł" in the same moment, four messages at once
- found: race place badge "2/2" next to the first waypoint reads like "step 2 of 2" (Lang.place_badge, all races)

## Roadmap
- none: first-ten-minutes polish, no checklist line.

## Decisions
- none: words and a pure helper in the owners (tajny_klient.gd race lines and CO DALEJ, ev_tow.gd start, jobs.gd/rides.gd door cues); no state, save key or ordering change.
