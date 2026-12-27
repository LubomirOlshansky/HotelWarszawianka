- New graphics level "Klocki / Blocks" for very weak phones: Warsaw built of cubes, with a coarse pixel picture. Pick it in the graphics settings; phones that can't play Low at all (under about 15 fps) get it by themselves.
- A little less work for the phone on every graphics level when few people are on the pavements.

## Backlog
- fixed: pedestrians' 143 slots all went through the graphics chip though only 10 to 40 people were out (25,700 triangles in every picture)
- fixed: Auto's blocks have a way back (three calm sessions, then Low; one more try a build), and the choice is saved as Low plus its own key, so an older build doesn't read it as Max
- found: the sector streamer tests all 120 sectors every frame (0.3 to 0.7 ms on a desktop), also when the car stands still
- found: long-haul lorries don't come at the Blocks level: their twelve pairs of cab and trailer share one mesh, which cubes can't take apart
- found: the view census (`--probe`) now lists triangles by kind, for the next pass of this sort

## Evidence

Bench, prebuilt city, day, 1200 x 540, software renderer (a relative hint only; the phone's numbers come from the phone):

| | Low | Blocks |
|---|---|---|
| frame | 108.20 ms | 64.05 ms |
| main pass triangles | 0.42 M | 0.26 M |
| video memory | 452 MB | 348 MB |

After F's critique the houses got flat walls, one colour each, real windows and plain roofs. Against the version before,
measured one after the other on the same machine: 69.9 to 75.8 ms a frame, the same 48 draws, 0.26 to 0.28 M triangles in
view (8 % fewer in the whole city), 15.2 MB of block files.

On a Nothing Phone 1 (Adreno 642L, e6d38689, before that critique, car standing, 90 s), no shader link errors:

| | Low, day | Blocks, day | Blocks, night |
|---|---|---|---|
| fps | 31.8 | 58.6 (the screen's 60 Hz) | 58.7 |
| graphics chip | 19.7 ms | 5.1 ms | 5.2 ms |
| scripts | 14.8 ms | 9.4 ms | 9.4 ms |
