# A closed race that starts on the street: plan (F, 2026-12-24)

F: "how these races should look, how to add them to the map, the moment you enter one. Let them be a
test: something on the map you can drive up to and start the race."

## 1. The question

- **Player problem:** the race from behind the car (Koszyki, PR #1990) can be started only from the DEV
  page, so nobody meets it, and F's "you and 20 testers drive it" cannot happen in normal play.
- **Today:** `closed_race.gd` owns the run, `closed_courses.json` the courses. Places a player drives up to are
  the pub (`tapczan.gd`) and the chair race's staff door: a map mark, a ring in the street, a button on
  stopping. Offers have one form for the whole game: BIORĘ / NIE TERAZ (ADR-0037).
- **Limits:** seen from above, on a phone; sessions of 1 to 5 minutes; few players reach a race at all (2 of 25
  on build 21); no new streets drawn until the test's result (F, 2026-12-23).
- **To decide:** what is on the map, what stands in the street, what a tap does, and where the player is afterwards.

## 2. What others do

- **Need for Speed Underground 2** (2004): most races are places in the city, on the radar, a few hidden. Reviewers
  disliked having to drive to every one with no quick way there
  ([Wikipedia](https://en.wikipedia.org/wiki/Need_For_Speed_Underground_2)).
- **Burnout Paradise** (2008): a race starts at a traffic light by revving, with no menu: "any menus during
  action take the player out of the experience" ([Game Developer, 2010](https://gamedeveloper.com/design/burnout-a-paradise-interface)).
  It shipped with no restart; players hated the drive back and a patch added it
  ([Quixotic Engineer, 2009](https://gangles.ca/?p=186)).
- **Midnight Club: Los Angeles** (2008): flash your lights at a challenger, then drive together to the line
  ([GamesRadar preview, 2007](https://www.gamesradar.com/midnight-club-los-angeles-first-look-10/2)). Our rivals already do this.

**We take:** a place in the city (Underground 2), as few screens as possible (Paradise), a rematch without driving back
(Paradise's patch). **We don't take:** hidden races, a festival menu, a start by revving (nobody would find it on a phone).

## 3. The plan

| Moment | What the player sees |
| --- | --- |
| Both maps | A chequered-flag mark, "Wyścig · Koszyki", in the race lime. The QUESTS screen's RACES tab has a row for it with SHOW ON MAP, which draws the route. Shown once the story's opening is done, so it is not one more thing in the first minutes. During a mission the mark, the circle and the board are away, as every other mark. |
| In the street | On Koszykowa, about 50 m before the real start line: a chequered circle at the kerb and, on the pavement, a course board (black, lime arrows, magenta top) with two stacked red-and-white barriers. They are the race's own pieces, so the player meets its look before it starts. |
| Driving into the circle | Since 2026-12-26 (F: "it should go on at once, no braking for it"; `start_circle.gd`): chosen on the map or in QUESTS, the race starts at any speed. Only driven through, the offer card comes by itself, once in five minutes. A car that stands there after a no has the button WYŚCIG / RACE. |
| The card | The offer card with BIORĘ / NIE TERAZ, a drawing of the lap, and one line: one lap, three rivals, about a minute, seen from behind the car. Driving away puts it down. |
| TAKE | The fade that exists: the streets shut, the barriers stand, the camera is behind the car, 3-2-1. |
| Finish | The place in the banner while the car rolls on, then the result card: REMATCH, the same lap from above (or from behind), OK. This is the comparison F and the testers need, with no DEV page. |
| After | The fade; the barriers are gone and the car is in the normal view where it finished: just past the line, about 50 m from the circle. |

No money, no record, no rank: it is a test, and the card says so.

**Koszyki only.** The Palace loop gets its spot with one line of data once this one is liked.

**Data.** A course with `spot: [x, z]` in `closed_courses.json` is on the map; one without is not. Removing the line takes the race off the map.
**Owners.** `closed_race.gd` (the spot is its idle), `map_markers.gd` (SERVICE layer), `quest_book.gd` (RACES row), `beacon.gd` (circle).
**Cost.** Idle: a distance test 4 times a second; the circle and the board (one mesh) only within 120 m.
**Stats.** The offer and the run already go to the play stats under the activity's name; it gains the course and the view,
so "who took another lap, and in which view" can be read.

## 4. The critique (a second reviewer, 2026-12-24), and what was done

Fixed before the test: the button waited for the phone's pause between calls; turn signs and metres over a street that
has only one way to go; nobody could see the start line; BACK ON TRACK came to a car still on the grid; the result fell
over the finish at once; the gap to the next car went with the hint line; Kombi drove a hatchback; the board didn't say it is a race.

Left as they are:

- **Only for our own tests** (F, 2026-12-24): the start is there only with DEV → Wyścigi na mapie / Races on the map (`settings.race_spots`, off).
- **The spot waits for the story's opening.** A tester on a new save meets it after the opening. The DEV page still starts the race at once.
- **Which view comes first decides the comparison.** F's drive starts from behind the car. For the 20 testers, half should start
  from above, and one question should follow the second lap ("which one would you drive again?"). Not built yet.
- **How strong the rivals are** is judged by people's laps, not by the test's driver.

## 5. More races, if this one is liked

At most three on the map at a time, in different districts, each with an idea of its own (Koszyki: narrow streets and a
hairpin; the Palace: wide and fast; Karowa: the drop and the spiral). The entry stays the same for all. After a first finish a race can
start from QUESTS without the drive. A street is drawn up close only when its lap is already fun with plain houses.
