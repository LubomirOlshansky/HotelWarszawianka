# First-drive control lesson

The first free drive teaches GAS, BRAKE, then REVERSE. Each step stays until the player uses the control or taps elsewhere. Touches on the pedals go through to the car. The reverse step shows a filling ring and a dotted arrow behind the car. The Classic brake pedal reads COFA while the car backs up.

First10 owns the sequence and records completion or skip as `[intro] lesson_done`. HOW TO PLAY → REPLAY TIPS starts it again. The HUD uses its existing coach ticket and asks Messages before placing it. Races, chases, calls and cards give the lesson a reason to wait, and it comes back at the same step. The `hint` event records the three steps using the existing event schema.

Classic uses the pedals on touch, W/S on keys, and the triggers on a pad. Point and Fixed put the marker over the car and use the controls already mapped to those schemes. Keyboard braking in those schemes uses Space.

## Checks

```sh
godot --headless --path game --quit-after 10000 --script res://tools/check_hud.gd -- --nosave
godot --headless --path game --quit-after 10000 --script res://tools/check_first10.gd -- --nosave
python3 -I tools/check_ui_kit.py
```

## Left for Claude

Capture all three steps on the phone. Check the dim and cutout on bright pavement and at night, the Pixelify title and Plex labels on Android, the ring filling and COFA flipping during a continuous brake hold, and the arrow staying behind the car as the camera turns. Try real thumb rolls between the pedals and a second finger tapping outside, with left-handed controls and large text.
