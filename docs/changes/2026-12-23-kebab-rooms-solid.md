- The kebab shops by Galeria Wileńska and under the Centrum department store, and the corner stairs of Dobra 55, now stop the car. Before, you drove straight into them.

## Backlog
- fixed: `check_colliders` (kind T, drawn walls that are not solid) was red on main from 22 Dec: the kebab shops (#1882) and Dobra 55 (#1900) merged beside the check (#1885) and none of the three saw the others. Two shop rooms and Dobra 55's landing and stairs have colliders now; eight shop fronts' window ledges and stand-up tables are listed as small furniture (the wall behind stops the car); two holes that main has closed since (Presidential Palace, Kawęczyńska depot) leave the list
- found: Karowa viaduct has nine invisible guard colliders with nothing drawn near them (sector -1,-2, by -299,-917 to -326,-904): `check_colliders` kind B, in a sector no pull request or nightly run looks at for that kind
