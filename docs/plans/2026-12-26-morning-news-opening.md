# The morning news: build plan for the first scene

2026-12-26. F: "this flight over the Palace eats a hell of a lot of resources, especially on weak phones ... maybe show
different places, some activities that happen there, and then just a light move in, so that you understand where the
player is", "maybe some overlay with a voice ... in two languages, English and Polish ... interesting scenes from the city
... and see whether people skip or not", "even a video on the loading screen lagged". F agreed to the storyboard
(https://claude.ai/artifact/97BJbx2KPNNhxSefEd1YDq) on 26 December: "Yes, build it", after the build of 27 December.

**Measure.** New players who skip the opening: 26 of 65 on builds 21 and 23, median after 3.2 s (`launch_stage`).
After: the share who tap past or skip, by item (`news` event), and the first delivery finished (22 of 29 on build 23).
About 30 new players a build, so only a big change will show.

## In short

While the game loads for the very first time, KEBAB FM's morning host reads four short news items over four pictures of
things the player can meet. Then a 3 s move down to the car in the real city, with her last line. The 12 s flight and its
night-to-morning light go. One pull request, about 2 agent-days, merged after the cut of 27 December.

## What the player meets

1. **0 s:** the title as today: logo, the loading bar, the language buttons.
2. **About 1.2 s later:** picture 1 fades in over the title's backdrop, moving slowly; the host talks; her words stand
   over the bar as a caption (sound off, or no Polish: it still works). The bar, its words and the language buttons stay.
   A small place name top left, SKIP bottom right over the bar's end.
3. **A tap** on the picture: the next item, at once. **SKIP:** the news ends, the title and its tips as today.
   **A tap on the bar:** "go as soon as it is ready", as today. **A language button:** the same item starts again in that language.
4. **After item 4:** the picture stays, the tips come over it, until the city is in.
5. **Loading ends during the news:** the bar turns into TAP TO DRIVE; a tap anywhere starts the game. The news plays on till then.
   Queued earlier: the game starts at once, her line fades in 0.3 s.
6. **The landing:** an 80 to 100 m view over the car, 3 s down to the driving view, WARSZAWA and the street's name, the last line.
   A tap skips it in 0.3 s. Then the first lesson, as today.
7. **Left during loading, back later:** the mark in the settings is still unset, so the news plays again. **Any later launch, NEW GAME, an update:** no news.

| # | Picture | Polish | English |
| --- | --- | --- | --- |
| 1 | The helicopter with a Tesło on a rope, the whole Palace and the towers behind it | Dzień dobry, Warszawo! Koło Pałacu leci Tesło. Na linie. | Good morning, Warsaw! A Tesło just flew past the Palace. On a rope. |
| 2 | A family of boars on Plac Zamkowy, from above; the column, the castle's corner, the Old Town's houses | Dziki wyszły na Starówkę. Zwiedzają bez przewodnika. | Wild boars in the Old Town. Sightseeing, no guide. |
| 3 | Stadion Narodowy from the air, a car drifting on the pitch, its smoke out of the open roof | Nad Narodowym dym. Spokojnie, to tylko opony. | Smoke over the National Stadium. Relax, it's only tyres. |
| 4 | The small red car at the Palm, two police cars behind it, round the flower island | Pod Palmą policja goni małe czerwone auto. Podobno wiezie kebaba. | Police are chasing a small red car round the Palm. Witnesses mention a kebab. |
| 5 | The real street (the landing) | A to małe czerwone auto? Stoi na Marszałkowskiej. Miłego dnia! | And that small red car? It's on Marszałkowska. Have a nice day! |

F on the first storyboard: "not the strongest scenes", and "there has to be a beautiful angle on recognizable things". So every
picture has a place all of Warsaw knows, from the game's own camera angle
(30 degrees from above, no perspective), in morning light. The first set was taken low over the ground; F doubted showing a view
the game doesn't have, so it was retaken. Animals and cars are drawn 2 to 5 times larger to read at this height. The subject is a layer of its own: it moves over the background, which moves less.

## Changes after the critique

- One sound file an item. The next item starts only when its picture is on the screen, about 5.5 s an item.
- After item 4 the picture and the quiet music stay under the tips until the start. The tips' clock stands during the news.
- Line 5 must work alone. If item 4 was not heard: "Dzień dobry, Warszawo! Miłego dnia!" / "Good morning, Warsaw! Have a nice day!"
- SKIP stands away from the bar and goes when the bar turns gold; picture taps don't count for 0.5 s after that. Enter and A: next or start. Esc and B: skip.
- `save.cfg` exists before the city is built, so the settings keep a mark that the news is unfinished.
- The landing is `fly_in` (as on every later launch) from an 80 to 100 m view with the caption. Only `wake` and `WAKE_KEYS` go; SUNRISE stays, the daily golden hour uses it.
- `launch_mark.gd` records the item, so a start that is lost during the news shows where.
- Target: half of new players hear item 3; the first delivery does not fall below 22 of 29. An A56 run comes before players.

## Changes after the critique of the pictures

The first set had the Palace twice, a Karowa nobody would recognise, grey light, words over the Palm and a chase that looked parked. F also asked for
Narodowy. So: the Palace only in the first picture, the boars on Plac Zamkowy, the stadium instead of Karowa, sunrise light, a lower and closer
chase, and the tips of the wait stand where the words stood, not over the cars.

The second look: the blue lights flash and both police cars turn after the red one, the smoke rises in puffs from the pitch, boars and cars have
a shadow, the bar says what a tap does while she reads, quiet music fills the wait after her last word.

## Step two, its own pull request: later starts

F: "on the next loadings we could also show some scenes with quests, something new that came, for example", and "like in games, some
cards with missions, or facts about the game and so on". The cards share the tips' place in the queue: a mission, something new, or a fact. One picture and one
line for the 11 to 17 s: something new since the last start if there is any, else a quest that the player has not done and can start. Never
the same one twice in a row; no voice, a tap starts the game as today. The picture's place is on the map after the start.

## Facts it stands on

- Loading, first launch: median 38.5 s on build 23, the fastest 18 to 25 s (PostHog, 30 players). 45 of 65 tapped before it ended.
- Measured in the cloud, real loading: a voice stays within 0.2 s of its time through a 4.5 s freeze (it plays on the sound thread); a
  Theora video got through 1.6 s of film in 67 s. A picture: 19 ms to load, about 80 KB on disk, about 5 MB in memory.
- At Low the flight's first view draws 277 calls, a 28 m view at the start 69 (`--probe`).
- `title.gd` lives from the boot scene to the tap (`boot.gd take_title`), always processes, and may preload only `check_boot.gd BOOT_SCRIPTS`; a later
  script is loaded by name (as `SFX`).
- No sound bus exists before `sfx.gd setup_buses` in main's build. Assumed: a player on Master plays on when buses are added. Checked in the first run.
- `first10.gd prepare_career` writes `save.cfg` before the city is built, so a missing save is no proof of a first launch: hence the mark.
- Boars roam from the start, the helicopter rescue is Bartek's call.
- `first10.begin`, the HUD, the save's note and the quality governor wait for `_opening_on` (`main.gd`), which the landing keeps.

## The parts of the one pull request

1. **`game/scripts/morning_news.gd`** (Control, loaded by name by title.gd after its first frame) with **`game/data/morning_news.json`** (items: art, place, words, cue times).
   One sound file an item and language. No sound: a clock.
   Two pictures in memory at most (now and next, loaded on a thread), freed at the end. Movement by scale and drift, at most 0.1 s of it a frame.
2. **`title.gd`**: starts it when `news_due` (the mark unset, no `--news=0`), hides the logo, tips and backdrop behind it, routes taps, hands `news_log` over.
3. **Landing**: `camera_shots.gd fly_in` with its own size and the caption; `open_view`, `OPEN_KEYS`, `tod.wake`, `WAKE_KEYS` and `opening_line.ogg` are deleted.
   `opening_audio.gd` plays the last line in the game's language.
4. **Statistics**: `news` {i, id, how: watched, tapped, skip, start; ms, lang}, sent once the city is built (`play_stats.gd`, docs/STATS.md).
5. **Guards**: new `check_news.gd` (each item has both languages, its picture and sound; cues rise inside the file; taps, SKIP, the bar, a language change, load
   ending in each item, a freeze longer than an item; not due with a save; nothing left in memory). `check_opening` for the landing; `check_boot`, `check_stats`, `check_game_time` follow.
6. **Sound and pictures**: the voice "Around Warsaw radio announcer" (ElevenLabs, the one of today's line), under it a quiet bed of our own; pictures shot from the game without the HUD.
7. **A phone check**: how often the movement stops on the A56 (docs/phone-check).

## Not here

A video. The loading words and the lesson (their own thread).
