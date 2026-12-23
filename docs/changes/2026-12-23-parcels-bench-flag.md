## Backlog
- fixed: a phone bench had no way to play the parcel avalanche for certain, or to leave it out of the same build (`--parcels=1`, `--parcels=0`)

## Evidence
`--parcels=SHARE` sets the parcel avalanche's share of the small street scenes for one run, so one build can be benched with it (`--parcels=1`) and without it (`--parcels=0`); the other scenes beside the kerb stay out of both. Both on the same drive along Hoża: `--street-sample --street-route=hoza --street-seed=17 --clock=11:00 --crash-log --probe --bench-frames=1000000 --bench-seconds=60`. Headless on the prebuilt city: with it the log says "crash: parcels: the turn" about 30 s in; with 0 the run ends with "crash: end (0 placed, 0 cleared)".
