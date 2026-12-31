- From behind the car and from inside it, the light round the place you drive to sinks as you come near, so the door, the person waiting and the parked cars are in plain view.
- The receipt for the first kebab is shorter and goes sooner, so you are back on the road faster.

## Backlog
- fixed: from behind the car the first delivery's wall of light covered the client and the parked cars (first drive review, 58 to 63 s), and from inside it filled the whole windscreen
- fixed: two cards in a row after the first delivery kept a player who pressed nothing waiting 12 s before WHAT NEXT?; now 6 s and fewer lines

## Evidence

The wall is 2.2 m high (3.4 m for the main mission) and stood between a street-level eye and the door. In a
perspective view the vertex shader now sinks it to 22 % of its height between 90 m and 35 m from the lens. The view
from above, the ring on the road and its size do not change. One draw call as before, no new material; the wall
covers fewer pixels. Not measured on a phone.

Played with touches from the title to WHAT NEXT? behind the car, together with #2289, #2285 and #2291.
