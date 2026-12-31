- The first car has a new body for the camera behind it: a real hatchback back with a tailgate, a big rear window, lamps that glow at night, a bumper, a number plate and wheels you can see. Your paint, stripes, spoiler and roof loads still fit.
- The Bolonez, the Paszat, the Mjata and the Kadilak have better backs too: real number plates, seats behind the rear window, bigger lamps, and the same car on every graphics level.
- Every car now has white reversing lights that light the road behind you at night, and its brake lamps also light up by day.

## Backlog
- fixed: the first car was a flat brick from behind, and on Low and Medium it was drawn with an even simpler body
- fixed: on Low and Medium the shop's cars wore a crude old body with wrong shadows on the back; the pedal held in reverse counted as braking (brake lamps, skid signal); REVERSING was wider than the brake button in English
- found: Bawarka and Mruczelago still have the old crude body on Low and Medium, and 8,300 triangles on High (next build)
- found: at night a black car paint glows dark green in the light studio of street_cars_sheet.gd (the paint's glow formula, older than this change)

## Evidence
The body is 5,734 triangles at every level except Blocks (before: 9,926 on High and above, 292 on Medium and Low).
Draw calls on Marszałkowska and by the Palace are the same as before (Low by day 89 and 88, High by night 170 and 155).
Pictures without the city: `xvfb-run -a godot --path game --resolution 1600x736 --script res://tools/street_cars_sheet.gd -- --out=DIR --car=hatch`

ev_tow.gd now loads as it joins (TD-55), so the launch stays under the 800 MB of `check_load_memory`.

The four shop cars, triangles on High before and after: Bolonez 9,810 to 4,978, Paszat 8,990 to 5,148, Mjata 9,006 to 5,688, Kadilak 7,588 to 5,016
(Low and Medium: from about 560 to the same new bodies). Reversing adds one draw call, only while the car backs up; at rest nothing changes.
The road light lies 26 cm up, because a street lens draws the ground nearer than it is (models.gd REVERSE_FAN_UP).
