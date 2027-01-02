- Skipping a song or changing stations keeps the drive moving while the radio reads the next track.

## Backlog

- fixed: radio read-ahead could leave a Godot load token at exit
- fixed: the free ŁUBER button check could run out of fares while the manual ride gate was clear
- fixed: the sector streamer could report a loading circle when the car had legitimately left and returned
- found: ThreadedArt and speaker lift still use the engine's threaded load tokens (TD-22)

## Evidence

- With a real (not headless) player, the first tune of a station now takes 0.2 to 0.8 ms of the frame instead of 6 to 15 ms (cloud machine); the song starts 9 to 23 ms later, a cached one at once, and after four quick taps the last station plays.
- Ten verbose headless radio runs passed on each version with zero exit leak warnings. The separate 4,096-round token probe reported 22 leaked tokens for request/get and zero for joined plain loads.
- A fresh tune followed by Off left a read pending in the old radio. The new radio cleared it and kept the headless playlist on schedule when a track file was missing.
- The old streaming check raised an error on the sixth legitimate return and missed both injected drops. The new oracle passed 119 frames and reported the injected drops both inside the sector and 39 metres outside its edge.
- With the runtime road graph and detailed sectors omitted, WORK offered and started ride 4243 while HUD pacing held automatic offers. The old random fare failure did not reproduce across 64 bases in that setup.
