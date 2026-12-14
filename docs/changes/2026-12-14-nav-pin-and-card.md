- Navigation: the distance over a nearby target no longer runs off the side of the screen, and with a job card up the arrow at the screen's edge no longer lands on your car.

## Backlog
- fixed: PT-95 (Autopilot hunt 14 Dec): the on-screen target pin's "KEBAB 35 m" was centred on the target with no clamp, so a target inside the 28 pt inset near the side drew half off the screen (hud.gd pin_label_at)
- fixed: PT-97 (Autopilot hunt 14 Dec, night ŁUBER ride): the status card's bottom lowered the edge arrow's top limit across the whole width, so a target ahead put the arrow and its distance on the car; the card and the car are now blocks the arrow keeps off (_blocks, _edge_spot), and a target under the card gets the edge arrow (_pin_shown)
- found: PT-88: the edge arrow shows the road metres along the route (1241 m) while the job card shows its own distance (626 m); one of them should change so the two agree

## Decisions
- none: a HUD layout fix inside hud.gd, no owner, pattern or gate across systems
