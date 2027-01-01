- Behind the car, the camera now turns into a corner together with you, so you see the street you are turning into instead of the houses across it.

## Backlog
- fixed: from behind the car the camera kept the slow turn of the view from above and hung 27 to 36 degrees back in every street corner
- found: with GAS held all through a corner the starter car leaves it at 75 km/h and 32 m wide; "Gas eases" in DEV, Driving feel, tries an answer (off, for the session only)
- found: backing up with the wheel at full lock turns the car 85 to 95 degrees a second at 25 km/h, which feels twitchy from behind the car
- found: the DEV "Driving feel" row is locked during jobs and races but not during a food order from the phone (`feel_locked` in main.gd asks only the activities)

## Evidence
A 90-degree corner on the real car script (Realnie), the camera's largest angle behind the car:

| Into the corner at | before | after |
|---|---|---|
| 25 km/h | 36 degrees | 12 |
| 40 km/h | 27 degrees | 11 |
| 60 km/h | 19 degrees | 10 |

GAS held all through the corner, metres aside before the car points down the new street:

| Into the corner at | game | with "Gas eases" |
|---|---|---|
| 30 km/h | 32 m | 9 m |
| 40 km/h | 45 m | 8 m |
| 50 km/h | 58 m | 9 m |

The same drive with touches in the real game (Wilcza, Poznańska, Hoża), the car on the same path to the centimetre both times.
Start memory: no new file, picture or preload; one function and eight constants. No draw calls.
