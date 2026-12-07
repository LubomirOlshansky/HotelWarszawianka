# Wawa-life: a living Warsaw, kept simple

F, 2026-12-05: "make the city alive with random moments, like S.T.A.L.K.E.R.'s A-Life, but we are not
STALKER": road works, streets closed on some days, people gathering at popular places, the radio
telling what is happening in the city, news of what is new after an update, every phone in mind,
"not over-engineered". Plan doc (v2, F chose "Go, plan v2 order" on 2026-12-05):
https://claude.ai/artifact/3ef1qkNV4W6iimCKiJzadY. Critiques of the first drafts: Fable and Codex
Astra (both cut a new director and a catalogue file; copies in the project files, `living-city/`).

## 1. The idea in one paragraph

A living city is mostly small things at the right place and hour, and someone telling you about
them. The game already has much of it (section 3), but it runs at night, on some weekdays or in one
spot, and nothing points the player to it. Wawa-life connects what exists, adds gatherings, queues
and a few closures, and lets KEBAB FM's host be the town announcer. It adds **no director, no event
bus, no catalogue file and no off-screen simulation**: each piece goes to the owner that
`docs/architecture/extending.md` names.

## 2. Rules

- **The game clock, not the calendar.** Everything is scheduled by the game clock (`time_of_day.gd`
  `local_clock`: 30x, a new game starts Friday 14:00, a game day is 48 real minutes) by hour and
  weekday. The real date is read only for real holidays and seasons, as `event_day.gd` (11
  listopada) and `city_life.gd` (Fat Thursday) already do.
- **Cozy, not crime** (GDD section 1 test): it must look cozy in a 10-second clip. No crime,
  injuries, protests or politics.
- **Each owner answers for itself.** A happening's hours stay in its own script (`packs.gd`,
  `fans.gd`, `rave.gd`, `crowds.gd`). `city_now.gd` only asks them, and the radio and the map read
  its answer.
- **Timing numbers live in `data/pacing.json`** (the pacer, TD-3). Quiet during races, chases and
  the first minutes stays the shared `hushed` check of `road_life.gd` and `crash_scenes.gd`; jobs
  keep the city alive around them.
- **Phones**: gatherings and queues follow the existing people share (the quality level and the
  governor already scale it). Closures and news are the same on every phone. The far crowd ships
  only after its phone bench passes.

## 3. What already exists (and stays)

| Already in the game | Owner | In Wawa-life |
| --- | --- | --- |
| Ambulance and fire engine on a call, wedding convoy, Elka, "Zielone!" | `road_life.gd` | gaps to `pacing.json` (step 4) |
| Fender bender, taxi check, tow, courier on hazards, sobriety check | `crash_scenes.gd` | gaps to `pacing.json` (step 4) |
| Łuber GPS gags, crazy taxis and vans | `gps_moments.gd`, `crazy_drivers.gd` | as they are |
| Coffee rave (DJ Espresso at a COFFEECHAIR café), running clubs, peloton | `packs.gd` | the radio names today's café (step 1) |
| Coffee chain queues, the office rush | `crowds.gd` | more queues (step 2) |
| Fat Thursday's queue at Lukrownia | `city_life.gd` | the radio mentions it (step 1) |
| Football fans on match evenings | `fans.gd` | the radio mentions it (step 1) |
| Secret rave nights | `rave.gd` | the radio only hints (step 1) |
| 11 listopada crowd and closed streets | `event_day.gd` | the radio mentions it; its zone becomes the shared closure helper (step 6) |
| Boulevard, footbridge, Plac Zamkowy, Jarmark life; club queues; Nowy Świat terraces | `city_life.gd`, `crowds.gd` | as they are |

## 4. Steps (each one pull request)

| Step | What the player gets | Owner(s) | Phone cost |
| --- | --- | --- | --- |
| 0 | this page and the architecture rows | docs | none |
| 1 | **KEBAB FM says what is on now**: today's coffee rave café, a running club out, match evening, a rave hint, Fat Thursday, 11 listopada, the rush hour | `city_now.gd` (pure), `dialogue.gd` host slot, `dialogue.json` group `radio_city` | none |
| 2 | gatherings and new queues: Palma at Rondo de Gaulle'a, Powiśle boulevards, Plac Zbawiciela, Hala Koszyki, Pawilony, Plac Defilad | `crowds.gd` rows, people share | +0 draw calls |
| 3 | what's new on the radio after an update: 3-5 hand-written lines per release, each once | `data/whats_new.json`, `dialogue.gd`, `wallet.gd` (last build heard) | none |
| 4 | moment gaps into `pacing.json` and one shared spacing | `road_life.gd`, `crash_scenes.gd`, `gps_moments.gd`, pacer | none |
| 5 | rush hour and quiet nights | traffic share × tier × governor, after T2 (city-ai.md section 8) | fewer cars at night |
| 6 | shared closure helper (from `event_day.gd`) and the Nowy Świat + Krakowskie weekend promenade | `event_day.gd` zone, `lane_graph.distances_to(shut)`, `target_route.gd` | +1-2 draw calls there |
| 7 | road works from a baked list of safe sites | edge road works kit, a bake tool and its check | +1-2 near a site |
| 8 | small moments: tram breakdown, bus pulling out, water main, motorcade, film shoot, Sunday run | trams, buses, police pool, crowds | mostly +0 |
| P | far crowd: phone bench first (A56, iPhone 11, iPhone 16 Pro Max), ships only if it passes | a person-mesh MultiMesh per street group | measured |

## 5. Step 1 in detail: the radio's "what is on"

- `game/scripts/city_now.gd` (pure, static): `facts(hour, weekday, extra)` returns the public
  happenings on now, each `{id, tag, pl, en}` (`pl`/`en` fill `{what}` in the line), asking the
  owners' statics: `Packs.rave_venues` + `rave_count` (today's coffee rave café, named by its
  street), `Packs.club_on` (a running club out), `Fans.match_on`, `Rave.tease_on` (a hint only: the
  rave is secret), `Crowds.office_level` (the rush hour). `extra` carries what only a live node
  knows: Fat Thursday (`city_life.gd`), 11 listopada (`event_day.gd`).
- `dialogue.gd`: in a KEBAB FM host slot, with `CITY_CHANCE`, a fact not said in the last
  `CITY_MEMORY` host lines is read from `dialogue.json` group `radio_city` (the line made for its
  tag), `{what}` filled. Otherwise the slot is a joke as today. The host keeps his own gap (4-5 min).
- `main.gd` hands the dialogue the game clock, the city life node and the 11 listopada node on three lines it already has (its size band is full).
- Check `check_city_now.gd`: facts over synthetic clocks (Monday 8:30 has a café and the rush; Sunday
  4:00 has none; a match evening; the hint only on rave nights), and every tag has lines.
- Not in step 1: map marks (later, through the marker registry's group, if the radio proves out).
