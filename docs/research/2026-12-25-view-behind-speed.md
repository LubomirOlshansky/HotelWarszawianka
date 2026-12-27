# The view from behind the car on weaker phones

F, 2026-12-25: research and speed up the view from behind (follow_camera.gd VIEW_HIGH) for the different phones.

## 1. Question

- **Player problem**: none yet: the view is a DEV switch for F's own test and in no player's game (F, 2026-12-25). If it ever
  goes to players, about two thirds of the Android players of the last 14 days ran at Low or Medium, and Medium
  averaged 40 fps already from above.
- **Today**: A56 at High, standing by day: 60.5 fps from behind, 81.5 from above (24 Dec), about 4.3 ms a frame.
  Cloud bench, same level: 228 draw calls against 160, 1.25 M triangles against 0.99 M.
- **Limits**: one city for both views, no new detail or loss of landmarks, the look at High stays.

## 2. What others do

- **Subway Surfers City**: a separate, simpler path and resolution for each phone level, shader variants for each level,
  prewarmed; the skyline (260,000 vertices, 27 draw calls) became a flat mesh with moving textures; load on CPU
  and GPU decides how far things are drawn; 60 fps ([Unity](https://unity.com/resources/sybo-subway-surfers-city)).
- **Mali GPUs**: a shader that throws pixels away (`discard`) has to run in part before the GPU knows what it hides, and
  the work runs again for what is seen, so it can mean more work overall
  ([Arm](https://developer.arm.com/community/arm-community-blogs/b/mobile-graphics-and-gaming-blog/posts/immortalis-g925-the-fragment-prepass);
  written about the G625, G725 and G925, newer than the A56's).
- **#DRIVE**: 30 to 50 thousand vertices on screen, shadows painted on, 30 fps on weak phones; **Angry Birds Go!** drew
  only what each piece of track can see (sources in 2026-12-23-street-race-low-camera.md).

## 3. What fits us

- **Copy, built**: a version of the ground's and the houses' shaders for this view. The see-through holes round the car (the
  ghost, the deck ghost, the tunnel cut) never open behind the car, yet every pixel ran their tests and their `discard`.
- **Copy, built**: how far the lens sees and its shadows reach are now values of each quality level (tiers.gd
  `lens_sight`, `lens_shadow`).
- **Copy, built**: a shorter sight on weaker phones, 170 m at Medium (it was 230) and 140 m at Low (180); the haze already covers
  what goes. Cloud, Marszałkowska by day at Medium, 160 m against 230: 99 draw calls instead of 120, 0.69 M triangles instead
  of 0.84 M. High keeps 300 m: at 200 the far skyline is gone.
- **Built after this research** (docs/changes/2026-12-25-view-behind-no-stop.md): the view's shaders compiled ahead of time. The first switch to it in the cloud, with nothing
  saved from earlier runs, stopped the picture for 9 s before this work and 15 s with it (on the A56 7.7 s with it and no stop before).
- **Not now**: a stored list of what each street can see, or boxes that hide what is behind houses. Both need a new bake,
  and an open city has no fixed track.
- **Not do**: a flat painted skyline. The Palace and the towers are the point of the view.

## 4. What the phones say

Car standing at the start, day, clear, 60 s a run (150 s in the Nothing Phone's second) (release thread, 25 Dec). GPU ms in brackets.

| Phone, level | From above | From behind, before | From behind, now | With no `discard` at all (test) |
| --- | --- | --- | --- | --- |
| Galaxy A56, High (mean of 2) | 59.5 fps (14.4) | 49.8 fps (16.5) | 59.9 fps (13.0) | 67.5 fps (11.3) |
| Nothing Phone 1, Low (2 runs, last column 1) | 31.5 fps (19.9) | 30.2 fps (21.2) | 39.8 fps (15.5) | 42.8 fps (14.4) |

- At High only the shaders changed (same sight, same draw calls), so they alone give 10 fps on the A56. At Low the shorter sight is in the number too.
- The last column (`--gfx=lens_plain=2`) also drops the openings cut in landmark walls and looks wrong on some of them. A
  material of their own for those walls would give the rest of the city that speed.
- Not measured yet: driving, Medium in full, the iPhone 11.
- The picture is whole on both phones (looked at on their own screenshots). A still taken about 12 s after a `--notitle`
  start can be black: the city was not up yet.
