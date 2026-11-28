- Traffic now shows across the whole map: at Rondo Radosława, in Wola and along the map's north and south edges the cars were there but not drawn.

## Backlog
- fixed: after a map teleport to Rondo Radosława the traffic was invisible (F, 2026-11-28). Root cause: every traffic MultiMesh (and the police light pools) was culled by a fixed box that ended at x -2500 and z -1500; 1,048 of the 2,902 lane nodes lay outside it, so with the camera there the whole set was culled. The box is now the lane graph's own extent plus 60 m (traffic.gd `lanes_box`), and the teleport test checks every lane node and four new far targets (Rondo Radosława, Wola's west edge, the north and south edges).
- found: any fixed `custom_aabb` on a MultiMesh that moves over the map must come from the map's or the lane graph's extent; a grep finds no other undersized box today (trains.gd passengers and pedestrians.gd use ±6000 m, the rest are computed from their content).
