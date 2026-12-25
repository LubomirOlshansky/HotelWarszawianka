- The new houses by the convent on Karowa, the market at Hala Mirowska, the Westynka's glass tube, Kaskada, Towarowa 22's office tower and the long house at Aleje Jerozolimskie 11/19 now stop the car instead of letting it drive into the wall.
- The flower beds and hedges on Rondo ONZ are a little lower, so driving over them looks right.

## Backlog
- fixed: the nightly of 2026-12-25 (run 51703215333): 20 drawn walls that let the car in at 8 places, plus three at Aleje Jerozolimskie 11/19 that merged after it; ground-storey balconies of the street-front houses stop the car everywhere
- fixed: the granite seats of the free speech memorial on Mysia let the car through (two old lines of `drive_through_known.tsv`)
- fixed: `check_sector_order.gd` ran into the nightly's 2400 s limit; it builds its two orders side by side now
- fixed: a hole in a new building outside `colliders`' 16 sectors reached main unseen; `through-1` to `through-4` (the whole map) run on every landmark and map change
- found: nine more lines of `drive_through_known.tsv` are closed on main and can go (by the Palace and south of Koszykowa: -1118,-392, -1107,-421, -1101,-345, -1084,-300, -1111,1006, -1345,1046, -1337,1071, -1324,1061, -1319,1084)
- found: `check_colliders.gd -- --sectors=-4,0` names a 6 m slit in a pocket wall at -1805,284 (outside the default sectors)

## Evidence
`check_colliders.gd` on the sectors of all the findings (-1,-2; -1,0; -6,0; -4,-1; -4,0; -4,-4): no kind T finding left, from 23 before.
