# Around Warsaw: Game Design Document

As of 2026-12-05. The live, editable version is the
[GDD doc](https://claude.ai/artifact/AVqoSBtU6vaAJe8Z7suTSR); this file is its repo copy. When the
two differ, update both in the same change.

## 1. Overview

**Around Warsaw is a free arcade drive through the real centre of Warsaw, where the city is the main character and every job, race and joke happens at a real place.** You arrive a *słoik* (an out-of-towner) and by dawn six Warsaw friends would save you a seat.

This GDD is the master page: what the game is and is meant to be. Each section gives the decisions and points to the repo file that holds the detail. How it is built (engine, architecture, performance budgets, testing) lives in the technical design document, [`docs/TECHNICAL_DESIGN.md`](TECHNICAL_DESIGN.md) ([shared doc](https://claude.ai/artifact/SCkbYF6hgYTdgXKHiFeSpc)).

| | |
| --- | --- |
| Title | Around Warsaw (formerly Nocna Warszawa) |
| Genre | Open-city arcade driving with story chapters, jobs, races and minigames |
| View | Behind the car by default (since 31 Dec 2026), from above and from inside one tap away; helicopter, bike, boat and on-foot scenes. See the [core design](https://claude.ai/artifact/KyiGE7BN8eZNBhmxe5g2G3) |
| Platforms | iPhone first (Metal), Android; a Mac version after v1.0 |
| Engine | Godot 4.7.2, Mobile renderer |
| Setting | Central Warsaw from OpenStreetMap and GUGiK open data, about 20 km², 96 sectors |
| Players | Single player, offline |
| Audience | People who live in or love Warsaw; casual phone drivers; Polish first, English always under it |
| Price | Free. No ads, no purchases, no account |
| Licence | Source-available, non-commercial (PolyForm Noncommercial for code, CC BY-NC for art and sound) |
| Session | 2 minutes (one job) to an hour (the story) |
| Comparables | Crazy Taxi (tips, the destination card), Burnout Paradise (start anywhere), NFS (drift, tuning), GTA Vice City (owning the city) |

**Pillars** (from `docs/design/vision.md`):

1. **Miasto jest bohaterem · The city is the hero.** Every activity, line and card is tied to a real place in the box. Rules out generic content that would fit any city.
2. **Teraz i kiedyś · Now and then.** The 2020s first (matcha, towers, scooters, the techno queue), with older layers at the real spots. Nostalgia never mocks, no politics.
3. **Bez presji · No pressure.** Wandering is a complete way to play. Nothing is missable forever, nothing punishes slow driving.
4. **Swoi, nie celebryci · Types, not people.** Affectionate local types and near-miss parody brands. No real people, logos or lyrics.
5. **Noc jest wesoła i bezpieczna · The night is fun and safe.** Club culture is joked about; the player is always the sober driver.
6. **Lekko na telefonie · Light on the phone.** Everything must hold 60 fps on an iPhone and 40 on a mid Android. Draw calls are the budget.

**What it is not:** not a crime game (police warn and joke, never fine), not a simulator, not free-to-play (no energy, timers, streaks or expiring rewards), not a tourist guide (the napkin lists places where Warsaw lives, not sights).

### Positioning: cozy, not crime

**Around Warsaw is the top-down open-city drive you remember, with the crime taken out and the city put in.** One line for everything we publish: *"Cozy, not crime."* In Polish: *"Bez przestępstw, za to z pierzynką."* (to be checked with the warsaw-tone skill).

- **Why the comparison exists.** People who see the camera, the small car and a city to drive around say "that's GTA 2". We do not fight it. It is the fastest way to tell a stranger what the game is in two seconds.
- **Why we do not stay there.** The comparison only opens the door. The reasons to stay are what GTA 2 never had: the real centre of Warsaw, friends who call with small favours instead of gangs who call with hits, the humour, and the minigames (vampires in a techno club, office chair race, kebab and ride jobs).
- **Cozy means** the pillars above: no pressure, a safe night, police that warn and joke, no fail-state that costs the player anything, a free game with no ads. **Not crime means** no killing, no theft as a goal, no gangs, no drug or drunk-driving play (section 11).
- **How the comparison is used.** Words only, in marketing: "GTA 2, but cozy, in real Warsaw". The hook goes first, the Warsaw part second. Never in the game, the store name, subtitle, keywords or icon.
- **Visual nods inside the game** are allowed only as the *genre* (top-down camera, a city to roam, a phone that rings with a job). No GTA name, logo, font, colours-together, art, mission-card layout or phone-call sound. Our own look (art bible, night neon, the napkin) stays the face.
- **Trademark care.** "GTA" and "Grand Theft Auto" belong to Take-Two. Use the name only as a plain-text comparison ("like", "but"), never as a tag we pay to target, never in an app-store field (Apple and Google reject trademarks in metadata), never with its logo or screenshots, and never implying a link or approval. Paid ads follow the same rule or say nothing of it. Not legal advice: ask a lawyer before a paid campaign or a press release.
- **Test of every new feature:** would it still be cozy if a stranger saw it in a 10-second clip? If the answer is "it looks like a crime scene", it does not ship.

## 2. Core loop

**Drive, find, do a Warsaw thing, earn złoty and respect, spend it in Mirek's garage, drive better.** The story sits on top: one friend rings at a time and pulls you to the next chapter, but the loop works without it.

1. **Drive.** The car is the cursor. The minimap's "?" marks show places worth finding within 400 m.
2. **Find.** A place, an egg, a Syrenka or a napkin line is ticked by stopping or passing slowly: +5 respect and a card in MOJA WARSZAWA.
3. **Do.** Take a call (story), a request card (job), a rival on the street (race) or walk into a hub (garage, The Tapczan, Smoła).
4. **Earn.** Złoty (12 to 42 a minute by job) and respect (3 to 8 a minute; +100 for a rival's first win).
5. **Spend.** Cars, parts, nitro and paints at Warsztat u Mirka. Respect opens the top cars.
6. **Feel it.** A new car drives differently and opens harder races; back to 1.

| Session | What fits | Evidence |
| --- | --- | --- |
| 2 minutes | One kebab delivery, the napkin in hand with line 1 ticked | Beta median session was 1.8 min, so the first reward must land before 2:00 |
| 20 minutes | A story chapter, two or three jobs, a garage visit | Story chapters run 5 to 15 min |
| 1 hour | The six chapters, or The Six rivals and Trzy mosty | Desk estimate 60 to 75 min (`docs/design/pay-tables.md`) |

**Honest hooks only:** no energy, no lock timers, no streak that resets, nothing that expires, no notifications.

## 3. The world: central Warsaw

**The map is the real centre, about 5.3 × 3.8 km (20.1 km², 96 sectors of 512 m), from Rondo Daszyńskiego to the Stadion Narodowy and from MDM to just past the Barbakan.** Every street, square, bridge and metro entrance is real and named; every business is a near-miss parody.

**Nine districts**, each +10 respect on first entry: Stare Miasto, Muranów, Wola, Śródmieście, Trakt Królewski, Powiśle, Południe, Łazienki, Praga.

**Landmarks are modelled from photos and the 3D view**, the whole block with its neighbours, never a simplified form (F, 2026-11-28). The Palace of Culture, Varso, the Rotunda, the Royal Castle, Old Town, Domy Towarowe Centrum, Narodowy and the bridges are the anchors. The ranked list is `docs/CITY_INVENTORY.md`; the status per site is `docs/LANDMARKS.md`.

**What makes it alive:**

- Traffic, trams, buses and the railway, with crazy drivers (taxis, couriers, the Pasatini 1.9 TDJ).
- Road life: an ambulance on a call, tow trucks, police papers checks.
- People as types: running and cycling packs, coffee raves, big guys with tiny dogs, wellness circles, Legia-parody fans, the crowd on the river steps at sunset.
- Hubs you walk into: Mirek's garage, THE TAPCZAN bar (beer pong), Smoła club (Do świtu), the shisha lounge.
- Radio, signs and passer-by lines that react to what you did.

**Collections** (MOJA WARSZAWA, the city notebook):

| Page | Count | How it is found |
| --- | ---: | --- |
| LISTA, the napkin | 14 lines | be there at the place's hour |
| Places | 79 | pass or stop nearby |
| Easter eggs | 48 | a stop, an hour, a look |
| Then cards (the city's past) | 20 | at the spot where it stood |
| Kadr photo spots | 15 | a good frame |
| Syrenki (mermaid figures) | 20 | hidden in the streets; some unlock paints |
| Roof cassettes | 10 | by helicopter |

## 4. Driving and moving

**Driving comes first: a small car that is easy to steer with one thumb, forgiving on the city's walls, and different per car.** The plan and its tests are `docs/GAMEPLAY_PLAN.md`; per-car feel is `docs/design/garage-and-cars.md` section 4b.

| Mode | How it plays | Detail |
| --- | --- | --- |
| Car | Two touch layouts, Strzałki (arrows) and Suwak (slider); Cruise and Sport; a handling slider | GAMEPLAY_PLAN.md, beta-values.md |
| Nitro | Tap fires a 2.5 s bottle; 2 bottles refill in 12 s; bought at the garage | garage-and-cars.md 5 |
| Drift | Tap-tap (or RĘCZNY) kicks the rear out at 30 km/h or more before a bend; lift to grip; chains score | drift-narodowy.md |
| Helicopter | Open from the start; roof cassettes, the Palace terrace, chapter 3 | DEMO.md |
| Bike and on foot | Veturilo bike in the coffee run; on foot for padel | coffee-run.md, padel.md |
| Boat | The Vistula race through rings, chapter 6 | boat-race.md |
| Office chair | Kart racing inside the bank tower at the Spire | chair-race.md |

**Assists** (each behind a setting): lane assist on long avenues, a wall look-ahead that nudges shallow hits away, junction pick, gentle wall exits, and a camera that leads into the turn.

**Collisions** are medium: fences, bins and signs are smashable, buildings and kerbs are solid, a stuck car always rolls free. Passengers lose half a star per bump on rides; nothing else costs money.

**Police are gentle** (`docs/design/police.md`): a megaphone warning, then koguty 1 to 3; lost at 100 m or 4 s out of sight. No fines, no money taken, every chase escapable. At night, koguty 3 brings a searchlight helicopter. Old Town driving is allowed and the city guards react with jokes.

**Races:** The Six rivals cruise the city; sit on a bumper and flash to challenge. All six are open from the start, in any order; beating them opens the final, Trzy mosty, at night over three bridges to the stadium.

## 5. Time, weather and night

**A game day runs at 30× real time (48 real minutes), under the real Warsaw sun, with the golden hour stretched about 2.5× because it is the city's best look.**

- **Holds.** Inside a story chapter or side questline the clock runs at real time, so a night quest stays night. Jobs, rides, rival races and rescues keep 30×.
- **Hours of places.** Clubs, bars, the dawn bar and the 3 a.m. kebab keep real hours. Out of hours, a place offers a clock jump ("Zamknięte. Wrócić o 2:00? · PRZESKOCZ / NIE"); no experience waits on a real weekday.
- **Night.** One night system lights windows by building family, neons, street lamps, aviation lamps and the Palace's colours. Every new building spec names its night photo and light elements.
- **Weather.** Rain with wet roads and reflections. Seasons (snow, autumn trees) are designed for trailers first; a real-weather calendar is backlog.
- **Settings.** A Night look toggle and a Promo mode with its own clock speeds for filming.

## 6. Story: Doba w Warszawie

**Six chapters, one game day, one friend and one new way to move each; you arrive a słoik and by dawn you are "stąd".** Design: `docs/design/story-structure.md`; the full plan and critiques are in the project files (`story-structure/story-plan-v3.md`).

| # | Chapter | Friend | Hour | Vehicle | What happens |
| --- | --- | --- | --- | --- | --- |
| 1 | Tajny klient | Kebabulo | 12:00 | car | A food streamer's secret kebab review; ends in a race against his Porsza |
| 2 | Padel na Desce | Kuba | 16:00 | on foot | Kuba signs you up as the fourth; a pixel-art padel match |
| 3 | Stanęło TESŁO | Bartek | 19:30 | helicopter | Bartek's electric car dies at 3 %; you tow it by air |
| 4 | Nocny spot | Darek "Bawarka" | 22:00 | race | The night racing club: car-park meet, raids, a chase, a drag |
| 5 | Smoła | Mati | 23:30 | the club | The secret rave; the vampire game inside (Do świtu) |
| 6 | Wiślana Szprotka | Szymek | 06:30 | boat | A dawn boat race through rings on the Vistula |

**The napkin (LISTA).** At the first kebab Kebabulo writes "Zanim powiesz, że jesteś stąd · Before you say you're from here" on a napkin and ticks line 1. It is the one to-do list: the chapters plus 14 places where Warsaw lives (a coffee rave, ceremonial matcha, vinyl, a milk bar, sunset on the river steps, the 3 a.m. kebab, the Palace terrace, the Christmas market). 14/14 earns "No. Jesteś stąd." and a paint.

**Rules of the story:**

- **Gates are calls, never doors.** Every chapter is playable any time from QUESTS or its spot; the order only says who rings next.
- **Fail-forward.** Losing finishes a chapter in silver; winning makes it gold. No skip button, no fail counter.
- **One card after every result: CO DALEJ?** DALEJ (next chapter, jumps to its hour), COŚ INNEGO (the napkin), JESZCZE RAZ (rematch, where it makes sense).
- **Friends never call about a done quest.** Replays only by the player's choice.
- **One thing at a time.** One ring at a time, none while anything runs, one gold star on screen, 90 s of quiet after a chapter, at most 8 cards and 5 toasts in the first ten minutes.
- **The city answers.** KEBAB FM greets "the driver from MLASK", passers-by recognise you, friends are seen again at napkin places, a dawn dedication and the "EKIPA W KOMPLECIE" end card.

**The first minute and the first hour.** The beta's leak is in the first 90 seconds (median session 1.8 min; 18 of 28 players never started an activity). So: drive from minute 0, Kebabulo rings at 25 to 35 s, the kebab and the napkin land by about 2:00, the phone, the helicopter and QUESTS appear one per drive-off, and jobs and side friends wait until chapter 2 or 15 minutes. Tajny klient is on for every save (F, 2026-11-26).

## 7. Activities: jobs, races, quests and minigames

**Everything to do is a Warsaw errand at a real place, played through one activity kit (a call, cards, a target, an end) so every quest looks and pays the same way.** Each row's detail is its file in `docs/design/`.

| Activity | Layer | What you do | Status |
| --- | --- | --- | --- |
| Kebab delivery | Job | Hot kebab from the stand to a door, 2.5 min | Built |
| Słoiki | Job | Six fragile jars from the station, bumps break them | Built |
| ŁUBER rides | Job | Uber-style rides with a star rating and a streak | Built |
| Rescues, round-ups, Na czasie | Job | Hospital runs, scooter round-ups, trend orders | Built |
| The Six and Trzy mosty | Rivals | Street races against cruising rivals, then the night final | Built |
| Bokiem na Narodowym | Side quest | Drift competition inside the stadium bowl | Built (#1131, #1148, #1158) |
| Kawowy rajd | Side quest | Coffee run on a city bike in Powiśle, stamps and overpriced coffee | Built |
| Kino objazdowe, Dekalog na kółkach | Side quest | Tours: drive a director round the cinemas, a visitor round Kieślowski's locations | Built |
| Rajd po barach | Side quest | Drive a group through bars against the clock | Built |
| Sekretny rave | Side quest | Drive Mati to the secret rave; the door at Smoła | Built |
| Do świtu | Minigame | Tap left or right to cut down the vampires in Smoła, crank the sun open on the breakdown, last till dawn | Built (24 Dec 2026, replaced Za deckami) |
| Rzut na raz | Minigame | Beer pong at THE TAPCZAN, pixel art | Built |
| Padel | Minigame | A pixel-art padel match (chapter 2) | Built |
| Wiślana Szprotka | Minigame | Boat race through rings | Built |
| Open Space Grand Prix | Minigame | Office-chair kart race in the parody bank Goldmen Snacks at Warsaw Spire | PR 1 merged; PR 2 and 3 to do |
| Dym u Senatorka | Side quest | Shisha night, flavour choice | Designed, not built |
| Road life | World event | Ambulance on a call, tows, papers checks | Stage 1 built |

**Mission rules** (F):

- Replayable only by the player's choice; characters never call again about a completed mission.
- Decline costs nothing. Mid-quest, ✕ asks once and is never a loss on the record.
- Out of money, wrong hour or wrong vehicle is never a fail: the friend pays, the clock jumps, the vehicle is lent.
- During a mission the HUD goes quiet: no radio text, no ride app, partner messages out of the way (`hud-messages.md`).
- New NPC behaviour or dialogue decides on Beehave and Dialogue Manager first; default not used outside the police and authored branching scenes.

## 8. Characters

**Characters are real-feeling Warszawiacy as affectionate types, with invented first names, short warm lines in Polish with English under them, and no real person's likeness.**

| Group | Who | Role |
| --- | --- | --- |
| The six friends | Kebabulo (food streamer, "jak z Berlina"), Kuba (signs you up without asking), Bartek (TESŁO at 3 %), Darek "Bawarka" (knows a guy), Mati (the rave), Szymek ("woda ciepła") | One story chapter each; seen again at a napkin place |
| The Six | Janusz z Paszatem, Słoik z Radomia, Bulwar Bartek, Seba z Pragi, Taksiarz Zbyszek, Mordor Mike | Street-race rivals with their own cars and lines |
| Hub hosts | Mirek (garage on Twarda), Pani Gienia and Hubert (beer pong), the Smoła door | Always there, never a chapter |
| The city's types | Police and city guards, bouncers, runners, cyclists, dog people, couriers, taxi drivers, fans, the wellness circles | Lines and behaviour, not names |

**How they reach you:** the phone. Friends write on **COTAM** (a WhatsApp-style messenger parody) and call; rides come through **ŁUBER**; food through **GŁODNO**. One friend rings at a time. Kebabulo's car, the Porsza, is a grey 911-style coupe with no badges.

**Portraits** are pixel art (made with Codex; PixelLab retired 2026-12-10), one look across the cast. Kebabulo's on-screen name is Kebabulo everywhere; data ids stay `mrozulo`.

## 9. Economy, garage and cars

**Two currencies: złoty buys things, respect opens things; ordinary jobs pay about 1,200 zł an hour and the main line about 1,400 zł, so a player who finishes it can buy most cars below the top.** Pay is in `docs/design/pay-tables.md`; the garage in `docs/design/garage-and-cars.md`.

| Activity | zł/min | respect/min |
| --- | ---: | ---: |
| Kebab | 17 | 3 |
| Słoiki, all 6 jars | 42 | 6 |
| ŁUBER, 5 stars | 12 | 6 |
| Rescue | 17 | 8 |
| Rival, first win | 14 | 24 |
| Rival, rematch | 14 to 72 | 5 |

**Warsztat u Mirka** on Twarda, about 600 m from the start, is a real-looking car service with cars around it. Ten parody cars, each driving its own way (turn, steering lag, tail slide, bite, pull, engine note):

| Car | Price | Class | Gate |
| --- | ---: | --- | --- |
| Striped hatch | free | D | start |
| FSŁ Bolonez Karo | 300 zł | D | |
| Paszat B5 TDI | 600 zł | C | |
| Madża Mjata | 800 zł | C | |
| Kadilak Bruhem | 900 zł | C | |
| Tojota GieR 86 | 1,200 zł | B | |
| Ołdi TT (8J, active spoiler) | 1,500 zł | A | |
| Porsza 911 Kaczy Ogon | 2,000 zł | A | 340 respect |
| Bawarka Darka | 2,500 zł | A | gold in the night drag gives it free |
| Lambordżini Mruczelago | 4,000 zł | A | 640 respect |

**Upgrades:** tyres and engine at three levels (100 to 320 zł), the Kebab Boost nitro kit (350 zł, 2 bottles), GT wing (250 zł), underglow (300 zł), eight paints (1,630 zł in all; some unlocked by eggs and Syrenki). Race classes keep a Lambordżini out of a D race.

**Respect** comes from finding places (+5), districts (+10), jobs, chapters and rivals (+100 first win, +20 rematch). It opens the top cars and is the city's way of saying you belong.

**After the beta: Od słoika do Złotej** (`docs/design/city-economy.md`, plan only). Rent a kawalerka, open businesses (a kebab, a matcha bar, a running club, a Żabka parody that runs at a loss), earn passively, end up in Złota 44. Style tips on rides and traffic-light challenges come first.

## 10. Art, UI and audio direction

**The look is the real city in a clean low-poly miniature, with a vaporwave night; the screen stays quiet so the city is what you see.**

**Art.** Buildings read as the real ones at the driving zoom: shape from the 3D view first, then the real bay rhythm, balconies and three colours from photos (`docs/design/facade-kit.md`). Signs, neons and shop fronts use a Polish uppercase pixel font. Portraits and 2D art are pixel art. The logo and end card are synthwave.

**UI.** One kit (`ui_kit.gd`, `docs/design/ui-kit.md`): dark cards, one gold action per card, Polish over English.

- Driving screen: the minimap with the active pin and its dotted route, an edge arrow, the touch controls, the nitro disc.
- The phone: COTAM, ŁUBER, GŁODNO, the radio, the map, QUESTS.
- The full map: the tracked quest, filters, "?" marks.
- MOJA WARSZAWA: the napkin first, then the collections.
- Hints are eight words at most and never pause the game (`onboarding-hints.md`).
- The message director limits what the HUD says during missions (`hud-messages.md`).

**Audio.** Music only for now, no voices (F, 2026-11-02). Original instrumentals on the radio:

| Station | Frequency | Sound | Beta |
| --- | --- | --- | --- |
| KEBAB FM | 87,3 | vaporwave | on |
| MORDOR FM | 108,8 | minimal techno | on |
| RONDO FM | 86,6 | | hidden |
| PÓŁNOC FM | 86,0 | late-night, a host later | hidden |

Each car has its own engine note. Voices, jingles and the announcer are planned in `docs/design/sound.md`.

## 11. Tone and content rules

**The humour is affectionate: the joke is the hype, never the people.** Every word on screen goes through the warsaw-tone skill; parodies follow `docs/design/parodies.md`.

- **Language.** On-screen text in Polish with English under it.
- **Near-miss parodies.** A local recognises the brand at once, but it is clearly changed: a letter, a number, a pun (Level 27 becomes Level 26; Uber becomes ŁUBER; WhatsApp becomes COTAM). Never the real name, logo or its colours together. `data/brand_denylist.json` blocks real names.
- **Real places, real names.** Streets, squares, landmarks and cinemas keep their names.
- **No real private people,** no likeness of real people, no song lyrics or artists' names.
- **Off limits:** politics, nationality, religion, disability, tragedies played for laughs, drugs or drunk driving. The player is always the sober driver.
- **Trends.** A trend is a verb only if it will still be true in two years; fads stay signs and one-line jokes.
- **Landmarks from photos.** Every model is built against photos and the 3D view, the whole block, never a simplified form.

## 12. Release, analytics and marketing

**The game is free forever with no monetisation; success is measured in players who start an activity and come back.**

| Topic | Decision |
| --- | --- |
| Price and money | Free, no ads, no purchases, no account, offline |
| Licence | Source-available, non-commercial (F, 2026-11-06) |
| Beta | Build 18: iOS TestFlight external beta, Google Play open testing (2 Dec 2026). Age rating ignored for the beta |
| Devices to hold | iPhone 16 Pro Max at 60 fps, Samsung A56 at 40 fps; iPhone 11 and Nothing as low ends |
| Analytics | Anonymous PostHog stats, off in Settings. To add before release: error tracking and crash-on-next-launch, the onboarding funnel, calls, map opens, settings, fps and hitches by district |
| Story funnel events | `call`, `chapter_done`, `experience`, `next_card` |
| Next milestone | A high-quality central-Warsaw demo on the iPhone (`docs/DEMO.md`), then v1.0, then a Mac version |
| Marketing | Site aroundwarsaw.app, TikTok, Instagram ("Warsaw as you have never played it"), vertical reels shot in the game, a trailer. Hook: "GTA 2, but cozy, in real Warsaw" (words only, see section 1 positioning) |

**Targets for the next 28 players** (counts, not percentages): an activity started by 17 (was 10), the first call taken by 20, the napkin in hand for 14, median session 3 min (was 1.8).

## 13. Design backlog

**These are the open design decisions and the ideas not started; each decision has a default already built or planned, so nothing waits on an answer.** Smaller parked questions live in `docs/QUESTIONS.md`; build order lives in `docs/ROADMAP.md`.

**Decisions for F**

| Question | Default today |
| --- | --- |
| On-screen language: Polish with English under it (CLAUDE.md), or English only (a note of 3 Dec says "Game English")? | Polish with English |
| A "history mode": tap a landmark, see its story? | Not built; the then cards and KASETA cover it |
| Drift quest: a 1.5 s wide establishing shot of the stadium on entry? | Not built |
| Should the edge arrow follow the road instead of pointing straight at the target? | Straight |
| Beer pong stakes against difficulty (Hubert hardest, Gienia pays 150 zł) | As built |
| Do świtu: how often the tip pays, how hard the third round is | As built |
| Krakowskie's Christmas chandeliers all year or winter only? | All year |
| Old asks still open: rooftop quest, Powiśle bar names, race meets, seasons S0 | Not started |

**Ideas not started** (in rough order of fit with the pillars):

1. Office-chair race PR 2 and PR 3 (F asked to finish it, 3 Dec).
2. Side quests from the trends: Biały kruk (vinyl tour), Kawowy rave o świcie, Kolejka po matchę, Zając (run club), Para buch (sauna).
3. DZIŚ W WARSZAWIE (three lines picked for the real day) and a weekly card of seven boxes that never resets.
4. "Become a boar" quest; a kebab-making minigame; Dym u Senatorka (shisha night).
5. The story's interludes: the wrong-number grandmother, the selfie, TESŁO still at 3 %, the kebab on the roof.
6. The city economy (Od słoika do Złotej), style tips and traffic-light challenges.
7. Seasons and real weather; voices, jingles and an announcer on the radio.
8. A fountain park by the Vistula (outside today's map).

**Related documents:** [`docs/TECHNICAL_DESIGN.md`](TECHNICAL_DESIGN.md) and [`docs/TECH_BACKLOG.md`](TECH_BACKLOG.md), `docs/architecture/README.md`, the [UI kit](https://claude.ai/artifact/NgjMk7bJM4KyWhVkRQHWnq), [First hour for the beta](https://claude.ai/artifact/Sm7zqPe8sSBJaMC2M8xhNu), the [Drive and Hustle brief](https://claude.ai/artifact/NR9RQ95srALR6rZ8GSF49h).

## Sources

The structure follows common GDD practice: a short master document that starts from a one-page overview and pillars, stays living, and links to feature docs for detail.

- [GDD structure and formatting guidelines](https://gamedesignskills.com/game-design/gdd-structure-formatting-guidelines/), Game Design Skills
- [Game design document](https://en.wikipedia.org/wiki/Game_design_document), Wikipedia
- [Game design document template](https://www.nuclino.com/articles/game-design-document-template), Nuclino
