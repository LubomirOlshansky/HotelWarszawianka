- Runners, cyclists, walkers, couriers, scooters and mopeds have new low-poly figures with knees, elbows and round wheels on High, Ultra and Max, and dress differently: caps, beanies, scarves, coats, packs, helmets, red and green bikes.
- Running and cycling clubs dress differently and move in loose groups, pairs and alone, no longer in one block.

## Backlog
- fixed: the running and cycling clubs, city bikes, e-scooters, mopeds, motorbikes, couriers, corn scooters and walkers were plain boxes
- found: `run: boot` also counts 24 leftover engine objects now and then on main itself (limit 23, tech-debt TD-22), so it can go red by chance
- found: a Pędzik courier's and a moped rider's wheels turn only in reels (`--film-riders`), not in the game

## Evidence
`figure_detail.gd` swaps the mesh (and for runners and riders the material) of the MultiMeshes that already
draw them, from High up (`tiers.gd` `fine_people`). Same place, High, day, 39 walkers and two clubs in view
(`--at=276,-836 --probe`, cloud, old = `--gfx=fine_people=off`):

| | box figures | new figures |
|---|---|---|
| draw calls (main / shadow) | 106 (70 / 35) | 106 (70 / 35) |
| triangles, all passes | 0.85 M | 1.06 M |
| scripts | 12.2 ms | 13.1 ms (noise: 12.9 and 12.7 in the run before) |
| game loop, median | 2.69 ms | 2.82 ms |

Only a phone can show the triangles' cost: an A56 reading against main decides whether it goes into build 23; over
+0.25 ms `fine_people` moves up to Ultra. The figures are worked out on a worker thread (240 ms of work in
the cloud) and reach the renderer one a frame (under 0.8 ms each).
Close-ups: `xvfb-run -a godot --path game --resolution 2400x1000 --script res://tools/film_riders_sheet.gd -- --out=DIR`
