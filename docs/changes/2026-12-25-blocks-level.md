- New graphics level "Klocki / Blocks" for very weak phones: Warsaw built of cubes, with a coarse pixel picture. Pick it in the graphics settings; phones too weak for Low get it by themselves.
- A little less work for the phone on every graphics level when few people are on the pavements.

## Backlog
- fixed: pedestrians' 143 slots all went through the graphics chip though only 10 to 40 people were out (25,700 triangles in every picture)
- found: the sector streamer tests all 120 sectors every frame (0.3 to 0.7 ms on a desktop), also when the car stands still
- found: the view census (`--probe`) now lists triangles by kind, for the next pass of this sort

## Evidence

Bench, prebuilt city, day, 1200 x 540, software renderer (a relative hint only; the phone's numbers come from the phone):

| | Low | Blocks |
|---|---|---|
| frame | 108.20 ms | 64.05 ms |
| main pass triangles | 0.42 M | 0.26 M |
| video memory | 452 MB | 348 MB |
