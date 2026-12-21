- Nothing changes in play: Bokiem na Narodowym keeps its stadium car park when the night meet moves to the left bank in build 23.

## Backlog

- fixed (before it broke): drift_event.gd found its car park through street_meet.gd's MEETS "narodowy" row, so moving the night meet (Astra plan v2, Opus review 21 Dec) would have put Bokiem's gate at INF with no error; the gate is now Bokiem's own GATE_SPOT, guarded in check_drift_event E1
- found: check_drift_event printed OK while drift_event.gd failed to compile (a member clash with drift_stadium.gd's GATE); the check's own expectations ran on a null event without failing

## Roadmap

- adds: "Night meet build 23: left-bank route (Teatralny, Bankowy, Marszałkowska, Aleje drag), PR0 of 6"

## Decisions

- none: owner stays drift_event.gd; street_meet.gd MEETS is the night meet's alone
