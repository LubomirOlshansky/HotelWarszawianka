- Cars can no longer drive into the front of the tennis stands by the stadium on Łazienkowska.

## Backlog
- fixed: `check_colliders.gd --through` found 3 m of the tennis stands' front wall drawn but not solid
- found: the stadium's own collider (site `legia`) stands up to 4 m before what is drawn on three stretches: 63 m at 1208,1578, 61 m at 1200,1408 and 33 m at 1078,1590 (`check_colliders.gd -- --sectors=1,2;1,3;2,2;2,3`; the default sectors don't include them)
