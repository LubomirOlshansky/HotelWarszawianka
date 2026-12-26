- The city runs lighter on weaker phones: what the camera doesn't show is no longer sent to the graphics chip in such big pieces.
- Low draws a slightly coarser picture on big screens, with 44 % fewer pixels, so slower phones run smoother.
- The Blocks graphics level only comes by itself to phones that really can't hold Low.

## Backlog
- fixed: on Auto, Mali-T, G51 and G52 phones got Blocks without trying Low; now only the measured slow chips do, and any other phone earns them under 15 fps
- fixed: exactly 15 fps counted as under 15; a session at the Image row's Full counted against Low
- fixed: Blocks picked during a job, a flight or a police chase changed half of the settings at once; now the choice is saved and the level on the screen stays until the next launch
- fixed: at Blocks the trees hid the car in the view from behind, buses all looked alike by day and stayed detailed by night, and each load of the city kept one more parked car model in memory
- fixed: of the city's triangles sent by the Palace on Low 4 % were in the picture. Dense squares are cut down to 32 m, the market's
  dressing too, and a tree trunk has 15 triangles for 30; the trunks were never cut by area, because a CylinderMesh counted as 0 triangles
- fixed: the city loader looks for work only while something loads or the camera has moved 4 m
- fixed: at Blocks a streamed sector waited one more frame for each replaced piece
- found: a switch to Blocks puts a car parked off the road back on the nearest lane (block_swap.gd uses the ordinary resume)
- found: about 110,000 triangles of the Christmas market on Plac Defilad are one mesh, a third of them in parts under 30 cm. They are cut into squares now; a simpler market for Low would still help there
