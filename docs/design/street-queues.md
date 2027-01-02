# Queues at clubs, cafés and kebab shops

F (2026-12-31): the main thing is that the game feels alive, and that something happens while you drive down a
street. A queue is the cheapest crowd that reads in two seconds from behind the car: a line of people, one
door, and a reason to look at the door.

## What the player meets

- By night a club: a doorman, red ropes, a line of people in dark clothes. Every 5.5 s the line moves up. The
  first one tries the door, comes out again and walks back along the line to its end.
- By day a café or a bakery with its board, by day and night a kebab shop.
- When the player comes near and sees it (either end of the line will do; while the radio's news is on the screen it
  waits up to 8 s for the speaking place), one of its surprises (one a visit):
  - club: a wild boar in a bow tie is on the list; a granny with a shopping trolley walks past everybody;
  - café: the baker carries out a croissant as wide as the door and everybody cheers; somebody leaves with a
    tower of doughnut boxes that nearly falls;
  - kebab: somebody eats a kebab as tall as they are, and nearly goes over with it. They stand there all the time,
    because at a stand with a delivery ring the order card comes first and the surprise may not.
- The line throws its arms up, then grumbles. Lines are short, Polish with English (`queue_club`, `queue_cafe`,
  `queue_kebab` in `dialogue.json`). In the rain umbrellas go up. People leap from a car, as in every scene.

## Where each thing lives

| What | Where |
| --- | --- |
| The places, kinds and gags | `game/data/place_scenes/queues.json` |
| A row into a scene, the moving line | `game/scripts/queue_cast.gd` |
| Waking, the surprise, talk, horn, sleep | `game/scripts/place_scenes.gd` (the owner of place scenes) |
| Ropes, boar, trolley, board, croissant, boxes, phone | `game/scripts/scene_props.gd`, sets `queue_club`, `queue_day` |
| Checks | `game/tools/check_place_scenes.gd` |

## A new queue

One row: `id`, `door` [x, z] on the pavement at the wall, `tail` the way the line runs, `out` from the wall to the
road, `n`, `kind`, `hours` (they may run over midnight), `gags`, and `instead` when `crowds.gd` already keeps people on
that pavement: they stand aside while the queue is there. The line takes 1.2 + 0.98 m a person along the
wall and 1.7 m out from it, 2.5 m at the door. Look for a wall with a real shop front, 4 m of pavement or more,
and nothing standing in that strip: trees, lamps, racks, stops, a delivery ring. Then run the check and look at
it from behind the car by day, by night and in the rain.

No real brands, no children, nobody real. No queue at a door the story uses.
