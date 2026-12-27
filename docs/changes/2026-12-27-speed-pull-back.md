- At high speed the camera now moves back a little, so you see more of the road, and comes in again gently when you slow down. In town it stays where you put it.

## Backlog
- fixed: flat out, the normal view showed no more road than standing still since the zoom-out went off on 23 December; the fixed view now widens by up to 18 % between 60 and 105 km/h (follow_camera.gd `pull_back`), on by default and for old saves too, guarded in check_camera.gd
- found: the A56's frame time at top speed with the wider view is not measured yet (docs/phone-check/28zzpullback1.md)
