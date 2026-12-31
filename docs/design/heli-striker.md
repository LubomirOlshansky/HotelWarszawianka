# The late striker

F, 2026-12-23: "take a footballer from some club, The View maybe, and land him at the stadium where the match
is about to start", with a time limit, short words and a clear place in the menus. Built on the shared rope
(docs/design/heli-carry.md). As built:

## The player's side

1. **Where it lives.** QUESTS, the HELIKOPTER group, first row (quest_book.gd HELI_LINES), once the helicopter is
   open. Halina, LEGUMINA's manager, phones the first time; later it is started from the row.
2. **The ask**, two lines: the match is about to start and Oskar Spalony (an invented name: "offside") is on a sofa
   at THE WJU, the club on Spektrum Tower's roof, the game's parody of The View. Once the player takes the
   call or accepts from QUESTS, `oskar_intro` shows Halina turning toward the empty station in the warm-up
   line, then the stadium clock. Oskar raises his watch into view, pats the sofa twice and points down at it.
   A thought bubble shows the sofa slung under the helicopter. Take-off and the go hint follow the film,
   even when tapped through. Resuming a cut-short job takes off straight away.
3. **Pickup.** Hover over the deck. The helicopter already stays 8 m over a roof by itself, inside the rope's
   reach, so nothing but the stick is needed. Up there a party is on: about fifty guests dance before the DJ's
   booth and talk with drinks round the lounge, under coloured lamps; after dark with coloured light and beams.
   When the sofa hooks on, `oskar_pickup` shows the helicopter arriving, the latch snapping shut and Oskar
   jolting mid-sip. The film ends on the roof. The rope lifts the sofa in gameplay while the dancers wave it off.
4. **The clock** starts at the hook: 2:30 to the kick-off. A straight flight takes about 2:06, so one mistake is
   allowed. The clock holds at 2:30 during the pickup film and resumes with the live lift. It counts the
   whole departure. Past zero the match has begun without him and the clock shows its minute.
   **An optional stop.** Once clear of the club and back from the pickup film, Oskar asks “Jeszcze tylko po
   jedno?” in a side card while the helicopter keeps flying. “Na stadion” and ten seconds without an
   answer both keep the stadium route. “Dobra” marks THE TAPCZAN, the craft pub's parody on
   Sienkiewicza 4. The marked point adds about 122 m to the straight route. Hover in its ring at
   cruise height or higher for about a second. A crate comes up a separate line to the side of the
   sofa in 1.5 seconds. “Bezalkoholowe. Mamy mecz.” The stadium becomes the only target again.
   Fly past the pub towards the stadium to skip the stop. The brief toast confirms the route.
5. **The stadium.** From 900 m the stands of Stadion Leguminy fill (about a thousand fans doing the wave), the two teams
   warm up (or play, if he is late), and near it the camera tilts to 52° so the pitch is not behind the roof.
   At the entrance off Łazienkowska, under the way in from the city, two police vans and a patrol car stand with
   their lights going, with eight officers, barriers and cones (F: "as always at a match").
6. **The end.** The rope lets the sofa down in the middle; Oskar gets up (swaying after a wild flight), runs to the
   ball and scores. In the starting eleven 320 zł, off the bench (up to a minute late) 270, in the last minutes
   220; +60 for a smooth flight; 30 respect. Three stars: delivered, by the kick-off, smooth. Nothing fails.
7. **The pixel films** (`tools/pixel_scenes/oskar.py`) share one set of shots of the sofa arriving, Oskar's run,
   his goal and the stand's reaction. The recorded delivery entry selects the reel. A tap skips any film.
   After the ending reel the pitch starts at the cheering. On a replay, on autopilot or without a screen,
   Oskar plays the goal on the pitch. Halina wears the same ponytail, sideline jacket and whistle in the
   warm-up, dugout and endings.

| Entry | Reel | What the film shows |
| --- | --- | --- |
| STARTS | `oskar_goal` | 1′ on the board and a nod from Halina |
| BENCH | `oskar_goal_bench` | 60′, Halina waves Oskar on from the dugout, then lowers her hand in relief after the goal |
| STOPPAGE | `oskar_goal_stoppage` | 90+3′, Halina throws both hands up and flags go up across the stand |

## The words

One line at the lift, one over the Palace, one at the stadium, one on a wild swing, the whistle and the last minutes
from Halina. Oskar has one question and one delivery line for the optional stop. check_striker_lift.gd holds the lengths.

## Where it plugs in

- `club_party.gd` and `match_police.gd`: the party and the police, each only on a run.
- `striker_lift.gd`, an activity of the kit; `striker.gd`, Oskar and the sofa; `stadium_match.gd`, the match.
- `striker_beer.gd` owns the temporary detour. It projects the pub's coordinates from the map origin,
  searches the street centreline, and checks the city's roof and crown grids and rail corridors.
  The one offer waits for a free card slot, at least 45 seconds to kick-off, and a position still
  farther from the stadium than the pub is. Autopilot and a missing clearance point skip the offer.
  The activity's target owns the map pin and ring. The shared sling continues to carry the sofa and
  handles set-down on the pitch. The handover uses the ordinary match clock and has no separate payout.
  The headless flight check earns three stars with 6.53 s left at set-down. A resumed run starts at
  the club pickup with a fresh offer.
- `activity.gd tilt()`, asked through `activities.gd tilted()` by main.gd `_view_pitch`: a mission may ask the camera to look
  further down over a place that hides its own ground. It never looks up from the player's angle.
- `pacing.json` "striker_lift", `dialogue.json` "striker_lift", "striker_lift_halina", "striker_lift_oskar", wallet job
  `striker_lift`, flags `--striker=call|fly|carry|beer|pitch|late|hold|dark|gate|film|0`, `--striker-log`.
  `--striker=beer` starts hooked on just past the club.
- Everybody is drawn 1.8 times life: at life size a footballer is a dot from the helicopter.
