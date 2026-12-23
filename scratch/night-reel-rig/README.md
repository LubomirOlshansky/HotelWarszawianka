# Night reel rig: the exact cameras of F's numbered video (not for merge)

F picked shots by the numbers in the cloud videos `night-takes-numbered.mp4` (t001-t084) and
`night-takes-85-108.mp4` (t085-t108). Take N in those videos is entry `tNNN` in `takes100.json`
(path `line`, `speed`, `start`, `len`, `cam` = mode/yaw/pitch/size/lead, optional `flags`, `date`, `amb`, `keep`).

F's picks: `picks.json` is the ONLY list to render (every row, once), built from F's own messages of
20 Dec 22:26-23:16Z and 21 Dec 23:19Z. `seen-by-F/` holds three frames of each shot as F saw it, graded.
F's 89 is #089 of the Mac's candidates-2 sheet (Krakowskie), not t089. 66 is out. Grade every clip with
fastgrade.py so it matches the videos F picked from. Rain D: `--wet-hold=0.45,1` + the post.gdshader patch.

How it renders (take100.sh): the rig is `promo_reel_night.gd`, wired into `promo_mode.gd` (rig-local.diff
also holds the people mute, AW_NO_PALM_SIGN, AW_SCENE_ANY and rain-streak patches). Flags:
`--nosave --nohud --notitle --no-touch --no-input [--prebuilt] --quality=max --time=night --clock=02:00
--date=20261204 --weather=rain --wet-hold=0.45,1 --people=60 --cam=X,Z --reel=night,takes100.json,tNNN,quit`
plus the take's `flags` (default `--crash=0`), env `AW_NO_PALM_SIGN=1 AW_MDM_ONLY=1 AW_MUTE_PEOPLE=0.65`.
The reel starts after 60 lead-in frames. Grade B = fastgrade.py (or the in-game `--grade=taco`).

Camera notes (22 Dec): the default view (VIEW_RISING) holds 30 degrees of pitch, so `pitch` in the
tNNN takes is ignored, and F's numbered shots were filmed that way: leave it. Only a take with
`cam.free_pitch` (t200) gets its own pitch. A take with `cam.fov` (t201) is filmed in perspective by
`_lens()`: `back` m from the car, `up` m over it. `sweep`/`_d` are for angle tests only.

Experiment (F 22 Dec, 01:48): experiment.json = 10 extra shots e01-e10, output picks/experiment-opus/, only after
F's 25 picks. They use the film camera in `_lens()`: tripod (`stand`, `look`), crane (`aim`), eased moves (`to`),
long lenses. `fov` is vertical. Previews (start | end) in experiment-previews/. No `--camview` change needed.

## Film camera on main after 23 Dec (#1910)
A perspective film camera that stands far and high draws the road over the cars (only roofs show) and puts a
hard light edge on the road: ground.gdshader lifts road layers by a share of the distance. Apply
`local-patches/film-lens-bias.patch` before filming. The bridge takes to film again: `bridge-refilm.json`
(t201, e02 and Karowa y07, cameras unchanged; all three checked on main faae87c0 or 49c9daaf, 23 Dec).
