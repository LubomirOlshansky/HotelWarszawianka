- Roadside scenes can appear along the road you are following, including after a navigation reroute.

## Backlog

- fixed: Roadside placement could follow the turn arrow's bearing onto an unrelated road.
- fixed: Street reports now distinguish readable authored situations from background cues and require the important actors in a visual group.

## Roadmap

- ticked: "S7a: shared route-ahead geometry and honest exposure"

## Decisions

- ADR-0050

## Evidence

For E1a and E1b, use `TargetRoute.route_snapshot()` when navigation is shown and pass it to
`RouteAhead.candidates(graph, snapshot, player_at, heading, speed, request)`. An empty snapshot
uses the current directed road. `RouteAhead.current_road(graph, player_at, heading)` returns the
current edge, lane and distance along the edge. Prepare a `RouteAhead.Request` with the arrival
window, road room, side, road classes and surfaces. Speeds are in m/s. The owner keeps its countdown,
checks peer `moment_status()` before placement, and calls
`TargetRoute.route_snapshot_valid(generation, revision)` before using a saved guided candidate.

`tools/street_sample.sh --headless --runtime` reports both movement clocks, the broad and curated
exposure counts, authored preparations, concurrent road situations, and road-owner CPU time. The
runtime option uses the same route and seed fixtures with diagnostic projection.

On the paired headless runtime Marszałkowska fixture, seed 17, broad exposure held at three
moments. The hazards van became readable at 105.6 seconds after S7a, down from 119.0 seconds
on the baseline. Both movement clocks recorded 120.0 seconds after S7a.

Across the six paired runtime fixtures, broad exposure held at ten. The baseline credited two
of six authored preparations. S7a credited both of its two, exceeding the 65% gate. Both were on
Marszałkowska. Hoża and Powiśle finished with zero authored preparations after S7a. The revised
peak was one consequential road situation.
