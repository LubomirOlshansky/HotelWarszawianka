## Backlog
- fixed: the first switch to the view from behind the car stopped the Galaxy A56 for 7.7 s, once per install
- found: a new shader compiled while the game runs takes every worker thread, and each drawn frame waits for one of them (the engine's culling), so preparing shaders "in the background" still stops the picture

## Evidence
