- Tap the camera with two arrows beside the speedometer to see Warsaw from above, from behind your car or from the driver's seat. The game remembers your choice.

## Evidence

The camera stays in the top row as the speed gains digits. If a long mission action needs the space, the radio temporarily shows its icon and skip button. The callout sits below the camera.

Inside used the latest suspension tick with an interpolated chassis. The cabin and camera now share the interpolated body transform for each frame. On a headless drive over a kerb with 60 Hz physics, the largest measured separation from the seat fell from 60 mm to zero at 30, 40, 60 and 120 FPS. The springs still respond to the kerb.

The camera check runs a bend, braking and a kerb on a rolling road. It measures a point half a metre ahead of the eye in a 640×360 viewport. Peak drift fell from 6.23, 18.21, 36.31 and 36.31 pixels respectively to under 0.003 pixels at all four rates. Behind held its horizontal distance within 0.003 mm throughout.

```sh
for fps in 30 40 60 120; do
  godot --headless --path game --fixed-fps "$fps" --quit-after 4000 \
    --script res://tools/check_camera.gd -- --nosave --mount-only
done
```

The callout waits for a quiet moment. It returns after temporary interruptions and on up to three drives. Only using the camera button or closing the callout records acknowledgement.

If the destination is still missing after three seconds, the camera returns to the original view. The saved choice stays intact and the next tap retries from the visible view.

At 15 FPS headless, the busy turn and the tunnel approach both kept the forced sector count at zero. On the turn the camera held its framing for two frames while a sector loaded. At the portal the cutaway took over during the flight and the second tap was ignored.

Replay from the repository root. Omit `--headless` to inspect the pictures on a renderer.

```sh
godot --headless --path game --resolution 1280x720 --fixed-fps 15 --quit-after 480 -- \
  --nosave --prebuilt --notitle --lang=pl --hint=view --stats=log --at=-756,713 --heading=340 \
  --controls=classic --traffic=busy --pedal=gas --stick=0.55,0 --cam-log --stream-log \
  --clicks=461:55:13,461:55:31,461:55:49,461:55:72
godot --headless --path game --resolution 1280x720 --fixed-fps 15 --quit-after 360 -- \
  --nosave --prebuilt --notitle --at=652.8,-534 --heading=322.2 --controls=classic \
  --traffic=low --pedal=gas --stats=log --cam-log --clicks=461:55:27,461:55:48
```
