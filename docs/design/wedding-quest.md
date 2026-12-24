# Foto Wesele: the wedding photographer quest

F, 2026-12-23: somebody calls because the wedding photographer couldn't come. You pick up the couple and drive with the
wedding convoy, which goes fairly fast, and keep up with it. You stop at beautiful places and take pictures
(a tap, or they take them themselves). It takes the player to the Old Town. Always day, at a fixed time.

Research: `docs/research/2026-12-23-wedding-convoy-photos.md`. For a build after 23.

## The story

**Who calls:** Krzychu, the best man. The photographer drove to Warszawice, a village with nearly our name. The satnav did it.
"You have a car and a phone with a camera. That IS a wedding photographer."
**The couple:** Kinga and Igor, in your back seat for the whole ride. **The lead car:** Krzychu's, with ribbons. He knows the way and
drives as if the soup were getting cold.
**The running joke:** Aunt Bożenka gets into every picture. New names, none used by another questline.

**Where it sits:** a side questline beside the cinema and Dekalog tours, not a chapter of Doba w Warszawie (its seven chapters are one
friend and one vehicle each). Same gate as the other side calls (after chapter 2 or 15 minutes of play), a "!" at Plac Zamkowy, a row
in QUESTS. Once done, Krzychu never calls again; it can be replayed from QUESTS.

**The time:** a yes sets the clock to 12:03 (`run_hours` 12-13, `GameTime.jump_into`), and the clock runs at real time while the quest
is on, as for every questline. The run is under ten minutes, so it is always noon light, in December too. The weather's own showers
already stay away while an activity runs.

## The ride, beat by beat

| # | Beat | Where | Length | What the player does |
| --- | --- | --- | --- | --- |
| 1 | Call and yes | anywhere | | ANSWER, TAKE |
| 2 | Pick-up, photo 1 | Plac Zamkowy, on the steps of the Column | 20 s | stops; the shutter is taught here |
| 3 | Old Town, alone | Świętojańska to the Rynek | 280 m | drives the couple through the lanes; the convoy can't go in and drives round the walls |
| 4 | Photo 2 | Rynek, at the edge of the ice rink, the Mermaid behind | 15 s | the rink and stalls stand round the Mermaid, so the ring is outside them |
| 5 | Out to Podwale | Wąski Dunaj | 300 m | joins the convoy, which stands there hooting |
| 6 | Brama weselna | Podwale, where the convoy stands | 10 s | neighbours hold a rope across; three hoots or SWEETS and it drops |
| 7 | **Convoy 1** | Podwale, Długa, Miodowa, Solidarności, Nowy Zjazd, Dobra, Karowa (held by waypoints) | 2.5 km, about 3.5 min | keeps up with Krzychu |
| 8 | Photo 3 | the bend of Karowa, on the hatched ground beside the parked convoy, the viaduct's arches behind | 15 s | |
| 9 | **Convoy 2** | Karowa, Dobra, Lipowa, the riverside, Most Świętokrzyski | 1.7 km, about 2 min | the fast one |
| 10 | Photo 4, everybody | the middle of Most Świętokrzyski | 20 s | the convoy stops on the bridge with its hazards on, of course |
| 11 | The album | card | | sees their own four pictures, picks the cover, is paid |

About 8 to 9 minutes the first time.

## The convoy

One lead car ahead, the player second (the couple's car goes there), three guest cars behind. You only ever have to follow **one** car,
and guests stuck at a light behind you are nobody's problem.

**The Old Town's lanes**, by the map's walls: Plac Zamkowy to the Rynek along Świętojańska is at least 5 m wide all the way (280 m); the Rynek to Podwale by Wąski Dunaj narrows to 3-4 m (300 m), tight for a small car. The way out over the 5 m limit leads back the way you came (620 m). A test car drove both in the real game at a steady 28 km/h, from Plac Zamkowy to Podwale without touching a wall (2026-12-23, headless, one run, the pedestrian-zone limit off as by default). If Wąski Dunaj is no fun by hand, the couple leave by the way they came in. Phase 2 measured the open ground at 0.5 m from the game's own colliders and laid both ways down its middle: nowhere under 3.4 m wide; driven with touches at 30 km/h, 38 s each, the second without one bump.

Measured on the game's own streets and traffic with a throwaway bench (headless; a test driver that knows the way stands in for the player, one
run per row, so these are indications, not pass marks):

- Three cars **ahead** in a column tear apart: up to 1,600 m between first and last in busy traffic. So one leads.
- A lead car that keeps to red lights stands still for minutes in busy traffic and twice never arrived. So it slips through lights as the
  racers do ("It was amber!"), with their cross-traffic caution (`traffic.gd` 3653 forbids it to wedding cars today).
- **Phase 1's convoy** (2026-12-23, `check_wedding.gd -- --bench`, 12 drives, the camera at a new player's 40 m): leg 1 takes 185-210 s with an average driver and
  240-250 s with a slow one, leg 2 120-125 s and 140-165 s. A driver who keeps going is never more than 50 m behind; the lead car is off the screen 5-21 s a leg.
- **Busy traffic:** uncapped it takes 289 s, 37 of them standing. The convoy caps the town's traffic at the Low setting for the length of a leg (`density_most`, as the closed races do) and gives it back: Busy then takes as long as Low.
- Guests fall up to 250 m behind (385 m on Busy): out of sight they are put back in line.

**The pace** (`wedding_convoy.gd` `pace(gap)`, a pure function, tested alone). The gap is the **smaller** of the metres by road and in a straight line, so one missed turn in the one-way streets doesn't read as "lost":

| Gap | The lead car | What you see and hear |
| --- | --- | --- |
| under 20 m | its full pace, top 73 km/h | hoots, "Gorzko!" |
| 20-45 m | eases down to a quarter | |
| 45-100 m | rolls | hazards on, "Where's the photographer?" |
| over 100 m | stops in its lane and waits | the arrow leads to it; Krzychu rings: "The soup!" |
| you are ahead | catches up | "The young couple can't arrive before the best man!" |

**Why keep up:** a small ribbon fills while you are in the convoy (gap under 45 m) and stands still while you aren't; it never empties. A driver who keeps going spends over 90 % of a leg there, slow or not; one who stops for 20 s about 80 %. Each leg's ribbon pays up to 40 zł.
Each leg also has two scripted moments, so that it isn't only following: Krzychu's dash through the end of an amber light and a guest car that overtakes everybody, hooting (leg 1); a shortcut he takes at the last second, and the whole convoy side by side on the bridge ramp (leg 2). The amber light is in (once a leg). The other three are not: a guest who overtakes stands between the player and the one car they follow, and a last-second turn reads as losing the way.

**Falling behind never fails the quest.** The convoy waits and the ribbon stops. If you stay
away for 90 s, or are over 600 m off and out of sight, the convoy drives on to the next photo place unseen and waits there; the arrow leads to it. Only the ✕ (or the 25-minute limit) ends the quest.

**If the lead car gets stuck** (under 1 m/s for 12 s while the player is near and the gap is short): recovery the racers have first; after 20 s, once off the screen, it is put 40 m on along its route. On the screen, Krzychu waves you past and the next photo place becomes the target.

**No self-braking:** the kit's stop assist would brake the player's car towards a moving target (`activity.gd` `stop_spot`), so on the convoy legs it is off and the arrow says "race", as in `tajny_klient.gd`.

**Police and guards:** the lead car is never an offender. During the convoy legs a red light or speeding by the player starts no chase; ramming a police car still does. City guards stand right beside the Mermaid and on Plac Zamkowy: while the quest runs they start no talk and clamp nothing (otherwise a player waiting for the kiss is clamped after 30 s). No rescue call rings in the middle (`rescue_calls` HOLD).

**A bump:** a hit over 3 m/s makes the couple comment and ruins nothing.

## The photo: one tap

1. You stop in the ring. The view closes in on the couple (`close_shot`, tighter than today's: about 0.2 of the normal view, so a person is a tenth of the screen; the couple turn to the camera, whose side and angle over the ground are the stop's own), who get out and walk to their spot (3 s).
2. The HUD gives way to a viewfinder with one big shutter button. The couple run through a loop of about 6 s: getting ready, **the moment** (a kiss, a lift, the veil flying; 1.5 s, announced by the guests' "Gorzko!"), then something goes wrong (Aunt Bożenka walks in, a pigeon, the veil over his face).
3. A tap freezes the frame with a flash and a click, at once. Up to three pictures a stop, NEXT after the first; the best one goes in the album.
   Every stop has its own turn: Zamkowy the plain kiss (it teaches), Rynek the veil and a skater who can't stop, Karowa the lift and the pigeon, the bridge everybody and Bożenka's hat.
4. The verdict is one word, never a number: **DO RAMKI · FRAME IT** (the moment), **DO ALBUMU · ALBUM** (any other time), **WPADKA · OUTTAKE** (Bożenka and friends, with a joke of its own).
5. No bad picture stops anything. No tap for 10 s: the couple take a selfie themselves and it counts as an album picture. That is the other half of F's idea, and it means nobody can get stuck.

The picture is a real one, taken from the player's own screen (`fotka.gd` already does it), so the album at the end shows their car, their
paint, their Warsaw. Outtakes pay the same as album pictures; "Bożenka in all four" has its own end line.

**Pay** *guess*: 200 zł + 20 zł a framed picture + up to 80 zł for the two ribbons + 40 respect. All perfect: 360 zł in about 8.5 minutes, 42 zł a minute; a plain run about 30, the level of the słoiki.

## Who says what, and what is heard

The words are `dialogue.json`'s `wedding_quest` (the game, Krzychu, the neighbours, the prints) and `wedding_couple` (every line has a `who`: Kinga, Igor, Krzychu or Bożenka, whose portrait stands beside it). A tag with several lines gives them in turn, so three outtakes at one stop have three jokes.

- **The back seat:** a line 2.5 s into each drive, and one about every 45 s on a leg of the convoy (four on the first, two on the second). In liquid rain the first one is about the rain.
- **Aunt Bożenka** has a word in the viewfinder as things go wrong, until the next shout. At the first stop she waits for the first picture, so that the hint stays readable.
- **Heard:** the guests' "Gorzko!" before the moment, their cheer with a framed print and their laugh with an outtake; at the mishap the skater's blades (Rynek), the pigeons (Karowa), the gust that takes the hat (the bridge); an accordion at the brama and at the album. ElevenLabs takes, prompts in `game/audio/sfx/sources.json`.

## How it is built

| Piece | Owner it plugs into | New |
| --- | --- | --- |
| Quest, call, cards, pay, target | `activity.gd` (the kit), joined with one `_join` line and one `stories.add` | `wedding.gd`, `game/data/wedding.json` (places, words, poses, pay) |
| Convoy cars | `traffic.gd` `add_car` with `DRESS_WEDDING`, armed by `RaceSession.arm_racer`, sent by `race_to` | `wedding_convoy.gd`: pace, waiting, guests' reseat; a `Driver` flag so a quest wedding car may pass a red |
| The street's own wedding | `road_life.gd` | held off while the quest runs, so there are never two |
| Close view | `activity.gd` `close_shot` | |
| Shutter and picture | `fotka.gd` | `snap(size)`: hides the HUD, takes the screen, shrinks it first and saves after the flash |
| Viewfinder | `hud.gd`, kit style, the pad's A and key M | one Control |
| People at the stops | own figures first: a bride mesh and the pedestrians' people; the scene files of "Bring reel scenes into the city" when they are there | |
| Red lights, speeding | `police.gd` | a question `lenient()` the quest answers; asked by `police/guards.gd` too, for talk and clamp |
| Time | `run_hours`, `game_time.gd` | pacing row `wedding` |

**Closing the game in the middle.** Today only the story's chapters resume, and from their start. The quest saves its stage
(`keep`: beat 2, 4, 6, 8 or 10, pictures so far, waits) at every stop; the next launch puts the car at that stop at noon with the couple
aboard. The usual resume can't do it: it puts the car on the nearest traffic lane and the Old Town has none (`main.gd` `_put_at_resume`), so the quest's `_begin` reads its stage and places the car itself. `quest_book.gd` `resumable` learns side questlines that ask for it. The pictures are files in `user://photos/wedding/`; a missing file is an empty frame, never an error.

**Other markers** hide as for every tour (`activities.busy()`).

## Phases

0. **Two looks before any code** (0.5 day): one game still per photo place with stand-in figures at the closer view. A place that doesn't read is moved; if Karowa fails, three stops remain.
1. **The convoy alone** (2-2.5 days): `wedding_convoy.gd`, `--wedding-quest=convoy1|convoy2`, a bench in `check_wedding.gd` with the slow, average, stopping and wrong-turn drivers, several seeds, Low and Busy, the stop on the bridge included. It sets the pass marks. A56 script time with it on and off: over +0.25 ms it doesn't ship.
2. **The quest without pictures** (2-2.5 days): call, stops, Old Town, guards, brama, save and resume at every beat, pay. **Built 2026-12-24** (`wedding.gd`, `check_wedding_quest.gd`): the couple take the picture themselves for now (about 8 s a stop); balloons on Krzychu's roof tell his white car from the others.
3. **The photo** (2.5 days): couple, poses, viewfinder, verdicts, album. **Built 2026-12-24** (`wedding_shoot.gd`, `wedding_finder.gd`): the round is 6 s, "Gorzko!" at 1.6, the moment 2.2-3.9, the mishap 4.2-5.6; the quest stays behind its flag until the words, faces and sounds are in.
4. **Words, faces, sounds, play test** (1.5 days). **Built 2026-12-24**: see "Who says what, and what is heard". The quest still waits behind its flag for the A56 number of the convoy and `docs/phone-check/24wedding2.md`.

About 9 agent-days; each phase is a pull request in its own thread, off behind `--wedding-quest` until phase 3 is in. Phases 1 and 2 need the audit (per frame, save data).

## Checks

- `check_wedding.gd`: every place stands on open ground and is reached by road or by the Old Town's lanes; the pace function; the convoy bench; every way out of a stage (✕, timeout, closing the app at each beat); words in both languages.
- `check_offer_pairs.gd` takes the new caller in.
- Played from the title: the plain way; stopping for a minute mid-leg; driving off the other way; closing the app on the bridge; never tapping.
- **Only the phone can show:** the A56 number, the hitch of taking the picture, whether the viewfinder reads at arm's length.

## The four places

Phase 0's test stills (noon, stand-in people, 2026-12-23) said all four read. Phase 3 framed them again in the running game: where the couple stand (x, z), the camera's yaw and angle over the ground, the height of the view and how far its middle is raised. `data/wedding.json` holds the numbers in use.

| Place | Couple | Yaw, angle | View |
| --- | --- | --- | --- |
| Plac Zamkowy, the Column's steps (0.6 m over the ground) | -722, -1456.5 | 10, 22 | 13 m, raised 4.4 m |
| Rynek, the gap between the stalls south-east of the rink, the Mermaid above them | -784.3, -1744.3 | 76, 25 | 19 m, raised 7.9 m |
| Karowa, the hatched ground at street level under the viaduct | -323, -919.5 | 216, 20 | 12 m, raised 4.6 m |
| Most Świętokrzyski, the strip between the carriageways, the river behind | 693.4, -866.4 | 215.3, 19 | 13 m, raised 3.8 m |

- **Rynek:** only this side works. Lower than 25 degrees the houses' roofs cover the couple, higher and the Mermaid leaves the frame; on the ice the rink's skaters go through them.
- **Karowa** was on the viaduct's pavement, but the convoy parks on the street 5 m below it, so the couple walked through the balustrade.
- **The bridge's pylon** doesn't fit: 60 m nearer to it, a view this close shows one leg of it as a grey slab. The cables and the river say "bridge" better.

## The review

A second Opus read the plan against the code on 2026-12-23: 17 findings, four serious (stop assist braking, guards clamping, the rink round the Mermaid, resume in the Old Town). All are answered above except these, left open on purpose: a player who forced rain in Settings gets a rainy wedding, with a line for it; the size of the couple on the screen is arithmetic until phase 0's stills.

## Not in it

A free camera to aim, a fail screen, a drunk uncle, alcohol at the brama, real brands or venues.
