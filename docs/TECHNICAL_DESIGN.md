# Around Warsaw: technical design

As of 1 January 2027, checked against the code on main `c9676d05`. Work that is not on main yet is
marked **in progress**.

This page says how the game is built. What the player gets is in the
[core design](https://claude.ai/artifact/KyiGE7BN8eZNBhmxe5g2G3) and the [game design document](GDD.md).
The detail of each area is in [`docs/architecture/`](architecture/README.md), and the reasons behind the
big choices are in the [decision records](architecture/decisions.md). The shared copy of this page is
[here](https://claude.ai/artifact/SCkbYF6hgYTdgXKHiFeSpc).

## 1. In short

- One Godot game for iPhone and Android. The city is prepared in advance from open map data.
- A new player drives with the camera **behind the car**. The views from above and from inside are one tap away.
- The phone sets the limits: frame time and memory at start.
- Nearly all code is written by AI agents in parallel, so rules are held by scripts, not by habit.

## 2. Platforms and tools

| Platform | Minimum | Reference phones | Frame rate goal |
| --- | --- | --- | --- |
| iPhone (Metal) | iOS 16 | iPhone 16 Pro Max, iPhone 11 | 60 on the 16 Pro Max |
| Android (Vulkan) | Android 7 (API 24) | Samsung A56, Nothing Phone 1 | 40 on the A56 |

Engine: Godot 4.7.2, Mobile renderer, GDScript with static types. Map tools: Python. Add-ons and their
licences: [ADDONS.md](ADDONS.md). Landscape only; touch, gamepad, and keyboard on a Mac.

## 3. How the program is put together

```
open map data ─► Python tools ─► game/map (committed) ─► 512 m squares ("sectors") ─► prebuilt city
boot.gd (title) ─► main.gd (creates every system, connects them, runs each frame)
  City        map_builder, sector_streamer, landmarks, places
  Life        traffic, trams, trains, buses, police, walkers, crowds
  Player      car, helicopter, boat, controls, cameras
  Activities  one base class and one director: missions, jobs, races, quests
  Feedback    hud, messages, dialogue, radio, sounds, both maps
  Progress    wallet (the save), garage, anonymous statistics
  Look        time of day, weather, graphics levels, shaders
```

- `main.gd` hands each system what it needs. No system looks another one up.
- Each decision has one owner. Before adding anything, read [extending.md](architecture/extending.md).
- Rules and numbers sit in small scripts and data files, so a check can test them without the city.
- Cars move along a graph of lanes. Crowds are many copies of one shared shape, which costs little.
- The save is one file with one owner, written safely with a spare copy.

## 4. The city

**Preparing it.** Python tools turn OpenStreetMap and Polish survey data into `game/map/`. The tools
then cut the city into sectors, and Godot builds each one once and saves it (the "bake").

- The committed map cannot be rebuilt from raw data, so it changes only by small repeatable steps.
- Derived map files are never committed.
- The city is built two ways: at run time on a Mac, and prebuilt on phones. Both must give the same city.

**Map batches.** Several changes that need a new bake are joined, baked once and measured once on
phones, with a switch for each part. The bake and the phone time are shared by everyone, so this is
cheaper than one run per change.

## 5. Graphics per camera view

There are three views: above, behind the car (the default for new players) and inside it. Each graphics
level (Low, Medium, High, Ultra, Max) has its own numbers for the two street views, because they see much
farther down a road. The numbers are in `game/scripts/tiers.gd`.

| Behind and inside | Low | Medium | High | Ultra | Max |
| --- | --- | --- | --- | --- | --- |
| How far you see | 140 m | 170 m | 300 m | 380 m | 440 m |
| People drawn up to | 90 m | 110 m | 110 m | 140 m | 200 m |
| Parked cars drawn up to | 110 m | 130 m | 130 m | 170 m | 260 m |

- Low has no shadows and no real headlight at night, which keeps night driving smooth on weak phones.
- A fallback called Blocks, plainer than Low, is for phones that cannot hold Low.
- "Auto" picks the level for the phone. While driving, the game trims traffic and decoration if frames run late.
- A few shared materials draw the whole city. Time of day and weather reach all of them from one place.
- Some older Android graphics chips fail on a long shader without any error. They get a lighter copy,
  and only a run on the Nothing Phone proves it works.

## 6. Loading and memory at start

The game shows the title first and prepares the city behind it. Sector files and scripts are read
alongside the build, and Android gets its shaders already translated.

Measured on phones on 31 December and 1 January, icon to "tap to drive":

| Phone | First start, before and after | Later starts, before and after |
| --- | --- | --- |
| Nothing Phone 1 | 82 s → 55 s | 40 to 44 s → 38 to 39 s |
| Samsung A56 | 63 s → 42 s | 35 s → 32 s |

**Memory budget.** Godot holds every script loaded at start in memory while it compiles them. Too much
of that once made Android kill the game at launch. The check `check_load_memory` fails above **800 MB**
(measured in the engine, not on a phone).

- Main stands at 773 MB, and the next map batch alone would take it to 799 MB.
- **In progress:** nine activities are read later, which brings it to 720 MB ([PR 2343](https://github.com/LubomirOlshansky/HotelWarszawianka/pull/2343)).
- A change that adds more than 2 MB has to cut as much elsewhere. Map data in JSON does not count.

## 7. Speed limits per phone

Two kinds of limit exist.

**Floors, in the repo** (`tools/phone_bench.json`). A test drive on a phone fails below these:

| Phone and level | Average frames a second | Slowest 1 % |
| --- | --- | --- |
| iPhone 16 Pro Max, Auto (Ultra) | 55 | 40 |
| iPhone 11, High | 55 | 36 |
| Samsung A56, Auto (High) | 38 | 15 |
| Nothing Phone 1, Auto (Low) | 22 | 8 |

**Targets for the joined game**, behind the car with traffic and rain, set for the open test. Each is
"typical frame / slow frame" in milliseconds (lower is better):

| Phone | Limit | One map batch may add |
| --- | --- | --- |
| Samsung A56, High | 15 / 25 ms | 0.25 ms to the typical frame |
| Nothing Phone 1, Low | 21 / 33 ms | 1.0 ms to the slow frame |
| iPhone 11 | not worse than before | |

What costs most is the number of separate things drawn and the script work per frame, not triangles.

## 8. Checks, merging and builds

- **Checks.** Each rule has a script (`game/tools/check_*.gd`). `tools/verify.sh` runs them.
- **Gate.** Every pull request runs the ones its change needs on GitHub; main accepts nothing without a green `gate`.
- **Audit.** Changes to the map, shaders, speed, the save, platforms or CI also need a second agent's OK.
- **Every night** the long drives run, and the game is started on the same release engine players get.
- **Crooked check and play test.** Every visible change is looked over by an agent that did not make it,
  and played in the real game ([QUALITY-GATES.md](QUALITY-GATES.md)).
- **Store builds.** GitHub bakes the city and builds both apps; F's Mac signs and uploads them
  ([build-train.md](build-train.md)). Builds are made only when F asks. The latest is build 27 (28 December).
- **Test apps for the phones.** **In progress:** GitHub builds the Android test app of any commit, so the
  Mac only installs and measures ([PR 2344](https://github.com/LubomirOlshansky/HotelWarszawianka/pull/2344)).
- The repo is public. Keys, personal data, reference photos and Google imagery never go in.

## 9. Open work and risks

**In progress until 3 January**: the next map batches (parked cars, house fronts, ground floors),
vehicles shaped for the view behind the car, and easier steering in that view. The order is in the plan
(`aw-72h/plan/PLAN-v4.md` in the project's files, not in the repo). Street race leagues are planned now
and built after 7 January.

| Risk | What holds it today |
| --- | --- |
| A fault only a phone shows | Phone runs for each map batch, sector weight limit in CI |
| Shaders failing on older Android chips | A lighter copy, a size check, a Nothing Phone run |
| Bridges, tunnels and ramps: the car snags or falls | Fixes place by place; there is no single owner of heights yet |
| The map cannot take fresh data | Changes by small steps only |
| A script error closes a released app silently | Nightly release run, crash context in statistics |
| Big files slow every change (`main.gd`, `map_builder.gd`) | Size limits that may not grow |

Older technical work, ranked in early December and not re-checked since, is in
[TECH_BACKLOG.md](TECH_BACKLOG.md).
