- The route on the map and the guide arrow now always agree after a missed turn, and turn hints come earlier at speed.

## Backlog

- fixed: the map held the old route after a missed turn while the arrow followed the new one
- fixed: nearby new targets reused a previous route, stacked roads used a flat goal snap, and changed interior route points could be lost
- fixed: turn hints used a fixed distance, roundabout exit numbers could change midway, and activity routes dropped their lane IDs
- fixed: failed route walks could draw a straight final link through a building
- found: the main story star can hide the marker the road guide needs during first-steps guidance in free driving
- found: the full map can prepend a straight link from the car to a route that starts on a different road
- found: NASTĘPNE can select a stand across a disconnected street and label the straight-distance estimate as road distance
- fixed: the arrow-flip counter counted the calm off-route slew (45°/s for its 2 s window = exactly its 90° threshold) on some CPUs; a flip now beats the threshold by 1°, and check_road_arrow guards slew x window below it

## Decisions

- none: a fix inside target_route.gd, the existing owner of the navigation route (TD-13); no new owner or pattern

## Roadmap

- added: "Navigation: one road route for the map, arrow and turn hints"
