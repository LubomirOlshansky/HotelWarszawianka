- The corner stairs of Dobra 55 now stop the car. Before, you drove straight into them.

## Backlog
- fixed: Dobra 55's landing and corner stairs (#1900) were drawn 1.4 m tall with no collider; they merged beside the check that would have caught it (#1885, `check_colliders` kind T). Two holes main has closed since (Presidential Palace, Kawęczyńska depot) leave its known list
- found: Karowa viaduct has nine invisible guard colliders with nothing drawn near them (sector -1,-2, by -299,-917 to -326,-904): `check_colliders` kind B, in a sector no pull request or nightly run looks at for that kind
