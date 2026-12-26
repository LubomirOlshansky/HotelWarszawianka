## Backlog
- fixed: the asphalt was drawn over the lower part of the wheels in the view from behind the car (ground.gdshader, eye_view.gd)
- fixed: in a prebuilt city the races' and the night meet's paint got another ground material than the city's (main.gd `_ctx.ground_mat`; guard in check_offer_pairs.gd)
- fixed: a slow phone could miss the touch of a rally barrel between two frames; best times were lost when the player went home (check_rally.gd)
- fixed: tyre marks were steps instead of curves, and dashes when the brake flickered (skids.gd)
- fixed: a car could get in among the people by the blue barrel, through them or round the rail's end: the rail turns back past the last row and the people are solid (check_rally.gd R4)
- fixed: from the blue barrel one could drive down the stairs or away up Karowa: blocks close both (rally_stages.json `bars`)
- found: in both passages under the Karowa viaduct the drawn ground rises up to 0.8 m through the right side of the road (at -320,-901 and -300,-910); two more strips in CORRIDORS of tools/karowa_road.py would level it, with the next map batch
- found: a closed race's `stop_spot` is still its next gate, so the braking help may brake for it (closed_race.gd)
- found: black tyre marks on grass (skids.gd draws the same mark on every ground)
- found: the pause card says "finish what's on first" during a rally's countdown and right after its finish

## Evidence
- The rally on Karowa, second round; still behind DEV. It opens to all players in a later change, after a speed test on the A56 (F, 26 December).
- Looks: concrete barriers in one chain that follows the ground, steel rails before the people, a handful of flags, real parked and crew cars, a new arch, big screen, tow truck, crew tent, kebab stall, drums, marshals, five funny fans, white smoke of solid puffs (High and up). Models by Codex Sol (gpt-6.2-sol) as code and data of ours, no outside files.
- Rules: BRAKE on the sign before a barrel, how many circles in the sign, the medal in reach and its time on the panel, gold 1:14, silver 1:35, bronze 2:00 (a clean, careful run of 1:34.7 was only bronze), "TOO EARLY! FINISH THE CIRCLE" when one leaves after a good part of it, slides count on the way down too.
- Owners used: closed_race.gd's frame, closed_course_scene.gd, show_cars.gd, skids.gd. New: rally_props.gd, tyre_smoke.gd.
- Computer driver, whole stage in the real game, prebuilt city, 1266x585, High, median of the frames drawn (most): from behind 222 calls (266) and 776k triangles before, 218 (260) and 763k now; from above 157 (189) and 467k before, 153 (186) and 471k now; at Low from behind 129 (155) and 378k now. Totals 1:09.3 in both views, seven slides, no reset.
- Each picture of the old run was gone through object by object: 26 pictures, 131 objects. Then an art director (agent, Opus) went through every new picture and a race tester (agent, Sonnet) tried to break the run; their findings are in.
- Not known: the frame rate on a phone.
