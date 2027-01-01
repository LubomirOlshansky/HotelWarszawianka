- The people and things in street scenes have real shapes now: police in caps and reflective vests, road workers in helmets, couriers with proper bags, a digger on tracks, doughnut carts, a dumpling and a kebab on a car's roof, a dog that looks like a dog. They throw shadows, and the vests shine at night.

## Backlog
- fixed: the people of street scenes were one box figure in different colours, and their props stacks of boxes, which showed once the camera moved behind the car
- found: next to the new figures the ordinary passers-by and riders look like boxes (`models.gd` `walker_family`)
- found: the `tow_owner` cast has no room for its owner if it is ever switched on

## Evidence
`game/tools/street_events_sheet.gd` photographs every scene on a flat street in under a minute (`--out=DIR --close --day --only=a,b`).
Static memory of the scene code and meshes, headless: about 2 MB more at the start (1.5 MB scripts, 0.5 MB meshes), up to 1.7 MB more
once every kind of scene has been met. `check_load_memory`: 773 MB before and after.
Building all the meshes takes as long as before: the old family packer was replaced by `prop_family.gd`.
