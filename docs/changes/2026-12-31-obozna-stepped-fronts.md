- Oboźna looks like itself from behind the wheel: the doors, shops and café from Karasia down to Topiel step down the steepest street with the pavement instead of sinking into it, and Oboźna 11 is the stone corner house it really is.

## Backlog
- fixed: doors and windows of seven Oboźna houses were 1.7 to 2.9 m under the pavement (one ground level for a whole house on a slope)
- fixed: Oboźna 11 was drawn twice, a plain house stood over the modelled one (its measured centre lies on the edge of its own outline)
- fixed: a street-front house could not take over an old photo front, because the photo fronts are found first (`replaces_photo_fronts` is now read from the set files)
- found: `front_set.py old` counts a point on the outline's edge as inside and the game does not, so it missed Oboźna 11
