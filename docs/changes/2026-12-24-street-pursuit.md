- Sometimes a dark Pasatini tears past you with the police right behind it. They aren't after you, for once.
- Drive on and you may find the same car pulled over further up the road, with the officer at its window and the driver explaining himself.

## Backlog
- fixed: a fire engine or a chased car that had calmed down kept a racer's pull and had none of the town's manners
- found: at Busy traffic a street pursuit mostly gets stuck behind the queue and gives up unseen (Marszałkowska, 3 of 3); at Low and Normal it comes through
- found: a Kebabulo call logged "Can't make active a Viewport that is already active" twice in one play-test run (no visible effect, cause not looked into)

## Roadmap
- added: "Street events, pack 1 step 5: the police chase someone else past the player"

## Evidence
Aleje Jerozolimskie, 60 s, prebuilt city, headless desktop, chases back to back (`--pursuit=loop`) against none
(`--pursuit=0`), 3 runs each, with `--street-sample --street-route=aleje --street-seed=17 --traffic=low
--crash=van,99999,99999 --ambulance=0 --wedding=0 --probe --bench-frames=1000000 --bench-seconds=60 --road-log`:

| | off | on | a fire engine instead |
| --- | --- | --- | --- |
| traffic script, ms | 0.97, 0.88, 1.07 | 1.10, 1.11, 1.19 | 0.97, 1.00 |
| police script, ms | 0.13, 0.13, 0.16 | 0.15, 0.14, 0.16 | 0.12, 0.14 |

The longest frames come at the same seconds with it on and off (city sectors loading). +0 draw calls.
