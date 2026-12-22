- A first test of closed-city racing: the streets round the Palace shut with barriers, four cars, two laps through light traffic. It sits in the settings' test page for now (TOR / TRACK).

## Backlog
- found: with seven rivals in Low traffic one of 42 did not get home in time; the test version races three
- found: a road with every lane blocked by parked cars and no way round keeps a ladder racer rocking for 150 s or more, since each reverse restarts the count to its last step (racer recovery, seen by the racer thread)

## Evidence
`check_closed_race -- --bench` (6 draws a row); see the pull request.
