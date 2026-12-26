- The city runs lighter on weaker phones: what the camera doesn't show is no longer sent to the graphics chip in such big pieces.
- Low draws a slightly coarser picture on big screens, with 44 % fewer pixels, so slower phones run smoother.
- The Blocks graphics level only comes by itself to phones that really can't hold Low.

## Backlog
- fixed: on Auto, Mali-T, G51 and G52 phones got Blocks without trying Low; now only the measured slow chips do, and any other phone earns them under 15 fps
- fixed: exactly 15 fps counted as under 15; a session at the Image row's Full counted against Low
- fixed: Blocks picked during a job, a flight or a police chase changed half of the settings at once; now the choice is saved and the level on the screen stays until the next launch
- fixed: at Blocks the trees hid the car in the view from behind, buses all looked alike by day and stayed detailed by night, and each load of the city kept one more parked car model in memory
- found: a switch to Blocks puts a car parked off the road back on the nearest lane (block_swap.gd uses the ordinary resume)
- found: at Blocks a streamed sector waits one more frame for each replaced piece (sector_streamer.gd)
- found: about 110,000 triangles of the Christmas market on Plac Defilad are one mesh, a third of them in parts under 30 cm; a simpler market for Low would cut the most in one place
