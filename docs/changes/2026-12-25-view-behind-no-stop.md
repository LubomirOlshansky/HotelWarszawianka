## Backlog
- fixed: the first switch to the view from behind the car stopped the Galaxy A56 for 7.7 s, once per install
- found: a new shader compiled while the game runs takes every worker thread, and each drawn frame waits for one of them (the engine's culling), so preparing shaders "in the background" still stops the picture

## Evidence

The view is a DEV switch, so players see nothing of this. Cloud, software GPU, prebuilt city, High, longest frame at the first switch (an ordinary frame there is 0.3 s):

| | At the switch | At the launch |
| --- | --- | --- |
| Before: compiled at the switch | 19.8 s | - |
| First switch ever, now | 0.4 s | nothing added |
| First launch after that | 2.7 s, 3.5 s (no new pipeline in it: this software GPU finishes compiling at the first draw) | 21 s, once per install |
| Launches after that | 0.35 s | 3.4 s |
| Tried: compiled on a thread while driving | 2.0 s (0.8 s just before it) | - |
