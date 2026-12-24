# Sight test of the 27 reel scenes (step 0 of the place-scenes plan)

Measured 23 December 2026 with `game/tools/scene_sight.gd`. A simulated car drives every lane near the
spot. The number is how many metres of ONE drive past show the spot on screen, clear of roofs and tree
crowns, inside the middle 86 % of the picture. "Start view" is the 40 m view a new player has (the plan
assumed 80, which is only the widest). A scene needs about 40 m to be noticed.

| Place | Scene | Start view | Widest view | Works? |
|---|---|---|---|---|
| Karowa | Wedding on the bridge | 236 | 360 | Yes, best of all; it stands on the pavement |
| Karowa | Tour group on the bridge | 188 | 340 | Yes; on the pavement |
| Karowa | Wedding on the ground by the slope | 68 | 144 | Yes |
| Karowa | Piano, seen at street level | 56 | 108 | Yes; free room 9 m east gives 76 |
| Karowa | Piano, at the top of the lift | 52 | 76 | Yes |
| Karowa | Washing at the window | 52 | 72 | Yes |
| Karowa | Child with the kite | 68 | 184 | Yes |
| Karowa | Dog | 136 | 304 | Yes; on the edge of the footway |
| Karowa | Best man running | 64 | 84 | Yes, only on the pavement |
| Plac Trzech Krzyży | Couple at the church | 88 | 168 | Yes, free room |
| Plac Trzech Krzyży | Dress rail | 72 | 148 | Yes, free room |
| Plac Trzech Krzyży | Banners | 28 | 52 | No here; yes (68) at (-108, 446) |
| Rynek | Parcel on the roof | 0 | 0 | No, no street sees it |
| Rynek | Sledges | 0 | 24 | No |
| Rynek | Market stalls | 0 | 156 | No for a new player, only the wide view |
| Hotel Warszawa | Red carpet | 80 | 164 | Seen, but no free room off the pavement |
| Hotel Warszawa | Dog walker | 88 | 164 | Yes, free room |
| Hotel Warszawa | Window cleaners | 48 | 212 | Yes |
| Hotel Warszawa | Roof pigeons | 4 | 156 | No here; yes (76) at (-805, -170) |
| MDM | Sellers | 76 | 172 | Yes, free room |
| MDM | Café tables | 80 | 212 | Yes, free room |
| Norblin | Crate cart | 0 | 0 | No, inside the courtyard |
| Norblin | Office chairs | 0 | 0 | No, inside the courtyard |
| Norblin | Pigeon keeper | 20 | 148 | No for a new player |
| Dworzec Wileński | Scouts, orchestra, school class, balloon seller | 76 to 80 | 148 to 156 | Yes, all four, free room |
| St Florian | Washing | 0 | 0 | No here; yes (76) at (636, -2002) |
| St Florian | Tower pigeons | 4 | 128 | No here; yes (72) at (461, -1982) |
| Świętokrzyski | Campfires | 0 | 152 | No here; yes (72) at (723, -942) |

## What follows from it

- Karowa's two scenes: the wedding on the bridge and the piano on the ladder lift.
- Rynek and Norblin don't work as drive-past scenes. They need the player driven onto the square by a quest.
- Five scenes need another spot (given in the table).
- Off the pavement there is no free room on the bridge at all, so a scene there keeps walkers out of its
  own few metres of pavement instead.

## Limits

- Outside Karowa the spots were read off the reel pictures, so they are a few metres approximate.
- Karowa was measured on the new bridge (PR #1904), the other places without their open pull requests
  (#1937, #1947, #1945, #1944, #1939), which can move a wall or a tree.
- The test knows roofs and tree crowns, not a bridge deck in front of the spot.
