- 3D padel: Back now works while the court is loading, and going straight back in opens the court cleanly.

## Backlog
- fixed: while 3D padel's court loaded, Back did nothing (the waiting screen took no input). It now leaves at once, nothing played and nothing saved. A court that was still loading for a visit the player backed out of could also open in the next visit if they went straight back in, giving two courts. Each visit now has its own number, and a stale load stops. Guard: check_padel_door backs out while the art loads and goes straight back in, and expects exactly one court. Putting the old code back fails it with two courts.
- found: the first frames of each 3D padel visit have one hitch of about 100 to 135 ms on the iPhone 11 (the court is built in one frame, then its pipelines compile). The loading picture covers the build, but not the first frame of play. Spreading the build over frames would remove the hitch.

