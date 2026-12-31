- The first car has a new body for the camera behind it: a real hatchback back with a tailgate, a big rear window, lamps that glow at night, a bumper, a number plate and wheels you can see. Your paint, stripes, spoiler and roof loads still fit.

## Backlog
- fixed: the first car was a flat brick from behind, and on Low and Medium it was drawn with an even simpler body
- found: at night a black car paint glows dark green in the light studio of street_cars_sheet.gd (the paint's glow formula, older than this change)

## Evidence
The body is 5,734 triangles at every level except Blocks (before: 9,926 on High and above, 292 on Medium and Low).
Draw calls on Marszałkowska and by the Palace are the same as before (Low by day 89 and 88, High by night 170 and 155).
Pictures without the city: `xvfb-run -a godot --path game --resolution 1600x736 --script res://tools/street_cars_sheet.gd -- --out=DIR --car=hatch`

ev_tow.gd now loads as it joins (TD-55), so the launch stays under the 800 MB of `check_load_memory`.
