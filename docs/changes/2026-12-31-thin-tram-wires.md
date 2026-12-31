- Behind the car, tram wires are thin unbroken lines: no thick black bars near you, no rows of dashes far away, no stains of their shadow on the road.
- Reversing with the camera behind the car: it moves back and up so you see the road you are backing into, climbs over the car when there is a wall behind, and stands off a house beside it.
- Tyre marks of a slide follow the wheels instead of making little stairs.

## Backlog
- fixed: a contact wire is a 12 cm strip so that it shows from above; close to the lens behind the car it grew into a beam to the horizon (F's picture by Kino Femina), and the span wire across the street was a box at the lens's height
- fixed: far wires were thinner than a pixel and were drawn as dashes; under a perspective lens they now keep at least 1.3 pixels and end at 100 m
- fixed: the wires' shadows were chains of dark stains on the road; wires cast none now
- fixed: on Blocks a wire's corners were rounded to 3 cm, so a thinned wire kept a black line with an end in the air
- fixed: backing up to a wall, the lens behind the car came down over the roof and the car filled the lower half of the picture
- fixed: tyre marks lay along the car's body, so a slide left a staircase; `skids.gd` lays all of them along the wheel's path, as snow, the rally and the stadium already did
- found: driving forward away from a wall right behind the car, the lens still starts low over the roof for a second

## Evidence
Under a perspective lens a wire narrows from 18 m and is gone 12 m away. Eight places day and night: the same draw calls. Reversing: 8.6 m of road behind the car's middle instead of 4.3; the lens moves at most 8.7 m/s and keeps more than 2 m to a wall beside it. `check_camera.gd` guards all of it.
