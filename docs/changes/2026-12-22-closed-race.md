- A first test of closed-city racing: the streets round the Palace shut with barriers, four cars, two laps through light traffic. It sits in the settings' test page for now (TOR / TRACK).

## Backlog
- found: with seven rivals in Low traffic one of 42 did not get home in time; the test version races three
- found: a road with every lane blocked by parked cars and no way round keeps a ladder racer rocking for 150 s or more, since each reverse restarts the count to its last step (racer recovery, seen by the racer thread)

## Evidence
`godot --headless --path game --script res://tools/check_closed_race.gd -- --bench --levels=1 --fields=3`
(two laps, Low traffic, 6 draws a row):

| Test player | Wins | Mean place | Player | First to last rival | Rivals home |
| --- | --- | --- | --- | --- | --- |
| average | 0 of 6 | 4.0 | 274.6 s | 260.2 to 272.4 s | 18 of 18 |
| pro | 3 of 6 | 1.8 | 218.2 s | 220.9 to 232.1 s | 18 of 18 |
