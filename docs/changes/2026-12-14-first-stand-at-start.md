- A new game starts on Marszałkowska where it used to, and the first kebab stand now waits right in front of you there.

## Backlog
- fixed: F's build 21 test (14 Dec): build 20's T1 had moved the new game's start ~310 m up Marszałkowska to the Świętokrzyska stand; F wanted the stand moved to the start. START is back at (-961.6, 95.0), heading 339.8, and a new stand "marszalkowska_start" (kebab_stands.json, Marszałkowska by Sienkiewicza) puts the first ring 36 m ahead on the start's carriageway; jobs.gd FIRST_STAND points at it. The first-minute cues (gas, brake/lift, door), the first ticket and the lure keep their beats (check_first10). Guards: check_first10 holds the start spot; check_delivery puts the first stand's real ring 15-60 m ahead on the start's road.
- fixed: check_delivery's "new squares" measure sampled chains from only three stands, so one added stand swung the no-map figure by 10 points; it now starts a chain from every eighth open stand (gain +11 points before and after this change).
- found: the Świętokrzyska stand stays an ordinary stand; the radio's intro_kebab line now names Marszałkowska.

## Roadmap
- v1.0 checklist: "First minutes: first win v2 (stand in reach ...)" (keeps)
