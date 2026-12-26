- A street race is driven on empty streets: police patrols no longer turn up in the closed lane.

## Backlog
- fixed: police.gd set the number of patrol cars again five times a second, so patrols came back into a closed race's streets
- fixed: the Koszyki race seen from above did not draw its parked cars, fronts and trees, though the walls were there to hit (daily review DR26-K1)

## Evidence
One computer-driven lap with three rivals, prebuilt city, Low, 844x390, by day, cloud renderer, middle / most:

| | draw calls | triangles |
|---|---|---|
| from above, before | 101 / 125 | 146k / 223k |
| from above, now | 105 / 126 | 292k / 408k |
| from behind, before | 124 / 140 | 484k / 644k |
| from behind, now | 125 / 142 | 487k / 642k |

The trees whose crowns hang over the lane are drawn only from behind the car: from above they hid it.
