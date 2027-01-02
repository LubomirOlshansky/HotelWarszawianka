- The people and things in street scenes have real shapes now: police in caps and reflective vests, road workers in helmets, couriers with proper bags, a digger on tracks, doughnut carts, a dumpling and a kebab on a car's roof, a dog that looks like a dog. They throw shadows, and the vests shine at night.

## Backlog
- fixed: the people of street scenes were one box figure in different colours, and their props stacks of boxes, which showed once the camera moved behind the car
- found: next to the new figures the riders on bikes and scooters look like boxes
- found: people in the doughnut queue and the road crew don't jump away from the car (`pavement_scenes.gd` never had a dodge)
- found: the `tow_owner` cast has no room for its owner if it is ever switched on

## Evidence
`game/tools/street_events_sheet.gd` photographs every scene on a flat street in under a minute (`--out=DIR --close --day --only=a,b`).
Static memory of the scene code and meshes, headless: about 3.5 MB more, all of it at the start, since every mesh is built in the load
(1.5 MB scripts, 2 MB meshes). `check_load_memory` on this branch: 773 MB before and after; 721 MB with #2343.
Building all the meshes takes as long as before: the old family packer was replaced by `prop_family.gd`.
- After a code read: people of a scene who walk in light trousers no longer hold both arms up, a mover who falls or dives touches the ground (he hung about 20 cm over it), the manhole lid keeps to the worker's head, small shadows of the scenes follow the graphics level like the lamps' do, and a scene behind the camera is not drawn. Guarded in `check_place_scenes.gd`.
- A read of what the new models took away: the officer's stop paddle glows red at night again. On purpose: people in a scene have no umbrella in the rain (their hands are busy, and it saves a draw), a worker's hard hat follows the vest's colour, and the reels' longer stride leaves scene people alone.
