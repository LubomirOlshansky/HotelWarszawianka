- New: a rally on Karowa! Drive up to the start by the viaduct, borrow a rally car and slide down the bends, round two barrels and back, against the clock.

## Backlog
- fixed: on old Adreno phones and at Blocks the asphalt was still drawn over the lower part of the wheels in the view from behind the car (old_adreno and blocks ground.gdshader; guard in check_shader_ids.gd)
- fixed: put back before a barrel once touched, the next touch cost nothing and a clean circle paid nothing (rally.gd `_reset`; check_rally.gd R5)
- fixed: from above the parked cars along the rally were gone, and each change of "Smashable fences" during a run doubled them (rally_scene.gd; check_rally.gd R5)
- found: a rally or race started from the view from above uses the ordinary shaders, not the leaner ones (hole_shaders.gd, after #2123)

## Evidence
- F, 26 December, on a card: the rally is for all players after a phone speed test, the view from behind first. Koszyki's closed race stays behind DEV.
- The rally's log now says what a frame takes ("cost: ... ms middle, ... GPU ... ms"), for the phone test.
