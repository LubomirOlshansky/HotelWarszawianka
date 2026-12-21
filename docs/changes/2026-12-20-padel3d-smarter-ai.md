- 3D padel: smarter partners and rivals. They read the ball better, cover for each other, wait for the ball off the glass, and miss only under pressure. Rallies are longer, and Elite is clearly harder than Club.

## Backlog
- fixed: AI players refused to swing at reachable balls on one random roll per shot (18 % of serves on Club, partner included); now mistakes depend on pressure and are visible swings (Astra PA2). Guard: check_padel3d_balance counts "returnable ball, no swing" (21 of 40,008 comfortable chances).
- fixed: the run planner ignored acceleration, the partner's cover flipped 6.4 m on 2 cm, receiver calls reversed late, and planned glass returns were played early (PA3, PA4, PA5). Guards: check_padel3d_balance (late receiver changes, contradicted calls, glass share) and check_padel3d_sim (forecast parity, 4 ms p99.9).
- fixed: shared height/reach rules for plan and contact, 1v1 training aiming at an absent player, stale "Shot ready", lesson grading the wrong release, swipe power tied to frame rate (PA6, PA7, PA9, PA10, PA11).
- found: rally length with a steady hand, before and after: Club 8.2 to 10.5, Tour 11.7 to 14.6, Elite 15.3 to 19.2 hits (Costa 11.0, 16.4, 18.6); glass share 15-17 % to 21-23 %; Elite wins 22 points fewer for the player than Club. Bot-only wall share 20-24 % against Costa's 26-27 %.

## Decisions
- none: the AI profile is padel's own simulation tuning, not a global-architecture choice.
