- Town drivers now change lanes on Marszałkowska and Aleje Jerozolimskie.

## Backlog

- fixed: use the enforced crossing speed through the whole overtaking forecast and let town cars use a free lane serving their chosen exit.
- fixed: use painted or speed-scaled junction approaches for discretionary town moves and give drivers a bounded window to settle a committed pass before a camera cull.
- found: completed passes remain at zero on both streets. Few lane requests cleared the useful-travel and gap checks, and the five commitments yielded zero completed passes.

## Roadmap

- added: "Living street S5c3t: visible town overtakes and ordinary lane changes"

## Decisions

- ADR-0047

## Evidence

Full census, veto tables and run notes: `docs/design/traffic-overtake-tuning-2026-12-21.md`.

- Final round, 3 seeds per route, 300 s: ordinary lane changes per eligible car-minute Normal Aleje 1.007, Normal Marszałkowska 0.236, Busy Aleje 0.117, Busy Marszałkowska 0.104 (30 changes, 11 in view; was 0 before #1794). Completed passes 0 in 71.9 car-minutes (5 commitments, none cleared the leader).
- Why it ships with 0 passes: F chose "Tune for visible overtakes" (20 Dec card). This round delivers the visible part, ordinary lane changes that pass every safety counter; passes need another round. Passes stay correctly vetoed: the protected-interval rule (junction approaches) causes 455/406 of the vetoes. Loosening that is the next round, not this one.
- Safety counters summed over every run, all 0: reversals within 2 s, follower brakes below −4 m/s², conflicting owners, stale reservations, route rerolls, accepted protected sweeps, player footprint contacts, junction-box lateral moves. `check_traffic_bodies`: 8/8 clear passes.
- Draw calls +0 (existing indicator buffers).
