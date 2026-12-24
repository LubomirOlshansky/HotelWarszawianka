# Research: what keeps a drive across the city interesting (2026-12-22)

Adds to [2026-12-17-route-events.md](2026-12-17-route-events.md). The plan is
[docs/design/eventful-drives.md](../design/eventful-drives.md).

## Question

- Player problem (F): "we drive from A to B a lot; something should keep happening on the way, and you should feel Warsaw".
- Today: `road_life.gd`, `crash_scenes.gd`, `packs.gd`, `city_life.gd`, `traffic_manners.gd`, placed by `route_ahead.gd` and spaced by `road_rules.gd` (ADR-0021, ADR-0050).
- Limits: a small car seen from above on a phone, sessions of a few minutes, almost no spare traffic time on the A56, no more on-screen messages.
- Must decide: which events first, how often, and what stops them becoming noise.

## What we measured (main b05e2c1, 22 Dec)

`tools/street_sample.sh --headless --runtime --geometry-only`, High quality, Low traffic (a fresh save's
setting), 14 drives, 52 moving minutes: `--routes=marszalkowska,aleje --seeds=17,43 --seconds=300` at
`--hours=11:00,22:00`, and `--routes=hoza,powisle --seeds=17,43,71 --seconds=120` at 11:00. A bot follows a
fixed route. Nothing is rendered, so it counts what enters the view, not how it looks. Counts are the
report's `curated` ones; quiet time is on the same clock.

| Drive | Minutes | Staged big | Staged small | Clubs, convoys, scooter groups | All per minute | Longest quiet |
| --- | --- | --- | --- | --- | --- | --- |
| Marszałkowska + Aleje, 11:00 | 20 | 3 | 3 | 10 | 0.8 | 91-136 s |
| Marszałkowska + Aleje, 22:00 | 20 | 7 | 2 | 14 | 1.15 | 87-150 s |
| Hoża, 11:00 | 6 | 0 | 0 | 0 | 0 | the whole drive |
| Powiśle, 11:00 | 6 | 0 | 0 | 3 (the same club each run) | 0.5 | 117 s |

Correction, later on 22 Dec: the report's `curated` count leaves clubs and scooters out and counts the
walkers who jump out of the car's way, so the fifth column is not what its title says. Counted by family
on the same drives (`tools/street_beat.py`), staged moments per minute were 0.65 on the avenues, day and
night, and 0.5 on both Hoża and Powiśle.

- The target written on 12 Dec is 2-3 per minute and no quiet gap over 35 s.
- Roadside scenes need 2+ lanes one way on a tertiary or bigger road: 24 % of our street length has room for the small crash (59 m), 19 % for the others (81 m). The 64 % with a single lane can host none.
- Not counted: horns and lane changes, dogs, ordinary walkers, Łuber's GPS jokes, moped riders from PR #1734 (not merged). The bot does not crash and has no job running, so this says nothing about jams or a live delivery.

## What others do

- **Put it on the way.** Sleeping Dogs' team mapped the routes players take between missions and built the ambient encounters around them ([Game Developer, 2012](https://gamedeveloper.com/design/how-i-sleeping-dogs-i-tackles-open-world-design)). [strong]
- **A steady beat.** The Witcher 3's living-world design: "every forty seconds they should see something and focus on it"; a pack of deer counts ([TweakTown on noclip's film](https://www.tweaktown.com/news/59420/witcher-3s-40-second-rule-kept-players-engaged/index.html)). [strong]
- **The city has its own business.** GTA VI: traffic clogs, drivers run red lights and crash without you, others chase you in road rage; the reporter saw an armoured-car robbery, a scooter wipeout and fires in passing ([GamesBeat interview, 3 Dec 2026](https://gamesbeat.com/rockstars-rob-nelson-explains-how-gta-vi-became-a-living-world/)). "Every trip around the map feels like a new interaction could pop up" ([Destructoid, 18 Nov 2026](https://www.destructoid.com/reviews/grand-theft-auto-6-review/)). [strong for intent]
- **Joining is optional.** GTA V has 57 events; police chases, robberies and muggings can repeat, and you may help either side ([GTA Wiki](https://gta.wiki/w/Random_Events_in_GTA_V)). [medium]
- **Traffic as a toy.** Burnout Revenge let you shove same-way traffic, which "really changes everything" and helped newcomers ([designer diary, 2005](https://www.gamespot.com/articles/burnout-revenge-designer-diary-2/1100-6132331/)). [strong]

## What failed for them

- **Few types, repeated.** Spider-Man's crimes "offer the same few scenarios", each done many times ([The Next Web, 2018](https://thenextweb.com/news/marvels-spider-man-is-a-web-slinging-good-time-with-one-annoying-flaw)). GTA VI is reported to do the opposite: a scene you watched rests longer than one you drove past ([Timesaver, a commercial guide, 1 Dec 2026](https://timesaver.gg/blog/gta-6-random-events)). [weak source]
- **Icons for everything.** A Witcher 3 designer calls Skellige's question marks a mistake; the caches were meant as chance finds ([Nintendo Life, 2022](https://www.nintendolife.com/news/2022/07/witcher-3-dev-admits-he-overcrowded-one-map-with-too-many-points-of-interest)). [strong]
- **Getting in the way.** The same GTA VI review says it is "very easy to get distracted or hindered", and road rage once cost a checkpoint. [one critic]

Not found: published numbers for how often GTA stages an event, or for Mafia's and Driver's traffic.

## What fits us

| Option | What the player feels | Days | Risk |
| --- | --- | --- | --- |
| A. Turn the timers up only | the same ambulance and van, more often | 0.5 | repetition; side streets stay empty |
| B. A few new, readable events placed on the route, side streets included | something different on every trip | about 15 | placement and phone cost |
| C. GTA-style events with choices, cards and rewards | small missions on the way | 25+ | more messages on a screen a tester already calls busy |

## Recommendation

B, spaced by the owners' existing rules. No new director, no icons, no new messages.
