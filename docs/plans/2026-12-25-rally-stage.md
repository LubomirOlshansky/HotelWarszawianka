# A rally stage on Karowa: the plan

Research: `docs/research/2026-12-25-rally-stage.md` (option 2). F's ask, 2026-12-25: a rally like our race from behind the car, a lent rally
car, rally mechanics, a spot to drive up to and a row in QUESTS, both views.

## What the player does (about 80-90 s)

1. A flag on both maps and a row in QUESTS under RACES. At the kerb of upper Karowa: circle, board, button RAJD / RALLY.
2. The offer: what it is, the way drawn. Fade, the player sits in the lent rally car at the start arch. 3-2-1.
3. Karowa from the top, a full circle round the red barrel on the crossroads, up, under the viaduct, the loop, over the viaduct, a circle and a half
   round the blue barrel at the top, all of it back down, finish where it began (1,383 m, a barrel to touch at each end).
4. Result: clock, penalties, what the fans gave, the final time against bronze, silver and gold. Again / other view / OK.

## Rules

- **Clock** plus **+3 s** for each barrel touched (once a visit). No fail state, no rivals.
- **Donut**: winding round the barrel is added up; a ring round it fills. The way on opens when it is full. Too far off: the arrow and the
  words point back to the barrel. The net angle counts, so a cut circle or one there and back is none.
- **Fans**: a slide over 15° held and long, or close to the barrel, earns a star; each takes 1 s off, said at once. At most one a circle and four in the bends. Hitting a fence empties the slide under way.
- **Pace notes**: a sign (arrow with the bend's shape, a number 1-5) about 2.3 s before each bend, in both views; none round a barrel, where the sign is
  how much of the circle is driven. Worked out from the way's own curvature when the stage is read.
- **Medals** (82, 95, 115 s) from the check's driver at seven levels of care: 100 s without one slide, 91 and 85 s a little braver, 72 s at best. Own times for each view.

## Handling (`rally_drive.gd`, pure numbers, no scene)

State is the nose's yaw rate and the velocity. Each step: the nose turns by steering (up to 2.7 rad/s, less with speed); the velocity turns
towards the nose no faster than grip / speed; past 46° the nose waits for the car (78° with the brake held while steering, which is the
handbrake). Let go of the steering and the nose comes back to the way the car goes. Gas pulls along the nose, sliding scrubs speed, so full lock with full gas settles
into a circle of about 5 m by itself. Under 3 m/s it is an ordinary car. car.gd asks it in one place when `car.rally` is set; not set, every line runs as today.
A headless check drives it: a donut holds its radius, a straight stays straight, letting go ends a slide in under a second, no spin past the cap.

## Owners

- `rally_stage.gd extends closed_course.gd`: the way as points with widths from `game/data/rally_stages.json`, progress kept in a window (both ways share the
  road), the two barrels, streets to shut found by the box of the stage.
- `rally_scene.gd extends closed_course_scene.gd`: fences in lengths, start arch, barrels, block spectators in one mesh a length, flood masts (lit faces, no
  lights).
- `rally.gd extends closed_race.gd`: the run. The fade, spot, veil, shut town, reset and lent view are the parent's. The parked cars by the blue barrel are put
  away through soft_things.gd.
- Lent car: `BORROWED` in car.gd as the tour bus, the body from show_cars.
- Texts: dialogue.json. Sounds: cheers and shouts of the reel, two of each.
- Snow and hour are the city's own. (Barbórka is a winter evening; asking for weather would touch every system.)

## Who sees it

Behind DEV's "races on the map" switch like the Koszyki race: F's words of 24 and 25 December are that races on the map and the view from behind are for our tests. F is asked
once, with the finished stage, whether players get it.

## Budget

At most +12 draw calls in view and no light; nothing per frame while no stage runs. Bench on Karowa before and after.

## Risks

- The donut camera from behind makes people sick: it looks along the ring's tangent, smoothed, and its turn is held under 100°/s.
- The deck and the road under it: heights always asked near the car's own (`drive_height`).
- The upper barrel stands 9 m from a house: ring 5.5 m, fence on the kerb, no spectators there.

## Checks

`check_rally.gd`: the way lies on roads and clear of walls, every fence off the way, the drive model's numbers, a whole headless run by a simple driver in both
views' logic (finish, both donuts), cars and town given back however it ends. Then the real game by touches and a break-it pass.

## What the critique changed (Opus, 2026-12-25)

Fifteen findings, all worked in: the rally runs beside the idle closed race with its own flag, buttons, row and words; heights come from the way itself, since the
viaduct lies over the road below; the metres are looked for in a window and stand still round a barrel; the stick is a wheel, not an aim, while the rally car
is driven; the braking help has no stop to aim for; the handling is one hook in car.gd, fed back with what the walls left; however a run ends the player is at
the start with their own car, out of any bay a parked car comes back to; the people near the road are gone but the traffic isn't trapped; Karowa's own scenes
wait; one large arrow instead of a list of notes; best times per view and per version of the stage, written once.
