- Bokiem na Narodowym, the drift quest at the National Stadium, is now driven for real: one thumb steers, the other has the gas and the handbrake, and the camera sits behind the car. Warm-up, qualifying, practice and the final all use the new car.
- In the final Hrabia drives the same car as you: chase him close in the first run, then hold him off in the second.

## Backlog
- fixed: Bokiem na Narodowym's quest, qualifying and final still ran on the old rail car
- fixed: leaving the drift track flashed PULLING AWAY! (two "away" words in drift_tracks.json)
- fixed: a slide on the stadium's grass scored
- fixed: PONÓW kept a gas pedal still held from the last run
- fixed: tyre smoke ignored the graphics level's cap on Low and Blocks
- fixed: Lena said nothing about a spin or a wall that came while she was speaking
- fixed: a fast player was past Hrabia five seconds into the run he leads; he hurries now
- fixed: tools/playtest.py could not steer and give gas together in the stadium

## Evidence
Whole finals by the test driver (check_drift_event T7): a good driver wins 3 of 3; a clumsy one (0.25 s late, shaky) wins 1 of 3, and 3 of 3 against the eased Hrabia after lost finals. The qualifying cut is 1500: a late driver's laps pay 3254 to 5094, a clumsy one's 530 to 2065.
Stadium draws in the final at High: 20 of 20 in the main pass, 0 of 8 in the shadow pass at night. The A56 number is owed with the phone check.
