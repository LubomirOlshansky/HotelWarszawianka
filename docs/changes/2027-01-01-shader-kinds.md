- Driving is smoother: things that come into view for the first time no longer stop the picture for a moment.

## Backlog
- fixed: a stop of 78 to 173 ms in the Marszałkowska drive on the Nothing Phone, where a joke poster came into view for the first time

## Evidence
The engine makes a graphics pipeline the first time it sees a kind of thing: a shader with a mesh's vertex layout and
what each instance carries. In the same drive in the cloud that happened mid-drive at frames 154 (the poster), 959,
987 (a bench), 1054 and 1219 (the screen on Wars); the phone's stop is at frame 154 in old and new builds. Godot 4.7.2 asks
the driver for the size of its pipeline store after each one, and holds the lock every graphics call needs while it does.

Now one small copy of each kind is drawn before the drive (`LoadYield.draw_kinds`): 387 kinds, 41 to 43 pipelines made under the
title instead of later. Cloud, the same 21 s of driving: the frames in which a pipeline is asked for fall from 6 to 1. The
one left is the tape's ghost, a mesh of its own built near a tape (frame 959). That the phone's stop is gone, and what the
41 pipelines cost its start, only the phone can say; `--no-kinds` gives the old start to compare with.

Six scripts that main.gd stopped preloading with city batch 3 (2,800 lines: tape, napkin, the old tram and others) join
the list read on a worker during the title (`LoadYield.LATE`), and the eggs move to where the build asks for them, first.
