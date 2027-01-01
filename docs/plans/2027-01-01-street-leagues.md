# Street race leagues: build plan

1 Jan 2027. F: "я хочу зробиии як в андеграугді шо би кбло дагато трас і це як ліга одна за одною і ткркмп механіка продумай і зроби ще
пару трас в ріщних чатиназ міста і пророби ці частини трас буде 10 мінімум давай ще зроби 2-3 подумай почитай як зробит цікаіі траси як
моделити і попрацюй на аі супкрниуіі на ціх гонках". Read as: as in Need for Speed Underground, many tracks in leagues one after another, a tournament ("ткркмп", a
guess), at least 10 tracks in different parts of the city, 2 or 3 new ones first, better rivals. F then put the city and free driving
first: **nothing here is built before 7 January.** Research: [street leagues](../research/2027-01-01-street-leagues.md).

Second round the same day. F: "в гонках подумай з астрою які траси що би було цікаво теж не тіллкитуішьцеві а спрінт через місто шл би був біляьцікавих місць", "і подумай над шинингю траси і як обмежувати
арамльно", "… як відскакуіанняьнаьуглках от багьєнівьмає працювати", "теж нітро має бути гарно пропнацьоване". Read as: sprints past places people know, not only circuits; track width and sane limits;
how the car comes off a barrier; a nitro that is worth having. All four are written down here and wait for the 7th with the rest.

**Goal**: of the players who finish one race, more start a second. **Measure**: today unknown; on builds 20 and 21 only 2 of 45 and 2 of 25
players reached any street race at all. Wanted after league 1: 1 in 4 players who finish the opening reach a race, and half of those start another. Part 1 logs both.

## In short

- Four leagues of three races, each with a cup, and one final over two bridges: **13 tracks, 5 circuits and 8 sprints across the city; two of them exist.**
- **F sees two new tracks first**, rough: Ząbkowska (a circuit) and Brama Pragi (a sprint), after about 5 agent-days, because sprints need their own piece of work. Nothing else is built until they are fun.
- A race takes an average player 1 to 4 minutes, a league about 20. The next race is one tap away.
- The cup is the league's three tracks in a row for points, at night, against the same three rivals.
- Lena „Bokiem", the best of the night club, drives in every cup and is the last one to beat.
- First league about **13 agent-days**, then about 1.25 a track. F can stop after any league and the game is whole.

## The tracks

Measured on the game's map with `game/tools/course_scout.gd` (`--sprint=` for point to point); no one has driven the eleven new ones. The sprints are Astra's proposal of 1 Jan; all nine it drew measured to its
lengths. "Width" is the carriageway with both directions: the narrow end (5 % of the way) and the middle. Times at 13 to 17 m/s, what an average test player does: a sprint is about 3 minutes.

| No | Track | Kind | Length | Way | The moment to remember | Width, m | Watch |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **L1 Śródmieście** | | | | | *learn to race* | | |
| 1 | Koszyki (exists) | circuit | 1.0 km | Koszykowa, Lwowska, Poznańska, Wilcza | narrow, one hairpin | 5.5 / 5.5 | |
| 2 | Palace Loop (exists) | circuit | 2.1 km | round the Palace | wide and fast | 6 / 9 | 2 m jog in the lane at 880 m |
| 3 | **Brama Pragi** | sprint | 2.9 km | Królewska, Marszałkowska, Pl. Bankowy, W-Z tunnel, Most Śląsko-Dąbrowski, Park Praski | out from under the Old Town onto the bridge, the Castle behind | 6.5 / 12 | the tunnel (two levels), 8 tram crossings |
| **L2 Praga** | | | | | *fight for room* | | |
| 4 | Ząbkowska | circuit, 3 laps | 1.3 km | Ząbkowska, Brzeska, Kijowska, Targowa | knockout: the last car drops out each lap | 5.5 / 6.5 | about 4 min: drive it first |
| 5 | **Kawiarnie i Trybuny** | sprint | 3.0 km | Wał Miedzeszyński, Zwycięzców, Francuska, Rondo Waszyngtona, Zieleniecka, Targowa | four tight turns past the cafés, then flat out by the National Stadium | 5.5 / 9 | 3.0 m by two islands on Francuska |
| 6 | **Z Bazaru nad Wisłę** | sprint | 3.1 km | Targowa (Bazar Różyckiego), Sokola, Most Świętokrzyski, Zajęcza, Dobra, Karowa | the bridge opens on the skyline, duel along Dobra | 6 / 7 | 3.0 m for 16 m into Sokola |
| **L3 Skarpa** | | | | | *up and down* | | |
| 7 | **Kurtyna** | sprint | 2.8 km | Anielewicza, Świętojerska, Pl. Krasińskich, Miodowa, Senatorska, Bielańska | the lit Grand Theatre at night | 6 / 7 | 3.0 m in four places, the longest 44 m; quiet by POLIN |
| 8 | Powiśle | circuit | 2.7 km | Browarna, Oboźna up, Kopernika, Tamka down, Dobra, Karowa | 28 m climb, a dive down Tamka | 3.5 / 7 | 3 to 4 m in six short places |
| 9 | **Na Skarpie** | sprint | 2.9 km | Tamka, Kruczkowskiego, Książęca, Pl. Trzech Krzyży, Al. Ujazdowskie | down the slope, back up, a wide finish by the park | 6 / 12 | the view over the top of the climb |
| **L4 Wola** | | | | | *pure speed* | | |
| 10 | Muranów | circuit | 2.2 km | Smocza, Anielewicza, Zamenhofa, Nowolipki | green and quick | 5.5 / 7 | no noise or jokes by POLIN |
| 11 | **Wisłostrada** | sprint | 3.1 km | Castle gardens, the river, the tunnel, Wioślarska, Ludna | 770 m underground, then the river lights | 6.5 / 9.8 | one bend only: dull without rivals close |
| 12 | **Szklana Wola** | sprint | 2.9 km | Towarowa, Rondo Daszyńskiego, Prosta, Rondo ONZ, Świętokrzyska, Marszałkowska | from the glass towers straight at the lit Palace, 600 m to the flag | 6 / 9.8 | two roundabouts must read at speed |
| **Final** | | | | | | | |
| 13 | **Dwa Mosty** | sprint | 3.8 km | Tamka, Most Świętokrzyski, round the stadium ramp, Most Poniatowskiego, Al. Jerozolimskie, the Palm | swing round the stadium and charge back at the skyline | 5.1 / 6.6 | the ramp is 3.2 m for 228 m and a hairpin: wider rails or another ramp first |

Map: `/mnt/project-files/street-leagues/map.png`. Left out of the first version: Mokotowska (3.0 m for 356 and 504 m: two long queues), and as circuits Stara Praga, Saska Kępa, Teatralny, Książęca, the Wola lap and the 6.5 km
two-bridge lap; their best stretches are in the sprints. Łazienkowski Express (2.2 km, no bend at all) is a reserve.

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

## Width and edges

The player's car is 1.8 m wide, a rival up to 2.0. What counts is the clear way **between the barriers**, measured every 2 m, and the rivals must read the same number (today they read the painted road only).

| Clear way | What it is for |
| --- | --- |
| over 11.5 m | four side by side: starts, squares, finishes |
| 8 to 11.5 m | easy passing, also past a defender in the middle |
| 6 to 8 m | two side by side, you have to choose |
| 5.5 to 6 m | tense; no new attacks in a bend |
| 3.6 to 5.5 m | one at a time, for 45 m or 3 s at most |
| under 3.6 m | not raced: move the barrier onto pavement or parking, or change the line |

Every track needs two stretches of 150 m where one can pass, and a clear last 150 m. **At the narrowest place** the track warns 75, 50 and 25 m ahead (boards, tape closing in); two seconds before it nobody starts an
attack, the nose in front goes first, the others lift a little and fight again right after it. So a narrow place makes an order, not a pile.

**What holds the player in**, so that it still looks like a street: kerbs, parked cars behind tape on straights; red and white blocks with amber lamps across side streets, now and then a bus parked behind them;
smooth rails and lit arrows above roof height on the outside of bends; the parapet on bridges. No invisible walls: whatever stops the car is drawn. Tram tracks are crossed, platforms and raised beds are not.
**Side streets are closed for the whole sprint and the town's traffic and trams are off it** (the switch exists: `town:false`), from the start to the flag, back at the exit. A car stuck for 3 s is put back by itself, facing forward, in
a free place and never past a gate; today it only gets an offer after 2.5 s.

## Hitting a barrier

What the game does now (Realnie, collisions Medium, new since 31 Dec): a small angle slides on, a steep one springs back.

| Angle to the barrier | Speed kept | The car |
| --- | --- | --- |
| small, 10° | 92 % | slides along, nose turned to the road |
| middle, 45° | 74 % | leaves along the barrier, nose follows, no spin |
| steep, 75° | 36 % | springs back a little, nose turned to the freer side |
| head-on, 90° | 20 % | springs back up to 3 m/s, nose turned up to 55° in several steps |

Need for Speed does the same in spirit: Most Wanted's guide says a barrier "might slow you down significantly", and Underground's walkthrough even tells players to let the outer wall turn them at a right angle and to push rivals
into walls. That is the hole to close: a wall must forgive but never be the quickest way round. So the race **keeps these numbers** and adds three things: (1) leaning on a barrier for over 0.7 s costs about a quarter of the
speed a second (today about 17 %); (2) the same table for rivals, whose race code has no rule for walls at all; (3) sparks, scrape and a short buzz by angle, as the town already has. Nothing here needs changing for
ordinary driving. To check by driving: the same bend clean, along the wall and braked; clean must win by 0.5 s or more.

## Nitro

**Now**: "Kebab Boost", 350 zł at Mirek's, two bottles; a tap burns one for 2.5 s (top speed +15 %, 2.2 times the pull), 12 s refills it by itself. Flame, a whoosh and a buzz; the camera behind the car doesn't react, and no street rival has
any. It is on a timer, so nobody has to decide or earn anything.

**In a league race** (numbers are a first guess, to be agreed with the car balance and then driven):

| | |
| --- | --- |
| Having it | everybody starts with one full bottle; Mirek's kit adds the second, so buying helps but doesn't decide |
| Earning it | no timer in a race. A full bottle is about 8 s of slipstream, or 5 s of drift, or 6 close passes; a barrier hit earns nothing and ends the drift |
| Strength | as now: 2.5 s, +15 %; about 10 m won at full speed, more out of a slow bend |
| Steering | the same wheel, but the faster car runs wider. Brake or a barrier ends the burn and the rest of the bottle is lost |
| When | out of a bend onto a long straight, up Tamka or Książęca, or kept for the last 300 m. In a narrow place it is a mistake |
| Rivals | one bottle each, same rules. Iskra burns hers too early, Kombi on the longest straight, Lena keeps it for the last 300 m. The tail glows 0.3 s before, so it can be seen and answered |
| Picture | the flame; the camera behind falls back about 8 % and opens 6° in a quarter of a second, and comes home softly; thin speed lines at the edges. No full-screen blur: it costs too much on phones, and the low-poly look doesn't want it |
| Sound | the whoosh, then a roar that lasts as long as the burn, the engine higher, a click when a bottle is full |

Burnout's rule is the model for earning (risk fills the bar); Underground's for spending (its guide saves it for the last straight). Outside races the timer stays; that daring driving could fill it faster there too went to the free driving work.

## Money

Agreed with the balance thread: first finish in the first three 120/80/50 zł in league 1, 160/110/70, 200/140/90, 240/170/110 later; a better place
pays the difference; later 50/30/15. First cup win 250/400/600/900 zł. Respect +40 a track, +100 a cup. No entry fee. All in all about 4,300 zł with the cups, one evening.

## Parts

Rules for all: owner `closed_race.gd` and its data; the league is a new script `race_league.gd`, loaded late; no new lines in `main.gd` or `wallet.gd` beyond a
call; saves through `wallet.keep` as the chair race's league does; switch `--race-leagues=0`; at most 15 more draw calls on a lap; both languages; both city paths.

| Part | Player gets | Work | Guard | Days | Waits for |
| --- | --- | --- | --- | --- | --- |
| 1 Two rough tracks | Ząbkowska to drive, then Brama Pragi as the first sprint; Iskra's fault in sight | **sprints, 3 days of the 5**: a course that doesn't close on itself (`closed_course.gd` joins the finish to the start, the grid wraps, rails join the two ends across town, rivals drive back to gate one after the flag), room to run out after the flag, and height in tunnels and on ramps (RESET in the W-Z tunnel would put the car on the street 10 m above; `rally.gd` has the cure); rows and rails; course ids read from the data (an unknown id silently becomes the Palace today); leaving one course frees its streets, scene and field before the next is laid (`_set_grid`, `_close_town`: AGAIN with another course breaks today) | `check_closed_race.gd`: Koszyki, then the Palace, then out, and a failed load, in one run; ids and rails match; a sprint: start, flag, RESET in the tunnel, all four home | 5 | 7 Jan |
| **F drives both** | | keep, change the line, or drop | | | |
| 2 League core | 1 of 3, next race by one tap, the page, pay | new `race_league.gd`, `data/race_leagues.json`, a start spot for every race; place, best, next race and pay in one `wallet.settle` **at the flag** (today only a Koszyki flag is kept, 1.6 s before the receipt) | `check_race_league.gd`: order, paid once, old save, app closed at the flag and before the card | 3 | 1 |
| 3 Tracks finished | hero spots, start boards | data | race-tester, pictures | 1.5 | 1 |
| 4 Rivals | no queue, two more faults | `race_craft.gd`, `race_cast.json` | a standing town car put on the Palace lap: all home, nobody stands over 5 s | 1 | 1 |
| 5 Cup 1 | Lena, the table | `race_league.gd`: rivals fixed for the cup | points, ties, closed in race two | 1.5 | 2, 3 |
| 6 Play and phone | fixes | play-tester, race-tester, A56 bench | | 1 | 1 to 5 |
| **League 1** | | | | **13** | |
| 6b Nitro and barriers | nitro as above, barrier rule, clear width known to rivals | `car.gd` nitro with an event refill, `race_craft.gd`, `follow_camera.gd` | bottle only from driving; clean bend beats the wall | 2.5 | 6, numbers with the car balance |
| 7 Praga | tracks 5 and 6, knockout, cup 2 | a car that is out leaves the order, clock, lamps and map at once; cups stay normal races | four to one; out on lap two is third | 4 | numbers from 6 |
| 8 Rivals 3 and 4 | fights for points, lines | `race_craft.gd`, `dialogue.json` | | 1.5 | 5 |
| 9 Skarpa | tracks 7 to 9, cup 3 | data | | 4.5 | 7 |
| 10 Wola and the final | tracks 10 to 12, cup 4, final | the final starts with one day on the stadium ramp (3.2 m wide, which level is the car on); if that fails, Brama Pragi and back over Most Świętokrzyski | car put back on the right level | 6 | 9 |
| **All** | | | | **31.5** | |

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

1. The final as a 3.8 km sprint over both bridges to the Palm, about 4 minutes, instead of a 6.5 km lap? **Yes**, if its first day works.
2. Race at any hour, or only at night? **Any hour**; cups are set at night, for the lights.

## What the critique changed

Astra 6.3, 1 Jan, one round, ten findings; the first two opened in the code, the second also measured again. Changed: two new tracks come first, not after four days; changing the course without leaving is its
own piece of work; no free "other way round"; everything is settled at the flag; rivals fixed for a cup; a start for every race; the Palace is one lap in the league; the final tests its ramp first and has a
way out; the flinch is gone. Added from it: "Pass Kombi to qualify" and brake lights that tell. Each track ends with a place to pass, and the same crowd waits there on every track.

Second round, tracks and width only: Astra proposed nine sprints and the width table. Taken: eight of the nine, the two-bridge sprint as the final, the width table, the rule for narrow places, closing sprints completely. Not taken: dropping all
but three circuits (F asked for sprints *too*, so Powiśle and Muranów stay). Barriers and nitro are our own draft; nobody has criticised them yet.
