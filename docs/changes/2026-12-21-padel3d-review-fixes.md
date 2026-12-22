- 3D padel: when your partner hits the net, the game no longer tells you to change your swing. A court that failed to load once now loads again on your next visit.

## Backlog
- fixed: after the partner's (or a rival's) net ball the lost-point card gave the player a swing tip ("let go earlier"); a fault's tip now shows only for the player's own shot (review OP21-E2, tip part). Guard: check_padel3d_flow (`_tip` for players 1-3 is empty).
- fixed: the balance check passed with a broken AI (read_error 1.0 for every rival, review OP21-E3): the fast mode now holds the AI profile to its shape (each level reads, frames and aims better, mistakes a minority, the partner between Club and Elite), and the whole matrix with its bands runs nightly as `padel3dbalancefull` (local group). Guard: proven by planting read_error 1.0.
- fixed: a 3D court file that failed to load once (low memory) stayed held as broken until restart, and a failed athlete crashed on `instantiate` (review OP21-E4): `Art.retry` at each visit, and any failed file counts as broken. Guard: check_padel_door `_failed_art`.
- open, for the 22 Dec padel plan: the right-side lob beats every level (OP21-E1), the partner's net balls are 60 % of Elite's lost points (OP21-E2 tuning), "100%" spills out of the practice counter (OP21-E5).

## Decisions
- none: fixes inside padel's own checks and door.
