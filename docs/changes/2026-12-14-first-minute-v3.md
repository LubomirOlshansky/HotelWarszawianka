- A new first minute: a short card shows how to drive, then you drive freely for a few seconds before an arrow leads you to Pan Zdzich's kebab stand right ahead; the first order needs no ticket to accept, and the receipt opens the helicopter and the phone.
- The first kebab stand on Marszałkowska no longer stands on the asphalt.

## Backlog
- fixed: first minute was a mess (order card at once, F 14 Dec build 21 test); one line at a time, ≤ 5 words, controls card with ZNAM GRĘ / SKIP TOUR
- fixed: kebab stand on the street (the first stand's kiosk inside Marszałkowska's carriageway); check_delivery off_road now guards every stand against carriageway, parking strips and road widths
- fixed: Astra review v3 F01-F05, F06 (quit on the receipt kept no win), F07, F08 (police pull-over cost the order), F09 (map pin vs the stand), F10, F11, F14 (radio during the lesson), F15 (roadside incidents during the lesson), F16, F17, F20, F22, F23
- fixed: Astra round 2 R01-R04, R06, R08-R10, R12-R20 (Opus + Astra lanes); Autopilot: English delivery line said GORĄCY
- found: round 2 R05 (manual chapter before the first job resumes at spawn), R07 (a chase still runs the guided order's clocks), R11 (missed-call retry state not saved), R21 (unavailable counters' rings stay visible) left for build 22
- found: Astra review v3 F13 (finger once per save), F19 (manual chapter during the lesson), F21, F24 left for build 22

## Roadmap
- ticked: "First minute: controls, free drive, arrow, first delivery"

## Decisions
- none: the first minute's phases (controls, drive, pickup, deliver) live inside first10.gd, the existing owner of the opening; jobs.gd only reads its first_hold / first_only / first_guided flags. No new owner or pattern across systems.
