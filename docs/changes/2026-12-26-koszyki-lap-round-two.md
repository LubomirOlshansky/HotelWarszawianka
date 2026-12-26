- The street race round Hala Koszyki looks like the real street: parked cars where they really park, concrete barriers with parody sponsors, red and white only where you have to brake, and the market's two gates known at a glance.
- Racing door to door the game now says NECK AND NECK instead of a gap of 0.1 seconds.
- At night your headlights light the road ahead in the view from behind the car.

## Backlog
- fixed: the Koszyki lap's barriers stood in steps, some of them sunk in the ground
- fixed: from behind the car you drove through the town's lamp posts on a closed race's lane
- fixed: the headlights' light on the road stood over the car's roof like smoke in the view from behind it
- fixed: the computer driver and the stop helper braked for a closed race's gates and its finish
- found: the town's road signs (no stopping, parking) still stand inside the barriers of the Koszyki lap, they are part of the sector's one mesh
- found: traffic lights go on changing in a street that is shut for a race
- found: rally_scene.gd has its own copy of show_cars.gd `put`

## Evidence
One computer-driven lap with three rivals, prebuilt city, Low, 844x390, by day, cloud renderer:

| | draw calls (middle / most) | triangles (middle / most) | result |
|---|---|---|---|
| before (218cd70bf's Koszyki) | 122 / 138 | 441k / 579k | 0:49.4, rivals +1.3 to +2.4 s |
| now | 124 / 139 | 484k / 639k | 0:49.2, rivals +1.4 to +2.9 s |
