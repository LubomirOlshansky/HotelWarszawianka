## Backlog
- found: the whole map has 2,046 places where the car drives into something drawn at bumper height and nothing stops it; 598 of them are clearly walls (6 m2 or more drawn over the bonnet too), 200 of those within 15 m of a street. The list is game/tools/drive_through_known.tsv: repair the tall ones near a street first, by site, and delete each line with its fix. Seen in the game: V Tower's glass base (-2112,751) and the glass store by the Wars passage (-905,153)
- fixed: nothing checked that a drawn wall is solid, only that a solid one is drawn (step 2 of the 22 December systems audit). check_colliders now does both; its new kind T drives a car from the streets everywhere the colliders let it and fails where it stands inside a drawn wall that is not on the known list, or in a known hole that has grown

## Evidence
`check_colliders.gd` (16 sectors, every pull request that runs `smoke`) and `through-1` to `through-4` (all 120 sectors, nightly) pass with the known list. Two runs over the whole map gave the same 2,046 places. Two old faults put back by hand in a scratch copy, one `_collide` line removed each:

- the Giełda rotunda: `FINDING T gielda at --at=-1468,-890: 24.6 m, drawn and not solid, 79 m2`
- Kino Muranów's cinema block: `FINDING T kino_muranow at --at=-1654,-1212: 25.6 m, drawn and not solid, 28 m2`

No finding by rule: trees and small furniture (ghosts by decision), stair flights (the car rides them), soft fences and hedges (they break). Not seen: a drawing less than 0.9 m in front of its collider, and what only a tunnel's service way reaches.
