- Behind the car, every car, van and bus in traffic now has a shaped low-poly body: taxis, vans, tow trucks, buses, lorries, police, ambulances and trams, with real lamps, plates and wheels.
- Trams and city buses now look like Warsaw's own, rebuilt from street photos: dark glass bands, red roof edges, lit cabins after dark.
- The parked cars you drive past have proper wheels, windows and lamps too.

## Evidence

`lens_fleet.gd` gives the nearest two of each kind a street body (four on Ultra and Max, none on Blocks); the rest keep the plain one.
Two-wheelers have the riders' own shaped bodies at every distance (`2027-01-02-riders-everywhere.md`).
On the A56 at High every one of a kind with a street body was over the limit: +0.42 ms at the median against +0.25, and about 0 without them. Families after padding: taxis up
to 1,400 triangles, vans 1,500, buses and lorries 2,600, services 1,700 (`check_lens_fleet.gd`).
`near_cars.gd` lends its three batches to at most 14 parked cars within 34 m (6 on Low, Medium and High, none on Blocks): 0.023 ms mean on a cloud
CPU, 0.21 to 0.28 ms in the frame that picks them. The rest keep the 32-triangle car: a shaped one of 72 to 174 on every kerbside car
cost the Nothing Phone 3 to 4 ms at p95 and the A56 0.6 ms at the median.
Trams keep one surface a car and the same draws: at most 2,132 vertices instead of 2,307 (`check_tram_fleet.gd`, which now also
guards dark glass on the ends, lit side windows and line numbers that read from outside). Reference photos: Mapillary, CC BY-SA.
One app measures both parts: `--gfx=lens_fleet=0` and `--gfx=lens_parked_near=0`.
