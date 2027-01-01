- Driving is smoother: the short hitch each time a new part of the city came in is spread over many frames.

## Backlog
- fixed: a hitch of 13 to 19 ms about every 40 frames of driving on both Android phones, in the frame a map sector came in and the one after it

## Evidence
Cause, from the phones' slow-frame lists of PR #2293 and the same drive replayed in the cloud: when a sector came in,
`storefronts.gd` built all its metro entrances, scooter zones and bike docks in one frame, placed all its shops
with wall rays in the next, and read the baked neon signs back from the graphics chip to add its own;
`buses.gd` read the bus shelters back the same way. A plain read-back waits for every frame in flight.

Now each site is a step of its own, at most 0.5 ms a frame after the first step; a sector that the game waits for (a jump, the
start) still gets everything at once. The signs are read ahead of time without the wait, and the shelters come from the map's index.

Cloud, the same 300 frames behind the car with 7 new sectors, `--view-bench=behind`: the work when a sector shows
36.6 to 4.1 ms in all (worst 11.0 to 0.8 ms), the hand-over 27.5 to 10.5 ms (worst 7.8 to 2.8 ms). The largest
single step left is a bike dock, 1.1 ms on average, 1.8 ms at most. Phone numbers are owed: the cloud has no graphics chip to wait for.
