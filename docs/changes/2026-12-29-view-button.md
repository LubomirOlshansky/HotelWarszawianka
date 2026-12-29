- Tap the camera beside the minimap to see Warsaw from above, from behind your car or from the driver's seat. The game remembers your choice.

## Evidence

The callout waits for a quiet moment. It returns after temporary interruptions and on up to three drives. Only using the camera button or closing the callout records acknowledgement.

If the destination is still missing after three seconds, the camera returns to the original view. The saved choice stays intact and the next tap retries from the visible view.

At 15 FPS headless, the busy turn and the tunnel approach both kept the forced sector count at zero. On the turn the camera held its framing for two frames while a sector loaded. At the portal the cutaway took over during the flight and the second tap was ignored.

Replay from the repository root. Omit `--headless` to inspect the pictures on a renderer.

```sh
godot --headless --path game --resolution 1280x720 --fixed-fps 15 --quit-after 480 -- \
  --nosave --prebuilt --notitle --lang=en --stats=log --at=-756,713 --heading=340 \
  --controls=classic --traffic=busy --pedal=gas --stick=0.55,0 --cam-log --stream-log \
  --clicks=252:152:13,252:152:31,252:152:49,252:152:72
godot --headless --path game --resolution 1280x720 --fixed-fps 15 --quit-after 360 -- \
  --nosave --prebuilt --notitle --at=652.8,-534 --heading=322.2 --controls=classic \
  --traffic=low --pedal=gas --stats=log --cam-log --clicks=252:152:27,252:152:48
```
