# Research: small scenes tied to a place (2026-12-23)

For [docs/design/place-scenes.md](../design/place-scenes.md). Adds to
[2026-12-22-eventful-drives.md](2026-12-22-eventful-drives.md), which covers events on the way from A to B.

## Question

- Player problem (F, 23 Dec): the city should always have something going on. The small scenes made for the still-shot reels (a wedding, balloons, a piano, a kite) should also happen when the player drives up.
- Today: fixed life at a few places (`norblin_life.gd`, `kladka_life.gd`, `boulevard_life.gd`, each its own script), events on the player's way (`crash_scenes.gd`, `pavement_scenes.gd`), and the reel rig (`still_reel.gd`, PR #1960), which plays a data file but only for videos.
- Limits: a small car seen from above on a phone, 5 to 7 seconds to read a scene, +0.25 ms on the Samsung A56, one developer, usage split into small steps.
- Must decide: one format or two, when a scene starts and stops, what a car does to it, how it stays fresh, how a quest borrows it.

## What we measured (cloud CPU, headless, 23 Dec, PR #1960 at its branch head)

| | Per frame |
| --- | --- |
| Karowa's reel cast as the rig plays it (108 figures, every pose computed from the file) | 0.54 to 0.65 ms |
| The same kind of motion computed once and played back: one scene of 12 figures, copied to the drawing buffer | 0.00015 ms |
| Asking each of those 12 whether the player's car is close | 0.0009 ms |

Headless sends the buffer nowhere, so the drawing side is not in these numbers. A phone is several times
slower than this CPU. Ground heights were left out. The finding: the reel's language can be shared, its whole cast at once
cannot. One scene of 12 costs about 0.05 ms each time it is computed.

## What others do

- **A place is a row of data.** A GTA spawn point carries a type, a group, a probability, start and end hours, a radius and a time until the person leaves ([Sollumz modding docs](https://docs.sollumz.org/documentation/archetype-definition.ytyp/archetype-extensions)). GTA IV's table is the same idea ([GTA Wiki](https://grandtheftwiki.com/Scenarios.dat)). [medium: made by modders from the files]
- **Placed out of sight, and tied to the story's phase.** The Witcher 3's editor sets the distance at which people appear and vanish, has a "hidden spawn" that only appears outside the camera's view, and switches the same people between named story phases ([REDkit docs](https://redkitwiki.cdprojektred.com/community+editor.htm)). [strong]
- **The scene knows roles, not people.** Skyrim's scenes name roles that are filled when they start, so one scene serves any inn ([Creation Kit wiki](https://ck.uesp.net/wiki/Radiant_Story)). [strong]
- **Hand-placed attractors, reactions in a table.** Watch Dogs 2 places activities by hand and reads who reacts how from a spreadsheet ([Game Developer](https://gamedeveloper.com/design/how-spreadsheets-power-civilian-ai-in-watch-dogs-2)). [strong]
- **Small finds keep a journey from getting dull.** A Short Hike's maker, on "Where's Waldo" moments ([GamesRadar](https://www.gamesradar.com/games/open-world/a-short-hike-dev-says-wheres-waldo-moments-like-zelda-breath-of-the-wilds-korok-seeds-help-to-stop-you-getting-too-bored-when-traveling-around-in-open-world-games)). [strong for intent]

## What worked and what failed for them

- **One generic panic breaks a scene.** In The Witcher 3 "drop what you hold and flee" made mothers drop their babies ([PC Gamer](https://www.pcgamer.com/games/the-witcher/witcher-3-designer-says-it-wasnt-easy-to-convince-players-its-npc-simulation-wasnt-just-fakery-people-nowadays-are-interested-in-those-kinds-of-details-and-it-really-came-to-haunt-us/)). Each prop needs its own answer. [strong]
- **The repeated line is what people remember.** One writer heard the same Cyberpunk noodle-stand talk "probably fifty times" ([PC Gamer](https://www.pcgamer.com/the-more-time-i-spend-in-cyberpunk-2077s-world-the-less-i-believe-in-it)); a Red Dead 2 player: "the same exact events over and over" ([Steam](https://steamcommunity.com/app/1174180/discussions/0/601895327555927593)). [one writer, one thread]
- **A reset can be part of the fun.** Untitled Goose Game sends people back to their routine on purpose ([Game Developer](https://gamedeveloper.com/design/behind-the-honk-an-i-untitled-goose-game-i-q-a)). [strong]
- **Don't promise more than there is.** In Hidden Folks one door that opened made players try every door ([Game Developer](https://gamedeveloper.com/design/building-thousands-of-tiny-interactions-into-i-hidden-folks-i-)). [strong]
- **Cheap far, dear near.** Hitman's crowd people are three-state machines and become full characters only when needed ([Game Developer](https://gamedeveloper.com/design/the-ai-of-hitman-2016-)). [strong]

Not found: published rest times between repeats, how any game ends a scene that a player's car hits, or a
source on using one scene both in the game and in a trailer. Those three are our own design and need the pilot.

## What fits us

| Option | What the player feels | Agent-days | Risk |
| --- | --- | --- | --- |
| A. The reel rig switched on in the game | the reel, alive | 1 | far over the phone limit; the cars ignore traffic; people walk through the player |
| B. A script per place, as at Norblin | good places | 1.5 to 2 each | every place is a new script and a new cost; reels and quests cannot reuse it |
| C. One language, short clips: the reel and the game play the same small scenes, the game lets them react | the same scenes, and they answer the car | 4.5 to the first decision, then about 0.5 to 1 a place | the pilot must prove the phone cost and that a scene reads from the driving camera |

## Recommendation

C. The language exists and the next places are written in it anyway, so each reel place pays for its city scenes.
