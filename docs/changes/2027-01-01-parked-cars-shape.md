- Parked cars look like cars from behind the wheel: rounded wheels, a real cabin, bumpers, lamps and plates instead of a low box.

## Evidence

One shared mesh as before (`Models.parked_mesh()`), 32 to 174 triangles an outline, the same draws, collider and
paint codes. Each baked tile also keeps its rows on the CPU (64 bytes a car, `MapBuilder.PARKED_ROWS`), so a later
change can move a parked car without reading the batch back from the graphics chip.
