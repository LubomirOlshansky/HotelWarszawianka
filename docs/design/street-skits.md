# Street skits: many small funny scenes, picked at random (F, 2026-12-31)

F: "driving should be fun, something always happening", "more funny scenes and they are random",
"more random road works", "accidents where people argue". The camera behind the car (follow_camera.gd
VIEW_HIGH: 6.5 m up, 11.5 m back, 17 degrees down) becomes the default, so every scene is judged from there.

## 1. First the reason they are rare from behind (own PR, before any new scene)

All staged moments were built for the orthographic view from above. In the view behind the car:

- **Sight test.** `follow_camera.shows` walks the roof grid along the overhead camera's axis. Behind the car
  that axis is almost flat, so a house further back nearly always "covers" the point: the six scenes beside the
  kerb are refused (`pavement_scenes.is_free`) or never play their turn. Fix: walk from the point to the eye.
- **Placing out of sight.** `crash_scenes._hidden` asks for a place outside the frustum. On a straight street
  that means over 120 m (`LENS_SEEN`), but places are searched only 6 to 12 s ahead (50-100 m at 30 km/h).
  Fix: behind a house counts as out of sight; in a lens the search reaches to 160 m or more.
- **Seen too early.** A scene counts as seen, and its surprise's patience starts, the moment it is in the
  frustum, 120 m away and 10 pixels tall. Fix: a readable distance in a lens (people 55 m, cars 85 m).
- **The turn comes too late to watch.** The action starts 13-30 m away and leaves the picture beside the car
  about a second later. Fix: in a lens it starts about 4 s before the car arrives (25-55 m).

## 2. Skits as data

`scene_cast.gd` already plays a scene written as rows (people, things, loop, surprise, after, leaps out of the
car's way) but only at a fixed place. `crash_scenes.gd` already finds a place on the way, keeps the beat and
the memory. A new `street_skits.gd` joins them: a skit is one entry in `game/data/street_skits.json` in the
cast's format without `at` and `along`, plus

- `room`: `kerb` (the pavement strip, as pavement_scenes.gd finds it), `lane` (the kerb lane of a road with
  2+ lanes one way, as the fender bender), or `both`; its length and depth (m);
- `cars`: pooled traffic cars that stand in it (role, shape, livery, place, hazards), so +0 draw calls;
- `vary`: lists of paints, props, sizes and mirrored or not, drawn per occurrence; two or more surprises (`acts`) where cheap;
- `weight`, `hours`, `family` (what rests after it was seen).

New skits are then rows, a few props and lines in dialogue.json. Draw calls: 2 while one stands, 0 otherwise.

Astra's critique (31 Dec) put the ones with one big movement first and dropped two; measured afterwards: a strip
3.8 m deep fits 1.5 % of our street places, one 1.9 m deep and 6.4 m long fits 27 %. So every skit is built for the
small strip, or nobody meets it.

## 3. The first set (all in Polish with English; parodies only)

| # | Skit | Room | Loop, then surprise | Varies |
| --- | --- | --- | --- | --- |
| 1 | Dig in the pavement (exists) | kerb | as now, more often | crew size, what comes out of the hole |
| 2 | Road works in the kerb lane: barriers with lamps, arrow board, sand, digger, cones | lane | three lean on spades; one sees the player and all dig like mad | hole, pipe, "found" bathtub, nap in the barrow |
| 3 | Open manhole: cones round it, a helmeted head gives orders | kerb or lane | the head pops up and down like a mole, another head from the next cover | what he hands up |
| 6 | Two drivers nose to nose after a bump (existing scene, given gestures) | lane | they throw caps down, then hug or start again | paints, props, ending |
| 8 | Fruit stand run into, watermelons roll | kerb | melons roll, the seller chases one | melons, oranges, cabbages |
| 16 | Sofa stuck in a gateway | kerb | third man sits down on it and directs | sofa, wardrobe, bath |
| 17 | Stalled car pushed by two | lane | it starts and leaves without them | |
| 25 | Cars left anyhow at a parcel locker (SKRYTKOMAT) | kerb | the wrong door opens; parcel is bigger than the car | |
| 26 | Courier's van "only for a minute" | lane | parcel tower, or he runs back too late | liveries |
| 27 | Couriers with square bags: three compare one address | kerb | all run three ways | bag brands |
| 28 | Food car with a giant pizza or kebab on its roof, parked absurdly (on steps, on a lawn, across the pavement) | kerb | the topping wobbles, the driver holds it | pizza, kebab, pierogi |

## 4. Rules

As in eventful-drives.md section 2. Off in races, chases, story scenes, the first lesson; none within 35 m of a
place the player may be sent to; the lane kinds need a second lane free for the player and the traffic.
Same family not twice in 5 minutes, same surprise not twice in a session until all were seen.
Aim behind the car: a readable moment every 40-60 driving seconds; A56 at most +0.25 ms.
