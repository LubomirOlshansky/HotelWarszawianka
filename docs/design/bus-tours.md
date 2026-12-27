# OGÓREK: sightseeing bus tours

F, 2026-12-25: you drive a bus along an interesting route and a guide tells you about the houses and their history. The
route is shown on the road, or in some way that is clear, and you arrive at circles where the places are. Beside ŁUBER and
the deliveries. Two rounds of critique.

F, 2026-12-26, after driving it: too little text and too much true or false; more about Warsaw, what and where; the drives between
the circles are long; the camera changes too sharply; perhaps one could tap a house and hear about it, and the camera could settle at an
angle to a house and show it. (F had also asked to zoom in, and took that back.) The parts marked "round 2" answer this.

Research: [docs/research/2026-12-25-bus-tours.md](../research/2026-12-25-bus-tours.md).

## In one paragraph

A retro bus, the "ogórek" (cucumber, what everyone calls that round shape), waits at a stop with pani Lucyna, a guide who has
said it all a thousand times and still enjoys it. You park, take the wheel and follow a cream line on the road. As a house comes
on screen its foot glows gold and she says a sentence or two about it. Now and then a stretch of the road is lit with a camera: slow
down and the flashes go off. At a circle you stop, she makes a claim about the place, and you judge it: TRUE or MADE UP. At the end the
passengers tip by how you drove.

## Why it is fun

- The city is the content: every tour is a different Warsaw, and what she says is true.
- The bus may drive where cars may not. Krakowskie Przedmieście and Nowy Świat are bus and taxi streets, so they have no car
  traffic in the game. On a tour that is your street.
- Three small jobs, one at a time: keep it smooth, slow down for a photo, call her bluff.
- Nothing fails it. No timer, no timetable, no penalty for braking.

## The tours

| Tour | Way | Circles |
| --- | --- | --- |
| **Trakt Królewski / The Royal Route** | Plac Trzech Krzyży (once round the church), Nowy Świat, Krakowskie Przedmieście, Plac Zamkowy; 2.2 km | the Party House, Nowy Świat, Copernicus, the Presidential Palace, end at the castle |
| **Od kolumn do szkła / Columns to Glass** | Plac Zbawiciela, Plac Konstytucji, Marszałkowska, Świętokrzyska, Emilii Plater; 2.9 km | Plac Konstytucji, Marszałkowska, the Rotunda, the Palace, end at the Central Station |
| **Praga i z powrotem / Praga and Back** | Ząbkowska, Targowa, al. Solidarności, Most Śląsko-Dąbrowski, the W-Z tunnel, Plac Bankowy; 3.4 km | Wileński Station, St Florian's, Praski Park, after the tunnel, end at Plac Bankowy |

At 35 to 45 km/h with the stops that is 4 to 6 minutes. A tour ends somewhere else than it began: a colleague from the depot has driven
your car round, so it stands at the end and you drive on from there. The same when you give up on the way: you are never left without your car.

## The mechanics

**Start.** Three stops on the map (one mark each, `MapMarkers` service layer), a row in QUESTS under SIDE JOBS, and the app
OGÓREK on the phone between GŁODNO and ZADANIA. They appear once the story's opening is over. The app offers the nearest tour not driven
yet, then the nearest; TAKE pins its stop, as GŁODNO pins a stand. At the stop: the parked bus, a circle, the guide. Stand in the circle:
TAKE THE WHEEL, then the offer card with the way drawn on it (the kit's own TAKE and NOT NOW). A yes swaps you into the bus. It never calls you: no phone nagging.

**The way.** The route is authored, not planned: a tour that takes the shortest way is no tour. `tools/bake_bus_routes.py` lays it on the
lane graph and on the drawn roads.
- *On the road:* a cream line 0.9 m wide with a dark edge and small arrowheads, from just ahead of the bus to about 110 m on, fading at both
  ends, on the drive height (bridge and tunnel too). It stops at the next circle and dims to 0.7 while a house glows, so that
  one thing calls at a time; the lit photo stretches never dim.
- *On the minimap:* the same route (`publish_route`), one truth. No arrow at the screen's edge while the bus is on the line.
- *Leaving it:* over 32 m off, the passengers wonder aloud, the game's own planner leads to the next circle and the arrow comes back; within
  14 m of the line the tour goes on from there. It leads to a point 60 m past where the bus left. After 6 s a pill,
  BACK ON THE ROUTE, puts the bus back for free. Sights gone by are skipped, not queued, and so is a circle left 45 m behind (she says so in one line).

**The guide.** A sight has a metre on the route, so what she says depends on where you are. One line at a time with a breath between; a line that
would start more than 60 m late is dropped. While she speaks, a low see-through gold wall (6 m)
stands round the house's real footprint, and the name over her words says what it is and on which side: "Pani Lucyna · on the left: Hotel Polonia".
After dark she says good evening.

*Round 2.* A house can have `more`: when there is time before the next thing on the way she goes on about it, so a bus at the lights
hears more and a fast one less. When she has nothing to say for 3.5 s there is small talk about the city (`talk`, eight a tour, the next four or
so each time). No stretch is without something for 280 m.

**The view (round 2).** 70 m tall on the road, always. It leans at most 28 m to the house she names, on a soft spring (about 2 s), never in a jump.
At a circle it takes 2.6 s to come down to a low angle (30°) in front of the place, sways there very slowly while the card is up, and needs 2 s to go back.
The pedals are away while the bus is held, which gives the card room beside the place.
The zoom buttons are away during a tour, and a pinch does nothing, since the tour has its own view.

**A tap on a house (round 2).** Any time on the road. A house of the tour: her line about it, and a new piece with each tap. Any other of the
city's named buildings: the words of its card in the free drive. A plain house: a dry remark. The foot of a house with a name glows meanwhile. She says at the start that you can.

**Find it (round 2).** One or two houses a tour (`find`): from 85 to 130 m before it she describes the house and you tap it. A wrong house gets its name
and "keep looking". Found: 10 zł, as a right answer. Driven past: she tells you about it all the same.

**Photos.** Three or four stretches of 40 m a tour, lit on the road with a camera at their start. Under 35 km/h there (the hint comes 70 m ahead): up to three flashes in the
bus's windows (with Calm on only the shutter's click). Two or more give a lost star back. Past it fast: a blurred lamp post, nothing more.

**Circles.** Stand in one for a moment (under 9 km/h); standing in a queue within 20 m of it counts too. The doors sigh, the view goes
down to the place itself and its foot glows, beside the card. A side card gives her claim and two like buttons: TRUE and MADE UP, or (round 2, one or two circles a tour) two
answers to a question, now and then asked by a passenger; then the answer and the real
story with one thing more about the place, and DRIVE ON. Right or wrong, you learn the same. Each circle has two claims: the second time round it asks the other.
The last circle has a story and no question.

**Mood.** Five stars. A hit of the bus's own front of 3 m/s or more, at over 10 km/h, takes one, at most one every 4 s, never below one star. A
passenger complains, then she picks up her thread: "…where was I?"

**Pay.** 110 zł the first time and 40 zł after, 16 a star, 4 a flash, 10 a right answer: about 260 zł for a good first tour and 150 for the next.
The best stars and the times driven are kept as a stamp (`wallet.keep` `bus_tours`), shown on the offer.

**The bus.** 8 m long, 2.3 m wide, rounded, cream over dark green, OGÓREK on the roof, no badge; three draw calls, as a car; its engine sounds lower than a car's. Its own collision
box while driven (car.gd `BORROWED`), slower to start, no nitro. The traffic and the walkers keep off its whole length (`refitted`).

## What she says

Tone: dry, a bit absurd, never against anyone. The war and the synagogue get no joke, and nobody talks over that line. PL first; the limits
are in `check_bus_tours.gd` (a line 100 letters, a claim 95, a story 110, an answer or a house's name 27). The texts live in `game/data/bus_tours.json`.

| Fact | Source |
| --- | --- |
| St Alexander's 1818-1825, after the Pantheon; more crosses than three; Nepomuk with one, 1752 | en.wikipedia Three Crosses Square; specs/aleksander.md |
| Party House 1948-1952, bought with compulsory "bricks"; the stock exchange there 1991-2000 | dzieje.pl/node/2579 |
| The Palm, 12 Dec 2002, artificial, Joanna Rajkowska | en.wikipedia Greetings from Jerusalem Avenue |
| Copernicus 1830, Thorvaldsen; the plaque of 13 March 1942 extending winter by two months | en.wikipedia Nicolaus Copernicus Monument |
| Chopin's heart in a pillar of Holy Cross since 1882, his body in Paris | en.wikipedia Holy Cross Church |
| Bristol opened 1901; Paderewski, pianist, a main shareholder, prime minister in 1919 | en.wikipedia Hotel Bristol |
| Warsaw Pact signed in the palace, 14 May 1955 | en.wikipedia Presidential Palace |
| St Anne's in danger in 1949; 400 people, two weeks | inyourpocket St Anne's; geojournals.pgi.gov.pl 27193 |
| Sigismund's Column 1644; the old shafts lie by the castle | en.wikipedia Sigismund's Column |
| Plac Konstytucji opened 22 July 1952, the day of the constitution | en.wikipedia Constitution Square |
| The volleyball neon 1961; the new Rotunda 2019; bridge piers of 1864 | game/data/places.json (checked earlier) |
| The Palace: 3,288 rooms, 237 m, 1952-1955, the Rolling Stones 1967 | en.wikipedia Palace of Culture and Science |
| InterContinental's cut-out for the neighbours' sun; pool on floor 43 | en.wikipedia InterContinental Warsaw |
| Złota 44: 192 m, Libeskind; Varso: 310 m, tallest in the EU | en.wikipedia Złota 44, Varso |
| Central Station 1975, hurried for Brezhnev's visit | en.wikipedia Warszawa Centralna |
| Koneser: a vodka works, 1897 to 2007 | en.wikipedia Warsaw Vodka Factory "Koneser" |
| Ząbkowska's tenements survived both wars | en.wikipedia Ząbkowska Street |
| Two free-standing Orthodox churches left between the wars | en.wikipedia Cathedral of St Mary Magdalene |
| St Florian's 75 m, partly an answer to that church | en.wikipedia St Florian's Cathedral |
| The backyard band's songs by SMS, 2006 to 2013 | en.wikipedia Praga Backyard Band Memorial |
| The bear run built in 1952; in 2020 the zoo decided to take the bears in | oko.press |
| W-Z route opened 22 July 1949, Poland's first escalators | dzieje.pl, Trasa W-Z |
| The Blue Tower on the site of the Great Synagogue, destroyed 1943; built from the 1960s to 1991 | en.wikipedia Błękitny Wieżowiec |
| Museum of Independence: Lenin's museum from 21 April 1955, Independence since 1990; it stands between the carriageways | en.wikipedia Przebendowski Palace |
| Museum of Modern Art: founded 2005, its white building on Plac Defilad open since 2024 | en.wikipedia Museum of Modern Art, Warsaw |
| Złote Tarasy opened 7 February 2007 | en.wikipedia Złote Tarasy |
| Hotel Polonia 14 July 1913; survived; embassies in its rooms 1945 to 1951 | en.wikipedia Hotel Polonia Palace |
| The Pianist shot on Mała and Stalowa in Praga | kb.pl |
| Słowacki since 2001 where Dzierżyński stood until 1989; the synagogue blown up on 16 May 1943 | en.wikipedia Bank Square; jhi.pl |
| Staszic Palace, Russian style by 1893, back by 1926 | en.wikipedia Staszic Palace |
| Nowy Świat: named in the 17th century as the town grew south; rebuilt in its early 19th-century look under Stępiński, Art Nouveau being too costly | en.wikipedia New World Street, Warsaw |
| Bellotto's (Canaletto's) paintings used for rebuilding; Mickiewicz destroyed in 1942, head and part of the torso found | en.wikipedia Krakowskie Przedmieście |
| Poniatowski's statue taken to Gomel, back in 1922 | en.wikipedia Prince Józef Poniatowski Monument |
| Chopin at Czapski Palace 1827-1830; organ at the Visitationists' for school services | en.wikipedia Czapski Palace, Visitationist Church |
| The castle blown up in 1944, rebuilt 1971-1984 on donations | en.wikipedia Royal Castle, Warsaw |
| The Palm withered on 1 June 2019, for the climate | en.wikipedia Greetings from Jerusalem Avenue |
| Marszałkowska opened in 1757 by Marshal Bieliński, first from Królewska to Widok | en.wikipedia Marszałkowska Street |
| Eastern Wall 1962-1969, three towers, four department stores | inyourpocket Eastern Wall |
| The brown tower by the Rotunda, 1974, the "chocolate bar" | en.wikipedia Novotel Warszawa Centrum |
| Palace: clocks on 31 December 2000, over 6 m; falcons; cats in the basement | en.wikipedia Palace of Culture and Science |
| Parade Square, Europe's largest city square; 400,000 people on 24 October 1956 | en.wikipedia Parade Square |
| The Emilia pavilion taken down in 2016, its parts kept | dzieje.pl/node/70963, warsawinsider.pl "Emilia to return" |
| Central Station built in 1100 days; its first passenger Brezhnev | tvp.info/90378394; domiporta.pl "45 lat Dworca Centralnego" |
| Praga a town 1648-1791, its name from burning a wood; little damaged in the war | en.wikipedia Praga |
| The "Four Sleepers", taken away for the metro in 2011, for good by the council in 2015 | en.wikipedia Monument to Brotherhood in Arms |
| Praski Park's giraffe; the zoo since 1928; the Żabińscy saved over 300 people | en.wikipedia Praga Park, Warsaw Zoo |
| Różycki Bazaar 1901 | inyourpocket Różycki Bazaar |
| Śląsko-Dąbrowski Bridge named after the regions that helped to rebuild | en.wikipedia Śląsko-Dąbrowski Bridge |
| Arsenal, 26 March 1943: "Rudy" and 20 other prisoners freed | pl.wikipedia Akcja pod Arsenałem |
| Metro begun 1983, opened 1995; Sobieski's heart at the Capuchins'; pre-war bookshops on Świętokrzyska; houses taken down for the MDM; beavers on the Vistula; courtyard shrines in Praga | common knowledge, not looked up again |
| University 1816; St Mary Magdalene 1869; the Petersburg Station 1862; the old Rotunda 1966; one metro interchange, Świętokrzyska; jars of dumplings at Różycki | common knowledge, not looked up again |

## Where it plugs in

| Part | Owner |
| --- | --- |
| The run | `bus_tour.gd`, an `activity.gd` (`is_job`); one `_join` line in `main.gd` |
| Line on the road and the house's glow | `road_ribbon.gd`: one mesh each with the circles' own material (beacon.gd), the line rebuilt ten times a second |
| Bus body | `ogorek.gd` through `models.gd` `player_meshes`, `car.gd` `set_model("ogorek")`; not in the garage |
| Words | `bus_tours.json` for the tour, `dialogue.json` for the guide's small talk and the phone |
| Map, QUESTS, phone | `map_markers.gd`, `quest_book.gd` JOB_KINDS, `phone_rules.gd` APPS |
| Saved stamps | `wallet.gd` `keep_set`; no change of the save's format |
| Check | `check_bus_tours.gd`: words, order on the way, three whole tours twice, a careless one, a lost one, one given up at every stage, the view's calm, taps and searches |
| The view | `bus_tour.gd` `close_shot`, `turn_view`, `tilt`, `shows`, the kit's own hooks |
| A tap | `activity.gd` `tapped`, asked by `main.gd` `_on_tap` through `activities.gd` before the landmark's card; `hud.gd` `hold_zoom` |
| The offer's drawing | `way_sketch.gd`, put in with `hud.gd` `set_card_art` |

**Cost.** Idle: a distance test four times a second, and the parked bus and its circle within 150 m. On a tour: the bus instead of the car, line +1, glow +1,
circle as every job. +2 draw calls on a tour, 0 idle away from the stops. Script time, measured without a screen in the cloud: 0.001 ms a frame idle,
0.03 ms on a tour (0.15 to 0.3 ms in the one frame in six that draws the line again).

## Edge cases

- Leaving the game mid-tour: nothing is saved but stamps; you start in your own car, since the garage sets it from the wallet.
- The helicopter: not offered in the air; the bus can't be swapped for it during a tour.
- Police: a bus with tourists isn't chased; the tour holds chases off as rides do.
- Water, rescue tow: the bus comes back on the road on the route and one star goes.
- A story call during the tour waits, as on every job.
- Night: allowed at any hour; the bus has its lamps.
- Low bridges or arches: none on the three routes.

## Not in the first version

A recorded voice, a portrait of pani Lucyna and an icon for QUESTS (until they are drawn: her initial, a simple hand-made bus), passengers walking in and out, a double-decker, a fourth tour, a timetable.

