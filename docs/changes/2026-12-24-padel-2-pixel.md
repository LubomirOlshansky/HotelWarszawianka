- Pixel padel 2.0: seventeen players, still little cubes, who now run, wind up, smash and sulk, at Deska by day, at sunset and at night.
- Pixel padel: sometimes a wild boar runs onto the court and takes the ball. The point is played again; the ball is his.
- Pixel padel: the Big Five cup is here too, five pairs with their own way of playing, and it goes on in whichever look you pick.
- Pixel padel: clean hits fill a flame. Tap it when it is full and the next hit is a PETARDA.
- 3D padel: the rivals show their faces before a match and the winners after it, and the ball is easier to follow at the far end.

## Backlog
- fixed: a free pixel visit was over with its one match; it now has a start screen, a rematch and the next round
- fixed: "TY" stood on Kuba's face when he played behind you
- fixed: a skirt let the thigh through in the ready stance and in wide ones, and dyed shirts had a dark blot on the back and sleeve (padel3d/cast.gd, tools/split_padel3d_athletes.py)
- fixed: the 3D point card and hints covered the players they were about; the hint said "Uderz" while the button said "Smecz"
- fixed: the court's result showed the match's own pay without the call's and the tip, so it said +0 zł where the city paid 61 (trend_job.gd `visit_pay`, one sum for both)
- fixed: leaving a match at Palety told you to call Kuba, who has nothing to do with it
- found: Magda's card can open while driving past the ring at about 20 km/h

## Evidence

The same match, 1266 x 585 (before and script time: a mean of about 400 frames):

| Pixel padel | before | after |
| --- | --- | --- |
| draw calls | 189 (at most 195) | 21 to 25 (single frames, a guest on the court included) |
| script time to draw a frame | 3.4 ms | 0.8 ms |
