- Karowa looks like itself: the bright playground that was never there is gone, with a round paved corner, low hedges and a small sand spot in its place, big old trees round the viaduct's loop, parked cars along the street, a double line and the zebra between two red bays.

## Backlog
- fixed: a rubber playground 31 x 54 m east of Wiadukt Markiewicza that does not exist
- fixed: upper Karowa lay on a tilted piece of the 10 m ground grid (`road_profiles.py` entry `karowa_upper`)
- found: `tools/object_fixes.py --check` P11 flags the viaduct forecourt's seven angled cars (job 1's branch)

## Evidence
- `tools/karowa_park.py --check` (verify step `karowapark`): no rubber playground, at least 20 parked cars along upper Karowa, none in its lanes, no tree in the street.
