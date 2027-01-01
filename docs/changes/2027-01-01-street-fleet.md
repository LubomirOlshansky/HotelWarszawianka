- Behind the car, every vehicle now has a shaped low-poly body: taxis, vans, tow trucks, buses, lorries, police, ambulances, trams, motorbikes and couriers, with real lamps, plates and wheels.
- Trams and city buses now look like Warsaw's own, rebuilt from street photos: dark glass bands, red roof edges, lit cabins after dark.
- The parked cars you drive past have proper wheels, windows and lamps too.

## Backlog
- fixed: after driving behind the car, motorbikes kept their plain bodies in the view from above on Ultra and Max
- found: the lens lift in ground.gdshader hides the lowest 14 cm of wheels near the camera behind the car; the two-wheelers' street bodies stand 10 cm higher for it, cars and the cyclists (city_life.gd) don't

## Evidence

`lens_fleet.gd` swaps a kind's whole mesh when the view changes, so the draws stay the same. Families after padding: taxis up
to 1,400 triangles, vans 1,500, buses and lorries 2,600, services 1,700, two-wheelers 900 (`check_lens_fleet.gd`).
`near_cars.gd` lends its three batches to at most 14 parked cars within 34 m (8 on Low, none on Blocks): 0.023 ms mean on a cloud
CPU, 0.21 to 0.28 ms in the frame that picks them.
Trams keep one surface a car and the same draws: at most 2,132 vertices instead of 2,307 (`check_tram_fleet.gd`, which now also
guards dark glass on the ends, lit side windows and line numbers that read from outside). Reference photos: Mapillary, CC BY-SA.
One app measures both parts: `--gfx=lens_fleet=0` and `--gfx=lens_parked_near=0`.
