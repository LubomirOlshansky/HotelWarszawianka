# Night tour with a fan: build plan

2026-12-26. F's ask, word for word:

> "додать місію де спеціальна нічна екскурсія по місцям тако хемінгвея типу ніч дощ і фільтр як в рілсі най ріл і мозе місця з останььоно альбому наприклад"
> "але їздиш на машині може з фанатом і вклсь так"
> "і маршрут підібрати що би не риздец довгий але такий норм"

Read as: a mission. You drive your own car at night in the rain, in the night reel's colours, with a fan beside you, through places tied to Taco Hemingway,
above all to the newest album. The route is about five minutes, no more.

**The player gets** the night reel as something to drive. **Measure:** how many who start it reach the end (`activity` run events, new, so no number today).

## In short

- The fan is **Latarnik** (The Lamplighter): soaked hoodie, a theory about every street lamp. In our world his idol is **Burrito Hemingway**, a name the game
  already uses (KEBONAFIDE's lines on Tamka). The real artist's name, likeness, titles and words stay out.
- 2.2 km plus two laps of Plac Zbawiciela: Frascati, Plac Trzech Krzyży, the house of the stone Giants, Mokotowska, Plac Zbawiciela, Plac Konstytucji.
- Night, rain and the reel's grade come on when he shuts the door, and go when he gets out.
- Three small things to do (stand still, creep, circle), none can be failed. At the end every lamp in the city goes out for four seconds.
- All places are already built. About 3 agent-days in two pull requests, after the 27 December cut.

## The places

"Album" is the newest one we found, 19 December 2025. No later one turned up in searches on 26 December 2026.

| # | Place | Why | How sure |
| --- | --- | --- | --- |
| start | Frascati, corner of Wiejska | a track carries the street's name | reviews list the track |
| 1 | Plac Trzech Krzyży | the first track carries the square's name; the story circles it | reviews |
| 2 | Aleje Ujazdowskie 47, 45 and 24 | a track set by a pharmacy; the SPATiF club (45) and the house Pod Gigantami (24) are both named on the album | the two names: reviews. That it is **this** pharmacy: not confirmed, it is the one our night reel used |
| on the way | Mokotowska | the way between the two squares; in our night reel | our choice |
| 3 | Plac Zbawiciela, two laps | the other square of the story | GQ review |
| end | Plac Konstytucji 3 | the relief on the cover, "Otwarcie MDM" by Franciszek Habdas, 1952, is on this house, Waryńskiego side | 4fun.tv |

Left out: newonce.bar, Pizzaiolo and the kebab shops (businesses, not modelled), Plac Na Rozdrożu and Hotel Warszawa (older songs; each adds 0.6 km or more),
the National Stadium (the title was shown on it and the tour's Warsaw concert was there, but it is across the river).

## What the player meets

1. **Before.** A mark on Frascati and a row in QUESTS once the story's opening is over. He calls at any hour, as the other night friends do (`pacing.json` `by_day`); a yes moves the clock.
   With #2174's invites: headline "Dziś zgasną. Jedziesz?", film: the square with and without lamps.
2. **He gets in.** The picture dips to black for a second. It is 22:30 (at 02:00 the game's bars and shops are dark, at 21:30 they are lit), it rains, the reel's grade is on.
   The radio, if it is on, goes to PÓŁNOC FM. "Ruszaj powoli. Mokry asfalt nie lubi pośpiechu." No timer.
3. **Plac Trzech Krzyży: silence.** *Stop, five seconds.* The engine and radio drop, only the rain is left. He holds his breath, and then ruins it.
4. **The Giants.** *Roll*, slower than 20 km/h for 40 m; the view turns to the lit stone men (camera yaw 225, tried). A voice line about the pharmacy across the road. No choice.
5. **Mokotowska.** No task. One lamp near the car flickers and he counts it. The quiet stretch is on purpose.
6. **Plac Zbawiciela: two laps.** *Roll*, wide view (55 m or more: at 28 m a house covers the car). The arrow points round the ring; a counter 1/2, 2/2.
7. **Plac Konstytucji: the lamps go out.** *Stop* by the big lamps at the hotel's end, about (-508, 1345). The view goes wide and faces the hotel (yaw 172, 55 m, tried). He starts his great
   theory under the big lamps. All goes dark, headlights nearly too; the small HOTEL MDM over the door stays. Four seconds of rain. Lights back. "…Widziałeś? Powiedz, że widziałeś."
8. **The end card.** The only card of the tour: pay, tasks done, and a line that this look is in Settings → Kolory. The hour stays; weather, colours and radio go back.

He speaks at the stops by voice line; no card covers the picture before the end.

**What he tells you** (samples; final words by `warsaw-tone`; never a title or a line of a song, and never "latarnie wszędzie dawno zgasły" or a near copy):

| Place | PL | EN |
| --- | --- | --- |
| Frascati | Tu Burrito mieszkał. Albo jego dentysta. Źródła są podzielone. | Burrito lived here. Or his dentist did. Sources differ. |
| Trzech Krzyży | Burrito stał tu godzinę i nic nie powiedział. Najlepszy koncert w moim życiu. | Burrito stood here for an hour and said nothing. Best concert of my life. |
| Giganci | Ci czterej trzymają balkon od 1904. Ja trzymam kciuki. Naprzeciwko apteka, na wypadek uczuć. | These four have held that balcony since 1904. I just hold my breath. Pharmacy opposite, in case of feelings. |
| Mokotowska | Druga. Widziałeś, jak mrugnęła? | Second one. Did you see it blink? |
| Zbawiciela | Jedno kółko to pomyłka. Dwa to klimat. | One lap is a mistake. Two is a mood. |
| Konstytucji | Ja je zapalam wzrokiem. Patrz. …Moment. | I light them by looking. Watch. …One moment. |

**A hit** costs a little of the pay and gets a line. **Giving up, being towed or closing the game**: weather, colours and radio go back at once; nothing of them is ever saved.
**Second time:** other lines, 60 zł instead of 180.

## Why it is fun

Three doings that differ (stand, creep, circle), one real surprise at the end that nobody else's city can do, and a fan who is funny because he is serious. Song places alone are a list;
the lamps make it a story: he says from the first minute that they go out for him.

## Facts it stands on

- `tour.gd` runs a guest, stops, a small task a leg, pay and cards from one data file (read). It lacks the kinds `slow` and `laps`, a talk that starts at a place, and a mood.
- The lane graph gives 2,200 m for this order: Frascati and Konopnickiej, Prusa, round Plac Trzech Krzyży, Ujazdowskie 420 m, Piękna 247, Mokotowska 408, Marszałkowska 284; a lap is 177 m (measured).
- The look is in the game: `grades.gd` "taco", the night reel's grade; Low draws it without mist and halo (`time_of_day.gd`, read).
- The rain is the game's own. The reel's drops (`film_rain.gd`) are for filming and stay out.
- Dark city: `lights_on` is one shader value; the Młotek reel holds it at 0.002 and lets it rise (`promo_reel_mlotek.gd` through `tod.film_lights`, read). Tried in the
  game at Plac Konstytucji: windows, lamps and every headlight go out, the player's too; the roof signs MDM, HOTEL and XIAOMY stay lit; the picture is still readable. So the car has to stand still for it.
- Tried in the game (night 22:30, rain 0.45, wet 1.0, grade taco): dark blue wet streets, warm windows, the player's beams readable. At the usual camera angle the Giants' house stands between
  the camera and the car; at yaw 225 its lit front and statues show.
- `radio.gd` already tunes to PÓŁNOC FM although it is outside the line-up (`host_moment`, read); that call also makes the host talk, so the tour tunes itself and keeps the old station.
- In winter mode the game's rain is snow (`weather.gd` `raining()`). The tour leaves the season alone: in winter it snows. His rain lines carry a winter twin.
- `tod.set_hour` only moves forward, up to a day; other missions' hours move with it, as when the player turns the watch (read).

## Rules for both parts

Nothing here writes a setting. Every way out goes through `_ended`. No model, no map change, no shader. Texts PL and EN by `warsaw-tone`; no real title or line of a song.
Open pull requests that touch the same owners (#2174 invites, #2176 start circles, #2175 phone, #2179 bus, #1493 rain look) land first.

## Part 1: the drive in the mood (2 days)

- **Player:** steps 1 to 6 and 8, the end at Plac Konstytucji with the lamps on; DEV and test flag `--night-tour=go|auto` first.
- **Files:** `data/night_tour.json`; `tour.gd` (`mood`: hour, rain, grade; kinds `slow`, `laps`; `says`: lines by place), `weather.gd` `borrow(amount, wet)` and `give_back()`,
  `time_of_day.gd` `borrow_grade` / `give_back`, one join in `main.gd`, `pacing.json`, `quest_book.gd`, `dialogue.json`.
- **Camera:** `close_shot` and `turn_view` (`activity.gd`), eased as in #2179's calm stop views. Each stop's yaw and width live in the JSON.
- **Silence:** `sfx.soften_engine` and the radio's ducking, as the 02:00 beat on this square uses (`city_sounds.gd`). The tour's stop and that beat must not run together.
- **New stages in `tour.gd`:** a voice line at a place while rolling, laps that end a leg, a stop that waits longer than its second.
- **Values:** rain 0.45, wet 1.0 (the reel's), `slow` 20 km/h for 40 m, `laps` 2 by the angle round (-397, 1551), pay 180 + 25 a task, 12 off a hit.
- **Guard:** `check_activity` plays it to the pay and gives it up at every stage; after each, weather mode, amount, grade and the saved settings are what they were. A lap driven back and forth doesn't count.
- **Trap:** the player opens Settings in the middle and picks a colour or weather: their pick wins and is what stays.
- **Stop:** if the A56 loses more than 1 ms against the same night in rain without the tour.

## Part 2: the lamps, and the small things (1 day)

- **Player:** step 7, the lamps that flicker on the way, a portrait of Latarnik, the marker's picture.
- **Files:** `time_of_day.gd` `blackout(seconds)` (uses the existing `film_lights` after the look, eases down in 0.8 s and back street-lamp first), `tour.gd` stop key `blackout`.
- **Guard:** `lights_on` is back after a give-up in the dark, a pause and a phone call.
- **Waits for:** Codex for the two pictures.

## Checks for the whole

Agent `play-tester` drives it from the mark to the pay, then the break-it pass. A56: frame time at Plac Zbawiciela in the mood. Only the phone can show whether the dark grade is readable outdoors.

## Not here

A track of our own for the finale (a good later step; it costs ElevenLabs credits), a second route for older songs, the relief as a model (modelling is paused).

## What the critique changed

One round, agent `critic` (Opus), 12 findings. Checked and taken: the end now stops at the hotel's side and has its own view (at the player's 28 m the dark square showed nothing);
the pharmacy-or-Giants choice is gone, both can't be in one picture; the camera at the stops moved into part 1; he no longer points at a relief that isn't built; voice lines instead of cards;
he calls at any hour; a line per place; the owner of the silence; the radio's way back; #1493. Cut: the third lap's line, the answers' later lines, the KEEP THIS LOOK button.
The ending nods to the album's title: F is told, and the words are kept out. Not done: lamps going out one after another (`lights_on` is one value).

## Questions for F, with what is built if there is no answer

- The idol's name in the game: **Burrito Hemingway**.
- Size: answered on a card, 26 December: **part 1 first** ("The drive first"), F drives it, then decides on part 2.

## Later: quests two and three (F, 26 December)

F wants a line of three quests, with funny inserted scenes from the artist's lore; one of them is driving him to his concert at the National Stadium. F also said the first quest is finished first,
so nothing here is planned or built until F has driven part 1. The game's own words only: nods, never his lines.

Lore found for it (press, 2024 to 2026): at the stadium on 22 May 2026 he sang hanging above the stage after a golden rain; the stage had a tram, a bar counter and a pharmacy sign; he told the
crowd to read ten pages a day; a reviewer couldn't hear the words for the echo; he gives no interviews; the next night he added a verse for the metro stations opened since 2015; a councillor
proposed a street in his name, though streets normally wait until five years after a death. Sources: eska.pl, rozrywka.spidersweb.pl, ebilet.pl.
