- Behind the car, the tram wires near you no longer cross the picture as thick black bars; they fade out before they reach the camera.
- Reversing with the camera behind the car: it moves back and up so you see the road you are backing into, and climbs over the car when there is a wall behind.

## Backlog
- fixed: a contact wire is a 12 cm strip so that it shows from above; close to the lens behind the car it grew into a beam to the horizon (F's picture by Kino Femina), and the span wire across the street was a box at the lens's height
- fixed: on Blocks a wire's corners were rounded to 3 cm, so a thinned wire kept a black line with an end in the air
- fixed: backing up to a wall, the lens behind the car came down over the roof and the car filled the lower half of the picture
- found: driving forward away from a wall right behind the car, the lens still starts low over the roof for a second
- found: behind the car, wires far away are drawn as black dashes across the tree crowns (thinner than a pixel, no smoothing)

## Evidence
Under a perspective lens a wire gets thinner from 25 m and is gone 12 m away. Eight places day and night, before and after: the same draw calls, 60 to 200 fewer triangles; from above the wires keep their width. Reversing: 8.6 m of road behind the car's middle instead of 4.3; the lens moves at most 8.7 m/s. `check_camera.gd` guards both.
