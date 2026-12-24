- Pixel padel 2.0: drawn again from the ground up, with seventeen players who run, wind up, smash and sulk, and Deska by day, at sunset and at night.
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

The same match, 1266 x 585, 340 frames, mean:

| Pixel padel | before | after |
| --- | --- | --- |
| draw calls | 189 (at most 195) | 24 (at most 26) |
| primitives | 6,513 | 180 |
| script time to draw a frame | 3.4 ms | 0.6 ms |
