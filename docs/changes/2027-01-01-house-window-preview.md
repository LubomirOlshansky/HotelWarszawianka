- Preview, off until the phones have measured it: windows follow the age of the house. Tenements get tall lower windows that shrink upwards, some with arched heads, pale surrounds or a course under the sills; interwar and post-war blocks get a wide window beside an unequal pair.

## Backlog
- found: houses kept as one long front still share one window row along their whole length
- found: the contact wires fade out at 70 to 100 m (`THIN_FAR` in both building shaders) while the track runs on, so on straight streets such as Jerozolimskie they seem to stop in the air; try 150 to 220 m, and look for shimmer (-48, 196, heading 80)

## Evidence

`--house-windows` draws the preview on every ordinary wall; without it the walls are as before. Nothing is baked: the house type's row in `tools/house_zones.py` carries the profile, `house_windows.gdshaderinc` the shapes. No triangles or draw calls change. It replaces the painted clutter (air conditioner, flower box, laundry, dish) on those walls. GPU time on the phones and the link on an old Adreno are not measured yet.
- Cost, by AMD's compiler only: the preview takes the walls behind the car from 80 to 96 registers (pressure 80 to 87; bools for the yes/no answers, one shade number for the reveal and a branch per house kind bring it to 83), about 2 % more work a pixel. It needs an A56 number before it may be on by default.
