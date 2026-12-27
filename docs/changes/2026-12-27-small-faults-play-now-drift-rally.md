- 2026-12-27 · Small fixes: the map offers the new rally to players who already finished the older missions, a passed drift qualifying is kept if you leave, and the techno party's lights hold still with Calm on.

## Backlog
- fixed: PLAY NOW ranked a rally never driven below finished missions (it keeps no count of jobs); its best times tell now
- fixed: the drift lost the way to the final when the player left at "Through!"; the track chooser left open lay over the next visit; the last visit's runs and best score counted in the next one
- fixed: PLAY NOW's START did nothing over a street rival's unanswered prompt, and could begin a race while an officer held the car
- fixed: the statistics missed PLAY NOW's first showing on a new map, and strips opened later
- fixed: QUESTS had no NOW row and no QUIT during the rally, a closed race and the boar round-up; the rally's flag kept its name in the old language
- fixed: the loudspeakers' police scene blinked and shook with Calm on
- found: a hard hit doesn't shake the view behind the car, because eyes.place writes the camera after crash_fx.shake_cam (main.gd)
- found: with the camera set to Fixed, the heading of a race from behind stays after the race (main.gd _ctx.lend_view, _cut_camera)
- found: an unanswered ŁUBER request makes START on Kebabulo's poster say "Not now" (stories.play_now, hud.cards_up)
- found: gamepad B in the stadium both brakes and leaves
- found: the borrowed toilet truck's place can be saved as the player's own car's (main.gd _remember_frame)

## Evidence
check_quest_book, check_drift_event, check_rally, check_speaker_lift and check_offer_pairs (with the baked city) fail on the old scripts and pass on the new ones.
