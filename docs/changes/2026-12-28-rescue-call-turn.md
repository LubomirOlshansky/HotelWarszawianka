- The 112 rescue line rings again between your friends' big helicopter missions. If you let calls ring out, it no longer goes quiet for half an hour.

## Backlog
- fixed: each great helicopter mission took 112's turn one after the other, a call gap each, so with unanswered calls 112 did not ring in 15 minutes (nightly calls soak, red on main and build 26)

## Evidence
- Owner: `activities.gd` `better_first`: one friend's early turn at a time, none right after one rang.
- Guard: `check_activity.gd` "better first"; the nightly calls soak.
