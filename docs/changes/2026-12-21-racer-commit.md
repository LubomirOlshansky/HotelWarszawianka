- Police and rivals finish the turns they start when their route changes. If one turn is blocked, they avoid it for a while and can still take the same road from another approach.
- When the player blocks the only lane of a one-way street, rivals can start a safe back-out sooner.
- Rivals keep using familiar yard shortcuts and can wait for moving traffic to clear a wrong-way shortcut.
- Rivals give up a queued lane change before taking a junction and use the road when traffic will take too long to clear a shortcut.

## Backlog
- fixed: C6a, racers could change their turn as they reached a junction or keep trying a blocked turn
- fixed: a rival yielding to a knot of crossing cars that crept now and then never reached the last recovery rung (each creep restarted its 36 s count): Mike stood 250 s on Leona Kruczkowskiego in heavy traffic (CI raceplanner). A crossing car's creep no longer restarts the count; a lane leader that moves on still does
- fixed: a rival with a town car's nose in its side stood there for good, because the crawl sweep only allowed a move that opened the shallowest contact axis (Kebabulo, 75 s in Busy traffic). It may now slide along a contact that gets no deeper

## Decisions
- ADR-0039
