- Cancelling the night meet while its parked cars are off screen no longer uses up the city's traffic drivers, so repeated cancels cannot leave the streets without cars.

## Backlog

- fixed: daily review 21 Dec S1 (street_meet `_release_parked` called `traffic.remove()` on persistent pool cars, which never returned them to the free pool; now `traffic.drop_parked()`)

## Evidence

`check_street_meet` now asserts the offscreen ring cars come back to the pool (fake traffic mirrors `_release`: a persistent driver is not returned by `remove()`); it fails on the old line and passes on the fix. Owner used: traffic.gd `drop_parked`, the same call crash_scenes and ev_tow use.
