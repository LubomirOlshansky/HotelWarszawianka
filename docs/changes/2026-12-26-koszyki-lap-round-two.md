- The street race round Hala Koszyki looks like the real street: parked cars where they really park, concrete barriers with parody sponsors, red and white only where you have to brake, and the market's two gates known at a glance.
- Racing door to door the game now says NECK AND NECK instead of a gap of 0.1 seconds.
- The race's gap line stays steady, the road arrows and the crossing before the finish are drawn clean, and the trees along the lap are full and green.
- At night your headlights light the road ahead in the view from behind the car.

## Backlog
- fixed: the Koszyki lap's barriers stood in steps, some of them sunk in the ground
- fixed: from behind the car you drove through the town's lamp posts on a closed race's lane
- fixed: the headlights' light on the road stood over the car's roof like smoke in the view from behind it
- fixed: the gap line flickered between two texts in a close race; a line now stays for at least 1.2 seconds
- fixed: a closed race's road paint cast a shadow and sank into a bumpy road, so arrows read as a 4 and a plus
- fixed: the computer driver and the stop helper braked for a closed race's gates and its finish
- found: the town's road signs (no stopping, parking) still stand inside the barriers of the Koszyki lap, they are part of the sector's one mesh
- found: traffic lights go on changing in a street that is shut for a race
- found: traffic's and rivals' headlights still draw their light the old way
- found: rally_scene.gd has its own copy of show_cars.gd `put`

## Evidence
One computer-driven lap with three rivals, prebuilt city, Low, 844x390, by day, cloud renderer:

| | draw calls (middle / most) | triangles (middle / most) | result |
|---|---|---|---|
| before (218cd70bf's Koszyki) | 122 / 138 | 441k / 579k | 0:49.4, rivals +1.3 to +2.4 s |
| now | 124 / 140 | 484k / 644k | 0:49.2, rivals +1.5 to +3.2 s |
| now, at night | 140 / 158 | 490k / 646k | 0:49.2, rivals +1.3 to +3.0 s |
| before, High | 216 / 242 | 963k / 1161k | 0:49.3, rivals +1.3 to +3.9 s |
| now, High | 218 / 241 | 1062k / 1273k | 0:49.6, rivals +1.4 to +4.0 s |
| now, from above | 101 / 125 | 146k / 223k | 0:49.3, rivals +1.6 to +3.1 s |
