- Fence panels on slopes and panels knocked flat no longer blink out at the screen edge, and the city draws fewer fence batches that are off screen.

## Backlog
- fixed: F10, standing and fallen panels could extend beyond the bounds used to cull them
- fixed: off-screen Panels/Slogans batches were still submitted (cloud probe: 1-4 fewer draw calls in the spawn, river, zoom and heli views)
- found: the A/B was measured on the cloud's software renderer; phone GPU time owed with the next phone pass

## Decisions
- none: a culling detail inside the fence batches' owner, no rule across systems
