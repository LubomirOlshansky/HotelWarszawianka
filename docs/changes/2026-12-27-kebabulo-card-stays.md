- Kebabulo's first job now waits 45 seconds for your answer, so you can read it before you pick FLY or DRIVE.

## Backlog
- fixed: the opened job of the Secret customer used the ringing call's 20 seconds, so a new player who read slowly lost the card (the phones' night test saw it go twice)

## Evidence
- Played in the cloud (touches, `--nosave`, `--tajny`): the call answered, nothing pressed for 30 s, the card still up, FLY started the flight.
- Owner: `activity.gd` (`opened_life`, `life_now`), set by `tajny_klient.gd` from `pacing.json` "opened_life". Every other activity keeps one time for the call and the offer. The ringing call keeps its 20 s and its two calls back.
- Guard: `check_tajny.gd` (the opened job outlives twice the ring's time, and still ends with nothing taken).
