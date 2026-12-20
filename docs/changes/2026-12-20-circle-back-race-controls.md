# Circle Back floor 38 race controls

The race HUD uses the A04 safe-area rectangles in points for both paint and hit testing. The compact map and control offsets apply below 356 pt. Access mirrors the steering and pedal groups without changing steering direction. Large text uses the shared layout scale, and calm motion suppresses the caster fly-by, camera pulses, lobby camera motion and stamp drop.

Steering keeps its 0.09 dead zone and can be held through GO. Kick and Drift have separate pads. Recover has a 48 pt action above Coast that widens for its label during a spin or snag. Each press owns its finger through release, including release outside the pad. Countdown discards item, nitro and Recover presses. Pause and focus loss clear held controls and pending presses. Real touch takes over from a controller immediately, and disconnect restores touch on touch-capable devices.

Race notices share a top-centre ticker timed by the simulation. Hazards and alerts precede results and splits, awards, passes, charge sources and flavour. Spoken captions use a separate two-line lane and freeze during pause. The two nitro cells show the two stored charges, including partial fill in the second cell. The Use pad contains the held item and count, and solo races omit it. After-hours Trial and Leaderboard have distinct targets. Full Circle appears on the stunt event, and a crash spin shows Spinout.

The headless flow and clock guards cover concurrent fingers, outside releases, duplicate events and emulated mouse, pause and focus loss, controller noise and disconnect, touch takeover, GO and Restart. The layout matrix checks the point geometry in both handedness settings. Physics, timing rules and save formats are unchanged.

## Left for Claude

Capture the A04 renderer shots in the phone matrix and compare A56 HUD-on against HUD-off for canvas draws and median CPU time.
