# Street race leagues: build plan

1 Jan 2027. F: "я хочу зробиии як в андеграугді шо би кбло дагато трас і це як ліга одна за одною і ткркмп механіка продумай і зроби ще
пару трас в ріщних чатиназ міста і пророби ці частини трас буде 10 мінімум давай ще зроби 2-3 подумай почитай як зробит цікаіі траси як
моделити і попрацюй на аі супкрниуіі на ціх гонках". Read as: as in Need for Speed Underground, many tracks in leagues one after another, a tournament ("ткркмп", a
guess), at least 10 tracks in different parts of the city, 2 or 3 new ones first, better rivals. F then put the city and free driving
first: **nothing here is built before 7 January.** Research: [street leagues](../research/2027-01-01-street-leagues.md).

**Goal**: of the players who finish one race, more start a second. **Measure**: today unknown; on builds 20 and 21 only 2 of 45 and 2 of 25
players reached any street race at all. Wanted after league 1: 1 in 4 players who finish the opening reach a race, and half of those start another. Part 1 logs both.

## In short

- Four leagues of three races, each with a cup, and one final over two bridges: **12 tracks in the city, two of them exist.**
- **F sees two new tracks first**, rough, after about 2 agent-days: Mokotowska and Ząbkowska. Nothing else is built until they are fun.
- A race takes an average player 1 to 4 minutes, a league about 20. The next race is one tap away.
- The cup is the league's three tracks in a row for points, at night, against the same three rivals.
- Lena „Bokiem", the best of the night club, drives in every cup and is the last one to beat.
- First league about **10 agent-days**, then about 1.25 a track. F can stop after any league and the game is whole.

## The tracks

Measured on the game's map with `game/tools/course_scout.gd`; no one has driven the ten new ones. "Houses" is the share of the lap's sides with a house.

| No | Track | Lap | Bends | Way | Its one idea | Watch |
| --- | --- | --- | --- | --- | --- | --- |
| **L1 Śródmieście** | | | | | *learn to race* | |
| 1 | Koszyki (exists) | 1.0 km, 1 lap | 3 | Koszykowa, Lwowska, Poznańska, Wilcza | narrow, one hairpin | |
| 2 | Palace Loop (exists) | 2.1 km, 1 lap (2 in the cup) | 4 | round the Palace | wide and fast | 2 m jog in the lane at 880 m |
| 3 | Mokotowska | 2.2 km, 1 lap | 4 | Mokotowska, Piękna, Pl. Konstytucji, Koszykowa, Lwowska, Poznańska, Hoża | out of a narrow street into the big square | 27 barriers, one 3 m place |
| **L2 Praga** | | | | | *fight for room* | |
| 4 | Ząbkowska | 1.3 km, 3 laps | 5 | Ząbkowska, Brzeska, Kijowska, Targowa | knockout: the last car drops out each lap (from league 2 on; 1 lap until then) | about 4 min with 3 laps: drive it first; Ząbkowska and Brzeska have no ground floors yet |
| 5 | Stara Praga | 1.7 km, 1 lap | 5 | Okrzei, Targowa, Kłopotowskiego, Panieńska | two long straights, tight ends: slipstream | 4 tram crossings |
| 6 | Saska Kępa | 2.4 km, 1 lap | 6 | Francuska, Zwycięzców, Wał Miedzeszyński, Poniatowskiego | cafés, then flat out along the river | |
| **L3 Skarpa** | | | | | *up and down* | |
| 7 | Teatralny | 1.9 km, 1 lap | 9 | Senatorska, Bielańska, Długa, Miodowa | most bends, palaces at night | |
| 8 | Powiśle | 2.7 km, 1 lap | 10 | Browarna, Oboźna up, Kopernika, Tamka down, Dobra, Karowa | 28 m climb, a dive down Tamka | 40 barriers, 3.5 m place |
| 9 | Książęca | 3.1 km, 1 lap | 7 | Książęca down, Rozbrat, Górnośląska, Myśliwiecka, Górnośląska up, Piękna, Al. Ujazdowskie | down through the park, back up | few houses |
| **L4 Wola** | | | | | *pure speed* | |
| 10 | Muranów | 2.2 km, 1 lap | 6 | Smocza, Anielewicza, Zamenhofa, Nowolipki | green and quick | keep the noise and jokes away from the POLIN museum |
| 11 | Szklana Wola | 2.6 km, 1 lap | 6 | Żelazna, Prosta, Rondo Daszyńskiego, Towarowa, Chłodna | glass towers by night, Norblin | 8 tram crossings |
| **Final** | | | | | | |
| 12 | Pętla nad Wisłą | 6.5 km, 1 lap | 12 | Nowy Świat, Al. Jerozolimskie, Most Poniatowskiego, round the stadium, Most Świętokrzyski, Solec side, Książęca | both bridges, the skyline twice | 6 to 7 min for an average player; the lap passes over and under itself at the viaduct, which our flat ruler can't tell apart; 51 barriers |

L4 has two tracks of its own; its third race is Książęca the other way round (3.1 km, measured, works with its own corner points). Times: an average
test player does 13 m/s at Koszyki and 17 at the Palace (race-craft.md section 5). Map: `/mnt/project-files/street-leagues/map.png`.

A track is refused, not dressed, when its rough version is no fun. In reserve, also for the final: a 5.3 km ring by the stadium and Praga. Measured and dropped: the boulevards and a lap of the
stadium (both need a U-turn).

## What the player meets

1. A first race at Koszyki, as now. The result says "LIGA ŚRÓDMIEŚCIE: 1 of 3" and has the button **NEXT RACE**. One tap: fade, the next grid.
2. The league page (from the result, and one row in QUESTS) shows three drawn laps, each with two marks: *driven* and *podium*. What is missing is a button that starts it.
3. Third or better of four on all three tracks opens the cup. During the deciding race the status says whom to pass: "Pass Kombi to qualify".
4. The cup: three races, 5-3-2-1 points, a table of four faces between them, one line from a rival. Equal points: the better last race wins. The three rivals
   are fixed when the cup starts. Closing the app in race two keeps race one's points and starts race two again with the same rivals.
5. First or second in the cup opens the next league. Winning it gives the prize and a cup on the club's wall. The same cup can be raced again.
6. On the map there is **one** league mark, on the next race or the missing podium. Never twelve. Karowa's rally keeps its own.
7. The final: Lena and the two rivals who were strongest in the cups.

The street rivals' ladder (Janusz to Mike, in open traffic, with its own final "Trzy mosty") stays as it is: that is a duel in the town, this is a championship on closed
streets. The league borrows the night club's people and changes none of the club's progress. One car class for all: the player's own car, and the field fits
its pace to the player as today (`race_grade.gd`).

## Rivals

They already tow, choose a side, cover once, crack under pressure, and fit one pace to the player. Missing, in this order:

1. **A fault to see and use.** First Iskra alone: when followed she brakes late at a hairpin, and the brake lights say so before it happens (`race_craft.gd` has the mistakes, nobody can see them
   coming). Then the Kombi goes wide and Żaba loses on straights. Others later, one at a time.
2. **No more queue behind a standing town car** (about 1 in 9 Palace races).
3. **They race for the table.** In a cup, the two with most points fight each other, not only the player.
4. **A line at the grid and one at the flag**, by who they are and what happened in the last race. Text only, PL and EN.

Not built: a flinch before a touch, a grudge, teams, learning, a rope, faster cars than the player's.

## Money

Agreed with the balance thread: first finish in the first three 120/80/50 zł in league 1, 160/110/70, 200/140/90, 240/170/110 later; a better place
pays the difference; later 50/30/15. First cup win 250/400/600/900 zł. Respect +40 a track, +100 a cup. No entry fee. All in all about 4,300 zł with the cups, one evening.

## Parts

Rules for all: owner `closed_race.gd` and its data; the league is a new script `race_league.gd`, loaded late; no new lines in `main.gd` or `wallet.gd` beyond a
call; saves through `wallet.keep` as the chair race's league does; switch `--race-leagues=0`; at most 15 more draw calls on a lap; both languages; both city paths.

| Part | Player gets | Work | Guard | Days | Waits for |
| --- | --- | --- | --- | --- | --- |
| 1 Two rough tracks | Mokotowska and Ząbkowska to drive, Iskra's fault in sight | rows and rails; course ids read from the data (an unknown id silently becomes the Palace today); leaving one course frees its streets, scene and field before the next is laid (`_set_grid`, `_close_town`: AGAIN with another course breaks today) | `check_closed_race.gd`: Koszyki, then the Palace, then out, and a failed load, in one run; ids and rails match | 2 | 7 Jan |
| **F drives both** | | keep, change the line, or drop | | | |
| 2 League core | 1 of 3, next race by one tap, the page, pay | new `race_league.gd`, `data/race_leagues.json`, a start spot for every race; place, best, next race and pay in one `wallet.settle` **at the flag** (today only a Koszyki flag is kept, 1.6 s before the receipt) | `check_race_league.gd`: order, paid once, old save, app closed at the flag and before the card | 3 | 1 |
| 3 Tracks finished | hero spots, start boards | data | race-tester, pictures | 1.5 | 1 |
| 4 Rivals | no queue, two more faults | `race_craft.gd`, `race_cast.json` | a standing town car put on the Palace lap: all home, nobody stands over 5 s | 1 | 1 |
| 5 Cup 1 | Lena, the table | `race_league.gd`: rivals fixed for the cup | points, ties, closed in race two | 1.5 | 2, 3 |
| 6 Play and phone | fixes | play-tester, race-tester, A56 bench | | 1 | 1 to 5 |
| **League 1** | | | | **10** | |
| 7 Praga | tracks 5 and 6, knockout, cup 2 | a car that is out leaves the order, clock, lamps and map at once; cups stay normal races | four to one; out on lap two is third | 4 | numbers from 6 |
| 8 Rivals 3 and 4 | fights for points, lines | `race_craft.gd`, `dialogue.json` | | 1.5 | 5 |
| 9 Skarpa | tracks 7 to 9, cup 3 | data | | 4.5 | 7 |
| 10 Wola and the final | tracks 10 and 11, Książęca the other way, cup 4, final | the final starts with one day on the viaduct (which level is the car on); if that fails, the stadium ring | car put back on the right level | 6 | 9 |
| **All** | | | | **26** | |

**One track**, about a day and a quarter: the row and rails 1 h, drive it rough and fix the line 2 h, start board and lap sketch 1 h, **one hero spot of about 250 m** dressed at 1 to
1.5 h per 100 m (3 to 4 h), play and checks 2 h. The rest of the lap is the city as it is. Drawing a whole 2.2 km lap like Koszyki would be 22 to 33 hours, so it is not in the plan.

The parts run one after another or in two threads after part 1 (2 and 5; 3 and 4). Part 1 times two real tracks; the days of parts 7 to 10 are set again after it.

## Checks for the whole

Every new track: the racing check, `race-tester`, pictures from behind by day and night (`crooked-check`), the A56 number. Only a phone can show speed and steering on the
narrow ones. After league 1: the two numbers in "Measure". Too few players for a percentage (under 20 finishing a race): F and five testers drive it and say which race they would run again.
If most don't want another, parts 7 to 10 stop.

## Not here

Every track both ways (the corner points of a lap read backwards find no way on one-way streets: tried on four; each way round is a track of its own), jumps and short cuts (a closed course knows one way; about 3 days more), police in the race, drag and drift events (they live in the night club and at the National Stadium), online races and ghosts,
betting, a car class per league, twelve dressed streets.

## Questions for F, with what is built if F says nothing

1. Two bridges for the final, 6.5 km, 6 to 7 minutes? **Yes**, if part 10's first day works.
2. Race at any hour, or only at night? **Any hour**; cups are set at night, for the lights.

## What the critique changed

Astra 6.3, 1 Jan, one round, ten findings; the first two opened in the code, the second also measured again. Changed: two new tracks come first, not after four days; changing the course without leaving is its
own piece of work; no free "other way round"; everything is settled at the flag; rivals fixed for a cup; a start for every race; the Palace is one lap in the league; the final tests the viaduct first and has a
way out; the flinch is gone. Added from it: "Pass Kombi to qualify" and brake lights that tell. Each track ends with a place to pass, and the same crowd waits there on every track.
