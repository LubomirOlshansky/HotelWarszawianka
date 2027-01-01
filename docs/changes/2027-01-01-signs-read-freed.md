## Backlog
- fixed: a script error from `storefronts.gd` (PR #2332) when a map sector left before its baked neon signs had been read back; that sector was gone, so nothing was missing on the screen

## Evidence
Found by the streaming check's drives (`check_streaming.gd --only=pass`, 3 errors over the city in the helicopter, 5 by car):
the answer's function held the sign's node and asked it for its id only when the answer came. It holds the id now.
`check_parodies.gd` plays both cases: the answer that comes in time and the one that comes after the sector has left.
