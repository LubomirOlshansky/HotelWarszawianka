## Backlog
- fixed: a street racer cruising the town stayed on a closed race's shut streets and drove against the cars on it (closed_race.gd `_send_off`; check_rally.gd R5)
- found: a closed race's `stop_spot` is its next gate, so the braking help may brake for it (closed_race.gd; the rally has none)
- found: in a closed race seen from above the phone stays, so a rival's race can be taken on mid run (the rally hides it)
- found: from above, a fence on the viaduct's deck stays solid over the car while the bridge itself is seen through

## Evidence
- The rally stage on Karowa, for tests only: DEV, RALLY and RALLY CITY CAMERA, or the start in the street with "Races on the map" on.
- Research, plan and critique: docs/research/2026-12-25-rally-stage.md, docs/plans/2026-12-25-rally-stage.md. Owner used: an activity of the kit on closed_race.gd's frame.
- Cost of the stage's look behind the car, driven end to end in the real game, High, 1266x585 (median of the frames drawn): 217 draw calls (most 257) and 768k triangles with it, 187 (210) and 680k without; 222 (266) and 776k with the finer rally car. From above, with it: 157 (189) and 467k. Outside the run: one null test in car.gd and a look at the start four times a second.
- Break-it pass (race-tester, 25 Dec): a barrel counted after driving straight past it twice, no way back shown after a missed one, open ground behind the start, a house's card opened by a thumb, no price for leaning on the fence. All five fixed; the first is held by check_rally.gd R4.
- Not known: the frame rate on a phone.
