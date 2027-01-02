# Kukuryźnik: the e-scooter chaos (F, 2026-11-19)

F's ask: research the Polish meme and TikTok culture around KuKirin e-scooters and their riders,
then bring it into the game: scooters on bike lanes and streets, reckless riders, pedestrians
shouting and jumping out of the way, NPC lines, radio jokes and random chaotic encounters,
natural in the existing world. Built in `scripts/city_life.gd` (the riders), `scripts/pedestrians.gd`
(the leap), `data/dialogue.json` (the words), checked by `tools/check_kukuryznik.gd`.

## 1. The research (autumn 2026; reference only, nothing copied into the game)

- **Slang.** A reckless e-scooter rider is a *kukiriniarz* (also *kukiryniarz*, *kukuriniarz*);
  the scooter a *kukiryn*. From the KuKirin brand (formerly Kugoo Kirin) of fat-tyre scooters.
  naTemat: the word "sounds like a cartoon chicken's name". In the running for Młodzieżowe Słowo
  Roku 2026. Friends tease "Ty kukiriniarzu!". Not every owner is one (4funkids). Cousins:
  *surroniarz* (Sur-Ron e-motorbikes), *hulajnogarz*.
- **The look and the habits.** Fat tyres, LED strips, a speaker, two riders on one deck and wheelies.
  Short clips often show riders trying to show off. The game's cast is adults aged 25 to 45.
- **Warsaw lore.** The "Warsaw Mob" Telegram night rides through the centre that fled the police
  (TVN Warszawa, Sept 2025); a September 2026 clip on al. Prymasa Tysiąclecia of a scooter passing
  a car at 100 km/h ("Ja jadę sto na godzinę, a on jedzie dużo szybciej niż my", ~200k views in a
  day). The city's 12 km/h zones (Krakowskie Przedmieście, the boulevards, Złota, Zgoda, Bracka,
  Plac Centralny; scooter_zones.gd has four).
- Sources: rozrywka.spidersweb.pl, natemat.pl, hiro.pl, 4funkids.pl, miastons.pl, zajekubki.pl,
  bezprawnik.pl, auto-swiat.pl (both pieces), autoblog.spidersweb.pl. TikTok blocks automated
  reading: only clip titles were seen.

## 2. The parody

- **KUKURYŹNIK** (F's pick, 2026-11-19): the chicken-name joke plus the *kukuruźnik*, the An-2
  crop-duster biplane, which buzzes the same and "flies lower". Riders: *kukuryźniarze*. The real
  name (and Kugoo, and TikTok) is on `data/brand_denylist.json`.
- Look: a dark deck, fat tyres, a cyan glowing strip under the deck and a lamp (LIT_SIGN, so they
  read at night) and a magenta speaker. The adults have broad shoulders, a mix of caps, beards
  and bare heads, and an instance-coloured jacket.

## 3. What happens

| Gag | Where and when | Words |
| --- | --- | --- |
| Riders | 1 near the view 07-14, 4 from 14-22, 3 till midnight, 2 till 02:30; 35% on a road's kerb edge (the couriers' roads), 25% on footways, the rest on cycle paths; 20-29 km/h (36-54 until F, 2026-12-26: "they fly about too sharply"), braking for corners and turning round on a half circle at a path's end; 25% two on one deck, 15% of the solos on one wheel | - |
| Walkers leap | a rider's line 3 m ahead: walkers within 3.5 m (footway) or 1.6 m (beside a path or kerb) hop aside to the far side of their footway, the ones walking into him turn round | `kukuryznik_walker` (any; `zone` inside a 12 km/h zone), one shout per 18 s |
| Near miss | the car's path: he swerves or hops as a Pędzik does | `kukuryznik` `near_miss` |
| Overtake | a kerb rider within 16 m behind the car at 20-40 km/h going his way: the car's speed + 3 m/s (up to 50 km/h), past, his line; back to his speed 40 m on | `overtake` |
| Wipeout or phone call | A rider in sight can stop to film a wipeout or call home, work or the loan office. He rides on when the car comes within 6 m. | `gleba`, `mama` (the existing phone-call tag) |
| Kebab gang | at night, one stand in three (a new set each day): three riders standing by their scooters beside the kiosk | `gang` for a car rolling by under 25 km/h, once a minute |
| Kerb gang | Four to six scooters between 11:00 and 02:00, about every three minutes of driving when the street has room. The gang starts out of view ahead of the car. Every second gang rides toward it along the same kerb. | `mob`, `wrong_way` |
| Riding together | Separate 2.5–4.5 s weaves, staggered speed changes, one wheelie and one or two duos. A rider occasionally slows to make a circle where there is room. The gang brakes where its stretch of kerb ends. | — |
| Flying apart | At 12 km/h or more a hit separates the scooter from its rider or pair. Flight height scales from 0.8 to 2.4 m and travel from about 2 to 9 m up to 70 km/h. The landing checks shorten arcs near obstacles. Riders slide to a seated stop, get up, run back, shake a fist and ride on. | `fly_apart` |
| Bowling | Riders within 4 m brake. The nearest unqueued rider flubs the stop and can set off another fall. | `bowling` |
| KEBAB FM | once a rider was seen by the car, at most every 7 min, radio on | `radio_host` `kukuryznik`, `kukuryznik_mob` |

## 4. Cost

The corn MultiMesh holds 44 slots for solos, duos and the stand cast. Riding scooters occupy a
single slot and a separated solo or duo takes two or three slots. Box, lite and detailed tiers
share their look bits and the actor material. They use 360, 450 and 1,356 triangles per slot.
All pieces draw in the existing surface, with zero additional draws. Movement and pose updates use the existing 15 Hz mover step and render
interpolation. A gang's draw positions follow the step's acceleration between updates.
The street checks the gang schedule at 2 Hz. Route preparation happens at birth
and impact clearance is planned once per hit. The scooter bump has no car impulse or gameplay
penalty. Phone timing and the view from behind the car are checked with the two flags below.

- `--gangs=off` restores the four- or five-rider night column (22:30 to 02:00, ten minutes
  between groups) and the soft bump.
- `--gang-now` or `--gang-now=toward` stages a test gang 45 m ahead on a suitable kerb.
  `--gang-now=along` points it away. These try again every 25 s and can stage a gang in view.

## 5. Open

- The horn: a biplane buzz instead of a bell (a recorded sound; a paid generator needs F's yes).
