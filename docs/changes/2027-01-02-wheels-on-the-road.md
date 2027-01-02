- Wheels stand on the road again: behind the car the street no longer covers the lowest part of every wheel, and cars and buses lean with a sloping street instead of sinking into it at one end.

## Backlog
- fixed: wheels sank into the ground (F, 2027-01-01)

## Evidence

Two causes.

1. The street lens draws the road 7 to 9 cm nearer than it lies (`LENS_LIFT`, which keeps the layers of the ground apart), so it lay over the lowest part of wheels, shoes, posts and hedges. The whole ground now lies lower by the same amount (`LENS_CLEAR`), in the city's, the old Adreno's and Blocks' ground shader and the footway marks of `building.gdshader`. Kerb stones keep their place: a stop's platform stands against them. `check_shader_ids.gd` guards that the road is never lifted more than the ground is lowered.
2. Traffic stood level at the height of its middle. On the map's streets 79 of 2,812 wheels of a car and 152 of a 12 m bus were more than 10 cm under the road; now 30 and 34, where the road bends within a vehicle's length. `traffic.gd` `road_lie` gives the lean along and across the road, `lane_graph.gd` `bank` the fall across it. `check_traffic_bodies.gd` measures it on the real map (verify step `trafficlevels`).
