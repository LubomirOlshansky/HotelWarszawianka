- The Spire's lift has a second floor: 38, Circle Back, the office chair race in 3D. Pick it on the lift's panel beside floor 45 (the pixel Grand Prix), pick who rides in the lobby, and race seven colleagues through reception, the trading floor, the print room, the pantry and the boardroom with drifts, back kicks, Full Circle, nitro, AB panels and nine office documents. Same pay, slots and story as floor 45. Phones on Low or Medium graphics keep floor 45 only.

## Backlog
- fixed: floor 38's art was ~24 MB in the download (every repeated desk stored, the stock chair in each rider, lossless textures); now ~8 MB, the same look (F 2026-12-18)
- found: Circle Back's garage (chairs, kits, credits), Appeal, Time Trial and the After Hours ghost event are not in yet; the lobby menu offers Race only
- found: the finish gallery's crowd and the floor's rider reflections stand still on floor 38
- found: the reference's libm and V8 differ in the last bit, so 6 of 96 long replays drift late (no port of libm, P20)

## Roadmap
- added: "Circle Back on floor 38: garage, Appeal, Time Trial, After Hours ghost, then the 2D race retires"

## Decisions
- none: the tier gate is a feature's own switch on the existing quality levels (`GameCtx.quality` hands main.gd's level to activities, no new tier or budget); floor 38 on by default from High up, Low and Medium keep floor 45 (release thread 2026-12-18)
