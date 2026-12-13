- Rival rematches keep the same finish and get you back on the road even if you went into the water. A tie in Trzy Mosty goes to you.

## Backlog

- fixed: S3-2, Darek's drag result could be saved without the Bawarka prize
- fixed: S3-4, a rival's first win could be saved without its payout
- fixed: S3-5, a crash could let the Trzy Mosty first-win bonus pay twice
- fixed: S3-36, close finishes at Trzy Mosty favoured Seba
- fixed: S3-38, a rematch could silently change the finish
- fixed: S3-39, a rematch could leave the water tow pending
- changed: every teleport (Car.relocate: rematch, garage, dev jumps, respawn) now cancels a pending water tow
- note: the Trzy Mosty final now runs final_route.passed + RaceSession.home_at every frame; both are distance-gated (one 2D length; home_at snaps a lane only inside the finish circle + END_REACH), so the per-frame cost is a few float ops
- fixed: the meet check went red on main when #1561 (heli takeoff check) and #1570 (hud.refuse_locked) met; the fake HUD now has refuse_locked and the fake car relocate
- fixed: check_police's fake car gets in_water and relocate, as car.gd (main._open_fotka and the teleports read them)
