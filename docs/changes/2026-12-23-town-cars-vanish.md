- Cars no longer disappear in the middle of the city: a few one-way streets ended where cars may not go.

## Backlog
- fixed: town cars turned into one-way streets that end at a street closed to them (Ossolińskich at Krakowskie Przedmieście, 28 in all) and were wiped away in full view; `lane_graph.gd` `e_stub` marks them, `traffic.gd` neither starts a car there nor turns one in (`check_edge_roadworks.gd` W2 asks the traffic's own choice)

## Evidence
Seen in the helicopter reel's draft (F, 2026-12-23): a car came out of Ossolińskich and was clipped away on the crossing.
The marks are worked out once with the edge roadworks; a turn costs one more array read.
