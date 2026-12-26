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

It never reads the player's controls, never rams, and doesn't speed up beyond 1.12 times when it is over 2 s behind the player. It leans in bends, dives on the
brakes (`race_body.gd`) blinks its lights when the player runs into it and stays on the gas.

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

One grade for the whole field (`race_grade.gd`, 2026-12-26; docs/plans/2026-12-26-race-rivals-smarter.md). Before, a leader eased the further ahead of the player it was, down to
half its pace on an empty straight, and one behind was up to 1.6 times faster than its car: F called the rivals "kind of dumb". Now the field drives one steady share of its pace that
suits this player, in the bends and on the brakes as on the straights. Bench, three rivals, two to three draws:

| Test player | Before: rivals home | Now: rivals home, player's place |
| --- | --- | --- |
| Koszyki, average (73.6 s) | 67.5, 70, 72 s: last | 71, 74, 76 s: second |
| Koszyki, very fast (44.6 s) | 47, 48, 49 s, boosted 1.6 times: first | 47, 49, 50 s, 1.16 of their pace and 1.12 of catch-up at most: first |
| Palace loop, average (251 s) | 247, 249, 251 s: third | 252.5, 254, 256 s: first |
| Palace loop, very fast (160 s) | 161, 164, 166 s, 44 m/s in 30 m/s cars | 164, 166, 170 s: first |

Overlap of two rivals and time off the road are held by `check_closed_race` C5b.

## 6. Not in it

Contact as a tactic, teams, words between drivers in the race, learning from the player. The town's races (street rivals,
the night club) keep their own driving: they race through traffic, where lanes matter.
