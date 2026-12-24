# How the race rivals fight for places (F, 2026-12-24)

F: "work on the intelligence of these AI rivals too", then "the rivals' cars should look more interesting as well; I think
we will make this a series of races". So: rivals that race, each in their own car, on any course.

## 1. The question

- **Player problem:** from behind the car the race was a queue. The rivals drove one after another, in the order of the
  grid, and the last one waited for a slow player.
- **What was measured** (`check_closed_race.gd -- --bench`, Koszyki, 18 races before the change): not one change of the
  lead. Every street of that lap has one lane, and the drivers pass only by changing lanes.
- **Limits:** the traffic's own driver stays (it knows the streets, the crossings, the town's cars); one lap is about a
  minute; the A56's script time; the same drivers must work on a course that doesn't exist yet.

## 2. What others do

- **Game AI Pro, ch. 38** ([racing AI architecture](https://www.gameaipro.com/GameAIPro/GameAIPro_Chapter38_An_Architecture_Overview_for_AI_in_Racing_Games.pdf)):
  a pass is a window across the road, given up with a pause when it closes; a defender moves once and stops when the other
  is alongside; character is a handful of traits; a slow sine of form makes equal drivers change places.
- **Pure** ([Game Developer, 2009](https://gamedeveloper.com/design/the-pure-advantage-advanced-racing-game-ai)): players notice
  cars that speed up and slow down for them; the field is spread by skill instead, and help fades near the end.
- **CarX Street** ([WN Hub, 2026](https://wnhub.io/news/Generative_AI/item-53091)): their cars drove in a train too; the cure
  was to keep a chosen side and pay for switching, and to give the player's car more room.
- **GRID** ([Intel, 2019](https://game.info.intel.com/gaming-access/in-grid-some-of-your-best-teammates-might-hate-your-guts)):
  skill, aggression and defence as separate numbers per driver.

## 3. What a rival does now (`race_craft.gd`)

| What | What the player sees from behind |
| --- | --- |
| Treats the road at its real width, not as a lane | Two cars side by side in Koszykowa |
| Drives to the outside before a bend | The inside opens: that is the player's place to pass, and the other rivals' |
| Tucks in behind, gains up to 7 % in the tow, pulls out, holds that side, gives up if it closes | A car that comes up in the mirror and shows on one side |
| Covers the inside once per bend when somebody is on its tail, never into a car already beside it | The door shuts, but fairly |
| Makes more mistakes when followed closely, by its nerve | Pressing Iskra pays: she runs wide |
| Lets the car in front go first where a narrow street kinks | No knot in the narrow places |
| Drives round a car that stands, over the kerb if it must | Nobody parks behind a player who has stopped |
| Stops far enough behind it to steer out; in a narrow street the first in the queue goes, the rest wait in one file and follow | No knot behind a player who has stopped: they come round one after another |
| Pushes past slowly on the wider side when the car fills the street | A player across the road costs them time, not the race |

It never reads the player's controls, never rams, and doesn't speed up beyond the catch-up all our races have.

**Characters** (`game/data/race_cast.json`): eight drivers. A row is the night club's racer it is (name and basic skill),
what it does better or worse, its traits (`bold`, `guard`, `nerve`, `straight`) and its car.

| Driver | Car | How they race |
| --- | --- | --- |
| Iskra | yellow sports coupe | goes for every gap, cracks when followed |
| Kombi | beige estate | as wide as the street, lets nobody by |
| Kosa | purple coupe with a wing | brakes last, passes inside, sometimes too late |
| Szefowa | graphite limousine | no mistakes, waits for yours |
| Żaba | small green roadster | slow on the straights, gone in the bends |
| Bąbel | turquoise Maluch with a suitcase on the roof | fits where nobody else does |
| Darek | silver coupe | fair and fast |
| Lena | cream rear-engined coupe | the best of them |

## 4. A series of races

A new race needs a course in `closed_courses.json` with `field`: the ids of who races there, front of the grid first. Driving,
cars, map dots and names follow. The checks race every course in the file.

## 5. The pace against the player

The rivals no longer wait at half speed. A leader eases the further ahead it is, each by a different amount that drifts
with its form, so that a slow player sees them swap places in front instead of a gap. Bench, one lap of Koszyki, six draws:

| Test player | Before: rivals home | Now: rivals home, player | Places changed | A rival within 1 s |
| --- | --- | --- | --- | --- |
| average (73.5 s) | 61.7 to 81.0 s | 67.3 to 71.9 s, last by 1.6 s | 0 → 2.5 | 16 s of the lap |
| fast (50.2 s) | 59.7 to 67.3 s | 51.6 to 52.8 s, first by 1.4 s | 0 → 3.2 | 12 s |
| very fast (44.7 s) | 59.2 to 66.3 s | 47.1 to 48.8 s, first by 2.4 s | 0 → 3.2 | 7 s |

(Script cost of the new driving: about 0.08 ms a frame for four cars and 0.23 ms for eight, debug build on a cloud
machine.)

(The test players are the race bench's; before, they could not pass on this course either and never got to the line in the
bench. With seven rivals: 8 to 10 changes, the average player sixth of eight.)

Overlap of two rivals and time off the road are held by `check_closed_race` C5b.

## 6. Not in it

Contact as a tactic, teams, words between drivers in the race, learning from the player. The town's races (street rivals,
the night club) keep their own driving: they race through traffic, where lanes matter.
