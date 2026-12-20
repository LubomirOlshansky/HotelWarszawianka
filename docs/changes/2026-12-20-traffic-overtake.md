- Drivers can signal and pass slower cars or buses, then move back when there is room.

## Backlog

- Cars, taxis and vans can pass a slower leader using the same lane rules, signals and gap checks as other town lane changes.
- Drivers keep their chosen road and wait until they have cleared the vehicle before returning. A nearby slow vehicle can keep them in the passing lane.

## Roadmap

- added: "Living street S5c3: ordinary overtaking and safe returns"

## Decisions

- ADR-0047

## Evidence

The traffic-body guard uses Marszałkowska edges 1793 and 4965 and the synthetic Testowa road.
The runtime census counts opportunities, completed passes and lane changes, return opportunities,
reversals and braking by followers. The move uses the existing indicator and vehicle instance
buffers with zero added draw calls.

The clear fixtures completed all five passes and all four available returns. The wreck guard
matched S5c2 with six cars clear in 57.6 seconds. The median of five interleaved headless traffic
stands for the reviewed policy moved from 0.603 to 0.617 ms mean and 0.731 to 0.743 ms p95.

The route review added a rejection funnel and 300-second Busy runs on Marszałkowska and
Aleje Jerozolimskie with seeds 17, 43 and 71. Drivers now retain their slower-leader
observation while approaching admission range, reserve the outward move at an enforced
crossing speed, and check that they can clear the leader before their roads diverge.

The six runs recorded 87 opportunities across 29.42 eligible car-minutes. Of the 76
requests that served the chosen exit, 32 had useful travel and six met the comfort and
incentive thresholds. The sweep vetoed all six. Both street rates stayed at zero, below
their provisional bands.

The road-split review adds the road-rule and sweep rejection details to the census. An
active pass can follow two aligned lanes through a straight degree-two split. A real
junction keeps its protected approach. A moving target-lane leader can allow a signal
to begin. The full emergency-braking sweep still gates lateral movement at commitment.
The expanded fixtures completed seven clear passes and all five available returns,
including a pass through a split. A target leader that stopped during the signal
prevented the crossing.

The five final interleaved 90-second stands measured a median increase of 0.010 ms mean
and 0.019 ms p95 versus S5c2. The race guard outcomes and simulated times matched S5c2.

All six final Busy samples completed 300 moving seconds. Marszałkowska recorded 28
opportunities in 14.61 eligible car-minutes and Aleje Jerozolimskie recorded 59 in
15.45. Two passes on Aleje reached commitment. Neither route recorded a completed pass
or ordinary lane change in view, and both rates remain below their provisional bands.
All safety counters stayed at zero.
