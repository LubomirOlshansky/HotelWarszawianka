# Rally stage on Karowa: how rally games do it, and which view

F, 2026-12-25: a playable Rajd Barbórka on ulica Karowa, seen from behind the car like our closed race; you are lent a
rally car, it drives like rally, and it starts from a place on the map. And: compare rally games seen from above with
those seen from behind, say which plays better here, and try both.

## Question

- The player should feel a rally stage in about a minute and a half on a phone, with no lesson.
- We have: the closed race (`closed_race.gd`), which shuts streets, lends a camera behind the car and starts from a
  spot on the map. We lack: a run against the clock, sliding, a barrel to go round, a co-driver.
- Limits: steering, gas and brake under two thumbs, short sessions, 60 fps, one street.
- To decide: the view, the handling, how a donut is judged, what tells the player about the next bend.

## What others do

**From above.** *art of rally* zooms out so that "being able to see everything" is the core of the game and pace notes
are not needed [1]. *Rush Rally Origins* went from the camera behind the car to one from above; when its tilt hides what is ahead
it shows bend signs and the co-driver speaks; its stages are short bursts, a tap of the brake steps the tail out [2].
High cameras are also cheap to draw, and steering feels turned round when the car comes at you under a fixed one [3].

**From behind.** *Rush Rally 3* (phones) gives several cameras, and in its career coloured arrows for the way and how
hard to turn in place of a voice [4]. *#DRIVE Rally* has the camera behind the car, a talkative co-driver and handbrake slides
that are fun; the reviewer's complaint is that nothing ever threatens a run [5]. A fan's camera behind the car in *art of rally*
made it feel faster and more exciting, but the missing pace notes were then the main problem [1].

**Donuts.** *DiRT 3*'s gymkhana was fun once tricks came one at a time and could be chained; hard timed fails and restarts were
what frustrated [6]. *Sega Rally*'s makers put being playable at once before realism [7].

**The real stage.** Karowa is 2.1 km: up the climb and the loop, round a barrel, back down; spectators stand on both sides, crews
play to them as much as to the clock; in the snow of December 2026 the winner needed 3:18 [8].

## What worked and what failed

- Works: a slide that starts by itself and is easy to hold; a sign before the bend; short stages; a time to beat at once.
- Fails: a view without a sign for what it hides; a trick that ends the run when missed; grip so kind that nothing is at stake.

## The two views on this street

| | From behind | From above |
| --- | --- | --- |
| The climb, walls and crowd on both sides | fast, the walls rush past | small and flat |
| The loop under and over the viaduct | you drive under it and then over it | the deck hides the car once each way |
| The donut round a barrel | the picture swings, the barrel leaves it | clear: car, barrel, ring |
| The next bend | hidden by the wall: needs a sign | half of it seen |
| Steering on the way back down | always the same way round | our camera turns with the car, so no trouble |
| Cost on the phone | more drawn (the horizon) | the city's ordinary cost |

## What fits us

1. **Our race with a rally car.** A day. Cheap, but not rally: no slide, no barrel.
2. **A stage against the clock: slide model, two barrels, fans, pace notes, both views.** Two to three days. The risk is the
   feel of the slide and the camera in the donut.
3. **A rally mode with several stages and crews.** Two weeks or more, before we know that one stage is fun.

## Recommendation

Option 2. **The view from behind is the first one**: this street is walls, a climb and a viaduct, its weak spot is the donut, and that
can be mended (the camera looks across the ring and stops following the nose). **From above stays one button away** on the
offer and on the result, with its own best time, because the barrel is easier there. This is a judgement from the street's shape and
other games; what F prefers after driving both decides.

## Round 2: how others keep a slide friendly

Asked for by F on 26 December: interesting in moderation, not hardcore, clear rules. Read and watched for the second version.

- *#DRIVE Rally*: slides are easy to start and to catch, and that is what players like; what they miss is something at stake [5].
  So our slide stays kind, and the medals got harder instead: gold 1:14, silver 1:35, bronze 2:00.
- *Rush Rally Origins*: bends are shown by signs, a tap of the brake steps the tail out, a mistake costs seconds and not the run [9].
  So a touched barrel costs time, a missed one shows the way back, and the sign says BRAKE while there is still room for it.
- *Drift King*'s maker: a slide feels right when the car keeps turning with the wheel but its way lags behind, with grip coming
  back smoothly rather than at once [10]. This is what `rally_drive.gd` does; its numbers did not change.
- *Need for Speed Heat*'s makers: entering, holding and leaving a slide are three separate things to tune, and leaving it must not
  throw the car the other way [11].
- Clips of the real Karowa: concrete blocks with a few cloths, steel rails before the people, plain striped drums, marshals in
  orange, hardly any flags, thick white smoke at the barrel. The dressing follows them.

The computer driver, at four levels of grip, needed 1:10 to 1:24; that is where the medal times come from.

## Sources

1. jalopnik.com/how-a-small-change-in-camera-angle-completely-transform-1849152549 (press, 2022).
2. traxion.gg, Rush Rally Origins review; pocketgamer.com/games/087891 (press and players).
3. traxion.gg/heres-why-are-so-many-rally-games-going-top-down (press).
4. pocketgamer.com/rush-rally-3, review (press).
5. traxion.gg/drive-rally-review-a-casual-arcade-style-rally-game-that-lacks-depth (press).
6. news.softpedia.com, DiRT 3 gymkhana diary (one player).
7. creativebloq.com, the making of Sega Rally (interview with its makers).
8. barborka.pl/program-rajdu (organiser), v10.pl and radio-dtr.live (reports).
9. nintendolife.com/reviews/switch-eshop/rush_rally_origins (press).
10. mellowarpeggiation.itch.io/drift-king/devlog/576431/drift-mechanics-deep-dive (its maker).
11. ea.com/games/need-for-speed/need-for-speed-heat/news/under-the-hood-the-handling-model (its makers).
