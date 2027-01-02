extends RefCounted
## What a lane move is doing and why. Apart from traffic_manners.gd, so that a traffic Driver can name
## these without the two scripts holding each other (script memory, tools/check_load_memory.gd).

## A queued intention owns no space. A signal owns a gap, a move owns that gap
## and its swept body, and a recovery keeps the body visible until it is back in lane.
enum Move { FOLLOW, PREPARE, SIGNAL_AND_CHECK, COMMIT, CROSS, SETTLE, RECOVER, DISPLACED }
## Higher values win. A committed owner is checked before any of these intentions.
enum MoveReason { OVERTAKE, RETURN, BALANCE, SCENE_RETURN, WORKS_RETURN, BLOCKED, OBSTACLE, MERGE, BUS_STOP, SIREN }
