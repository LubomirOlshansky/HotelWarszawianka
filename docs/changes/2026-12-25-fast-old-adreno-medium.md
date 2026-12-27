- Galaxy S20, S21 FE and similar phones get shadows and a richer picture on automatic graphics.

## Backlog
- fixed: Adreno 650-690 phones (Galaxy S21 FE) sit at Low's 30 fps cap with time to spare; Auto now starts them at Medium

## Evidence
Nothing Phone 1 (Adreno 642L), main 12c3a9fb, 90 s runs, two counted each, fps: car Low 33.1 / 33.2, Medium 29.6 / 29.6;
helicopter Low 34.1 / 34.5, Medium 29.6 / 30.1. No "Failed to link shaders" line in 12 runs, everything drawn at Medium.
Players' `fps_sample` at Low (builds 20-21, one phone each): Adreno 610-619 6-10 fps, 642-644 27-30, 660 (S21 FE) 30.0 at the cap.
