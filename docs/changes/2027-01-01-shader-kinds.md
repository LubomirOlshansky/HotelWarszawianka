- On Android, things that come into view for the first time are made ready before the drive.

## Backlog
- fixed: seven graphics pipelines were compiled in the middle of the Marszałkowska drive on the Nothing Phone

## Evidence
The engine makes a graphics pipeline the first time it sees a kind of thing: a shader with a mesh's vertex layout and
what each instance carries. In the same drive in the cloud that happened mid-drive at frames 154 (the poster), 959,
987 (a bench), 1054 and 1219 (the screen on Wars).

Now one small copy of each kind is drawn before the drive (`LoadYield.draw_kinds`): 387 kinds, 41 to 43 pipelines made under the
title instead of later. Cloud, the same 21 s of driving: the frames in which a pipeline is asked for fall from 6 to 1. The
one left is the tape's ghost, a mesh of its own built near a tape (frame 959). 

Phones, one app with and without `--no-kinds`, Low (Nothing Phone) and High (A56), behind the car:

| | without | with |
| --- | --- | --- |
| Nothing Phone: pipelines compiled in the drive | 7 | 0 |
| Nothing Phone: p95 of two drives (ms) | 24.15, 24.67 | 21.95, 23.18 |
| Nothing Phone: icon to TAP TO DRIVE, with cleared data (s) | 33.3, 33.3, 49.85 | 34.4, 33.2, 49.63 |
| A56: icon to TAP TO DRIVE (s) | 28.29 | 28.15 |

The long stop near frame 154 to 198 on the Nothing Phone is there both ways: it was graphics memory asked for while driving.
