# Races that start on the street (F, 2026-12-24; public starts, 2026-12-28)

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

## 3. Koszyki and Karowa in the game

| Moment | What the player sees |
| --- | --- |
| Both maps | Lime chequered flags for “Wyścig · Koszyki” and “Rajd · Karowa”. Both have a row in QUESTS under RACES. SHOW ON MAP tracks the start and draws the route. They open for every player after the story's opening. Quest focus hides the street starts and their flags during another mission. |
| In the street | On Koszykowa about 50 m before the line, and at the top of Karowa, look for the chequered circle at the kerb and the course board on the pavement. |
| Driving into the circle | Since 2026-12-26 (F: "it should go on at once, no braking for it"; `start_circle.gd`): chosen on the map or in QUESTS, the race starts at any speed. Only driven through, the offer card comes by itself, once in five minutes. A car that stands there after a no has the button WYŚCIG / RACE. |
| The card | BIORĘ / NIE TERAZ, a sketch and the rules. Koszyki is one lap against three rivals. Karowa lends a rally car for a timed stage with two barrels. Driving away puts the card down. |
| TAKE | The streets close and the camera moves behind the car under the fade. The grid counts down from three. |
| Finish | The result card offers a repeat in the same view, the other view, and OK. Koszyki reports place. Karowa reports time and medal and keeps its best time separately for each view. |
| After | The streets reopen and the city camera returns. Koszyki leaves the player just past the line. Karowa gives the player their car back at the circle. |

Neither race pays cash or advances the street racing ladder. Koszyki keeps no result in the save. Karowa saves a new best at the finish line. A run in progress ends when the game closes.

**Public starts.** Koszyki and Karowa. The Palace loop still starts from DEV. The DEV switch “Dodatkowe wyścigi na mapie / Extra races on the map” enables any other courses with street spots.

**Data.** The `spot: [x, z]` in `closed_courses.json` or `rally_stages.json` gives the street start's position.
**Owners.** `closed_race.gd` and `rally.gd` own availability and the run, `map_markers.gd` draws from the SERVICE registry on both maps, `quest_book.gd` builds the RACES rows, and `activity.gd` and `start_circle.gd` handle arrival and offers. `beacon.gd` draws the circle.
**Cost.** The existing proximity poll runs four times per second. The circle and one-mesh board draw only within 120 m. The map registry is updated when availability or language changes.
**Stats.** The offer and the run already go to the play stats under the activity's name; it gains the course and the view,
so "who took another lap, and in which view" can be read.

## 4. The critique (a second reviewer, 2026-12-24), and what was done

Fixed before the test: the button waited for the phone's pause between calls; turn signs and metres over a street that
has only one way to go; nobody could see the start line; BACK ON TRACK came to a car still on the grid; the result fell
over the finish at once; the gap to the next car went with the hint line; Kombi drove a hatchback; the board didn't say it is a race.

Left as they are:

- **The spot waits for the story's opening.** A tester on a new save meets it after the opening. The DEV page still starts the race at once.
- **Which view comes first decides the comparison.** F's drive starts from behind the car. For the 20 testers, half should start
  from above, and one question should follow the second lap ("which one would you drive again?"). Not built yet.
- **How strong the rivals are** is judged by people's laps, not by the test's driver.

## 5. More races, if this one is liked

At most three on the map at a time, in different districts, each with an idea of its own (Koszyki: narrow streets and a
hairpin; the Palace: wide and fast; Karowa: the drop and the spiral). The entry stays the same for all. After a first finish a race can
start from QUESTS without the drive. A street is drawn up close only when its lap is already fun with plain houses.
