# ADR-0050: Street encounters read one route-ahead geometry owner

- Status: proposed (lands with #1816)
- Date: 2026-12-21
- PRs: S7a
- Area: city
- Owner: game/scripts/target_route.gd, game/scripts/route_track.gd, game/scripts/route_ahead.gd, game/scripts/road_rules.gd
- Guards: targetroute, roadlife, crashes, pacing

## Context

Scene placement aimed at the navigation arrow even when the arrow and the drivable path diverged at a junction. The wedding convoy already walked compatible graph edges on the driver's road. Future encounter owners need the same geometry and a way to detect a reroute to the same destination.

## Decision

Navigation publishes a bounded snapshot of the displayed track, including provisional reroutes. The target generation identifies the destination opportunity. The route revision identifies the path and survives trimming travelled geometry. The pure route-ahead helper samples that path, or walks compatible road edges when there is no guidance.

Encounter owners keep their own countdowns and publish their active, prepared and recently visible status through direct callables. Big moments (a scene with police, an emergency run, a wedding) share one slot. Small ones (a van, a bump, a club's performance, a scooter's stop) have a gap of their own, so an active big one does not silence them. Each owner remembers which kinds the player saw, and statuses carry ages, not times. The shared road rules resolve competing preparations using their local times and stable site keys. The exposure registry observes lifecycle transitions for the census.

## Consequences

Placement calls can check a snapshot before spawning. A stale preparation can retry against the new route. Physical junctions, road level, usable lane span and road closures constrain placement. The geometry query runs only on placement attempts, with eight results at most and no distance-field search.

## Revisit when

The club and small-crash owners need a geometry constraint the shared request cannot express, or phone evidence shows that the current lookahead budget costs too much.

## History

- 2026-12-21: introduced with S7a.
- 2026-12-22: two sizes with their own gaps, the memory of kinds, clubs and scooters join (docs/design/eventful-drives.md, step 1).
