- Pod Gigantami in Aleje Ujazdowskie has its two real giants, its worm-patterned stone and its long iron balcony, and the gate glows at night. The houses next to it and across the street got their real fronts, and the cycle path before it is grey.

## Backlog
- fixed: Aleje Ujazdowskie 26 stood a storey too tall with its mapped wall pushing through the front; 45 was 6 m too tall; 28 had no front on the avenue
- found: 257 of the 728 fronts in `game/data/photo_fronts.json` stand behind the farthest point of LoD2's own wall (over 0.28 m out), so windows of the old wall can show between theirs; the new `out` field of a front clears it, set here for 20, 43 and 45 only
- found: Aleje Ujazdowskie 49's photo front sits on a rear edge and its avenue side is generic; 51's three fronts still need `out`
- found: Aleje Ujazdowskie has plain street lamps where the real ones are black cast-iron crook lanterns
- found: the wet pavement and road before a floodlit gate show no warm reflection (Pod Gigantami at night in rain)
