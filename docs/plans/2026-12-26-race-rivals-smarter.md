# Rivals that race instead of waiting (F, 2026-12-26)

F: "and the rivals' AI feels kind of dumb". No race named. Read as the closed races (Koszyki, Palace loop): the Karowa rally F drove
that day has no rivals, and F won Koszyki twice that afternoon, in 47.4 and 47.3 s, 1.5 s before the next car. The town's races (`rivals.gd`, the night club) keep their driving here.

## 1. What is wrong (measured, 24 headless races, 3 rivals, 3 draws each)

| Test player | Koszyki, player | rivals home | rivals' own time, nobody to wait for | What they do |
| --- | --- | --- | --- | --- |
| slow | over 160 s | 76, 88, 102 s | 50, 52, 54 s | under 70 % of their pace for 91 % of the race |
| average | 73.6 s | 67.5, 70, 72 s | the same | under 90 % for 85 % of it, under 70 % for half of it |
| very fast | 44.6 s | 47, 48, 49 s | the same | up to 1.6 times their pace; 44 m/s on the Palace loop in cars that do 30 |

1. **They wait, and you see it.** On Koszyki's last straight, nobody near, the leader slowed from 21 to 15 m/s because the player was behind. The skill of a
   driver decides almost nothing: the field comes home round the player whatever the player does.
2. **They are pulled along on a rope** when the player is quick: 60 % over the car's top speed, then they stop gaining at the player's tail.
3. **A touch stops a car dead.** `traffic.gd` halves the speed every frame while a gap is under 0.2 m: 9 to 1.7 m/s in 0.3 s with a free road ahead, 3 s lost.
4. **They turn on the spot** at the Palace loop's corner at 880 m and after a stop: up to 30 rad/s, the nose 60 to 120 degrees off the way driven.
5. **The body never moves**: no roll in a bend, no dive on the brakes. From behind, that is the thing one looks at. (Read in `closed_race.gd`: only the wobble of a mistake.)
6. **They don't mind being hit.** They coast for up to 2.5 s and go on as if nothing had happened.

## 2. What others do

- *Pure* ([Game Developer](https://gamedeveloper.com/design/the-pure-advantage-advanced-racing-game-ai)): dropped the rope because players spot it; rivals get a target place
  round the player that changes over the race, by skill inside fixed bounds, and the help fades out over the last fifth.
- *CarX Street* ([WN Hub](https://wnhub.io/news/Generative_AI/item-53091)): leaders wait less for a slow player; decisions are kept instead of re-made; room round the player's car.
- *Game AI Pro 38* (in `docs/design/race-craft.md`): a handful of traits, seen in what the car does.

## 3. What the player gets

- From the line the rivals drive one steady pace that suits this player, and keep it: brakes, bends and straights all belong to the same driver. Nobody lifts on an empty straight.
- One rival a little quicker than the player, one level, one slower. A clean last quarter wins; a mistake there costs a place, and so does theirs.
- Hit one and it flashes its lights and horns.
- Cars lean, dive and squat.

## 4. How (as built, after a second review)

**A. The field's grade** (`race_grade.gd`, new, no scene): one number for the race, the share of its own pace the field drives, 0.62 to 1.16.
- A rival on the clock (its seconds to every metre) is made from the course's own bends, so any course of the series has it.
- The player's pace is counted against it from 6 s on, over the whole race so far and the last 30 s, half each; not while the car stands or was put back. The grade
  follows slowly (up 0.06 a second, down 0.015), only when it is 0.03 or more off, and stands still for the last quarter. The next race of the session starts where the last one ended.
- It aims a little under a player who drives for fun and a little over one who drives well (`EASE`), plus the rivals' level in the settings.
- Each rival has its own place round it: +0.03 the first on the grid, -0.05 the last. The gap to the player trims it by 0.05 at most, gone at the end.
- Top speed and pull go by it, brakes and grip by its square: the same race, slower. Of the catch-up 1.12 times is left (it was 1.6), from 2 s behind.

**B. A touch is a rub.** Behind a car that moves, with nothing standing beyond it, a racer brakes to 2 m/s under that car's speed and no further.
**C. A nose turns with the metres driven** (0.25 rad a metre at most), race-craft cars only.
**D. The body** (`race_body.gd`, new): roll, dive, squat and a little nose into the bend. No draw call.
**E. Hit**: a rival the player runs into is knocked aside and stays on the gas (it coasted for up to 2.5 s, again with every push, and took the player's car
down to walking pace with it: found by the tester); headlights and all indicators blink (the horn was there).
**F. Behind a standing car** a rival that somebody keeps from steering out waits while it still has the metres for it, and never stops dead for the distance it likes to keep.
**G. Into a standing town car** it creeps on out of it: each waited for the other for good.

**H. Lamps seen.** Brake lights, indicators and the flash draw after the post pass (they never showed); a struck rival blinks all
round. Smaller, on the body and without the road glow in a closed race. With Calm on they burn steady and nothing flashes.

Cut in the review: a grudge after a hit (nobody has measured that players miss it).

## 5. Guards (`check_closed_race.gd`)

C5d: no rival over 1.2 of its pace, the field's paces within 0.25 of each other, no stand on a free road, no turn on the spot, the clock's rival within reach of the
cast's own time. No stop dead. C5f: a rival pushed from behind gains speed. C5e: the very fast player wins with a rival close behind, the average one has rivals within 8 % and is not last.

## 6. Not in it

Contact as a tactic, the town's races, saved history (that is save data; the session's memory is enough to try), and the jog in the map at the Palace loop's
880 m, where every car, the player's too, has to slow to 30 km/h.
