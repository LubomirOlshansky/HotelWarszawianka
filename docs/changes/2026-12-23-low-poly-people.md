- Runners, cyclists, walkers, couriers, scooters and mopeds have new low-poly figures with knees, elbows and round wheels on Ultra and Max, and dress differently: caps, beanies, scarves, coats, packs, helmets, red and green bikes.
- Running and cycling clubs dress differently and move in loose groups, pairs and alone, no longer in one block.

## Backlog
- fixed: the running and cycling clubs, city bikes, e-scooters, mopeds, motorbikes, couriers, corn scooters and walkers were plain boxes
- found: `run: boot` also counts 24 leftover engine objects now and then on main itself (limit 23, tech-debt TD-22), so it can go red by chance
- found: a Pędzik courier's and a moped rider's wheels turn only in reels (`--film-riders`), not in the game
- found: the new figures cost the A56 1.5 ms of GPU at High for 0.22 M triangles; lighter ones far from the camera or out of the shadow pass could bring them to High

## Evidence
`figure_detail.gd` swaps the mesh (and for runners and riders the material) of the MultiMeshes that already
draw them, from Ultra up (`tiers.gd` `fine_people`). Same place, day, 39 walkers and two clubs in view
(`--at=276,-836 --probe`, cloud, old = `--gfx=fine_people=off`):

| | box figures | new figures |
|---|---|---|
| draw calls (main / shadow) | 106 (70 / 35) | 106 (70 / 35) |
| triangles, all passes | 0.85 M | 1.06 M |
| scripts | 12.2 ms | 13.1 ms (noise: 12.9 and 12.7 in the run before) |
| game loop, median | 2.69 ms | 2.82 ms |

Galaxy A56, the same view at High, main / new figures / the head with them off: GPU 8.68 / 10.20 / 8.74 ms,
frame 12.51 / 13.61 / 12.52 ms, draw calls 164 each, triangles 0.54 / 0.76 / 0.54 M. That is over the +0.25 ms
limit, so High keeps the boxes and the figures start at Ultra. The figures are worked out on a worker thread (240 ms of work in
the cloud) and reach the renderer one a frame (under 0.8 ms each).
Close-ups: `xvfb-run -a godot --path game --resolution 2400x1000 --script res://tools/film_riders_sheet.gd -- --out=DIR`
