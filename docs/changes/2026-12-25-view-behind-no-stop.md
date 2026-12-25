## Backlog
- fixed: the first switch to the view from behind the car stopped the Galaxy A56 for 7.7 s, once per install
- found: a new shader compiled while the game runs takes every worker thread, and each drawn frame waits for one of them (the engine's culling), so preparing shaders "in the background" still stops the picture

## Evidence

The view is a DEV switch, so players see nothing of this. Only a launch that starts in the view (the saved one) gets its shaders ready, behind the loading bar. In any other session, a race's too, the view draws with the shaders from above: no stop, but without the 10 fps that its own shaders give.

Galaxy A56, High, fresh install (commit 7551c1fd, which did this for anyone who had ever used the view):

| | Longest gap at the switch | Shaders ready, added to the launch |
| --- | --- | --- |
| Before: compiled at the switch | 7.68 s | - |
| First switch ever | 0.20 s | nothing |
| Next launch | 0.19 s | 9.6 s |
| The launch after it | 0.17 s | 5.6 s |

On those later launches the phone had also lost its kept pipelines, with the view never used too (one 9.0 s frame), so 5.6 s may shrink once that is fixed.

Cloud, software GPU, prebuilt city, High, where an ordinary frame is 0.3 s: 19.8 s at the switch before, 0.4 s now; compiled on a thread while driving 2.0 s.
