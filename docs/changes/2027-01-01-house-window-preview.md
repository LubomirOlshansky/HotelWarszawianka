- Preview, off until the phones have measured it: windows follow the age of the house. Tenements get tall lower windows that shrink upwards, some with arched heads, pale surrounds or a course under the sills; interwar and post-war blocks get a wide window beside an unequal pair.
- The tram and trolley wires over a street now run on to 220 m from the car; they used to end in the air at 100 m.

## Backlog
- found: houses kept as one long front still share one window row along their whole length
- found: on a pavement by Mokotowska (-261, 1700) parked cars are wheelless slabs sunk in the ground; the road at its far end is wider than the arch it enters
- found: by the rail bridge at Targowa (1432, -1598) striped slabs and cones cut through each other, and the pavement climbs over the low house's shop windows
- found: the painted green rectangle on Wilcza's pavement (-448, 969) reads as a carpet and glows at night

## Evidence

`--house-windows` draws the preview on every ordinary wall; without it the walls are as before. Nothing is baked: the house type's row in `tools/house_zones.py` carries the profile, `house_windows.gdshaderinc` the shapes. No triangles or draw calls change. It replaces the painted clutter (air conditioner, flower box, laundry, dish) on those walls. GPU time on the phones and the link on an old Adreno are not measured yet.
- The wires are a vertex change in all three building shaders (`THIN_FAR`), on for everybody: checked from behind at (-48, 196), heading 80.
- Cost, by AMD's compiler only: the preview takes the walls behind the car from 80 to 96 registers (pressure 80 to 87; bools for the yes/no answers, one shade number for the reveal and a branch per house kind bring it to 83), about 2 % more work a pixel. It needs an A56 number before it may be on by default.
- Crooked check on twelve final pictures: FIX. All ten points also stand in the pictures without the preview; the street ones are under Backlog. None is from this change, and a PASS is still owed before a merge.
