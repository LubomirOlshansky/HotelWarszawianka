# ADR-0045: Traffic-light heads bind to their junction by geometry, in the map's last pass

- Status: proposed (lands with #1749)
- Date: 2026-12-20
- PRs: #1749
- Area: pipeline
- Owner: tools/signal_bindings.py (`apply`, `validate`), called last by every writer of `signals` or `graph`
- Guards: check_map_data (`signal bindings`: every bound head has a stop of its own controller and group within 30 m on its level; one pair per head), verify step `signalbindings` (fixtures: mid-list delete, reorder, insert, repeated apply), check_post_passes (the pass is idempotent), traffic.gd `_build_lamps` (a count or stride mismatch binds nothing and says so)

## Context
`graph.poles` held one controller/group pair per signal head, matched to `signals` by list
position. `bake_graph` wrote it, then `final_poles`, road_smooth's crossing kit, `object_fixes`
and the grafts dropped, moved and added heads. By 2026-12-20, 1,230 of 1,266 lit heads showed a
junction's phase from far away (median about 2 km from their own controller; pole 802 on
Marszałkowska ran Wspólna × Krucza, 565 m off). Nothing checked it. Found by the street furniture
review (Astra 6.3), verified by Opus.

## Decision
- A head's pair is decided from the FINISHED map: the nearest stop line of the graph within 30 m
  on the head's level, its road axis within 35° of the head, scored by distance plus 0.2 per
  degree; two approaches within 3 m of score leave it unbound. Crossing-kit heads are decorative
  (unbound). Unbound is `[-1, 0]`.
- `signal_bindings.apply` runs as the last step of every tool that writes `signals` or `graph`;
  a new writer calls it too. No pass keeps a positional join to an earlier list.
- Runtime never searches for a junction; it trusts the baked pairs and refuses a list whose length
  does not match.

## Consequences
- 113 heads are unbound (81 decorative, 32 without a clear approach) and show only their painted
  housing.
- A new pass that edits signals costs one call to `apply`; forgetting it fails check_map_data.

## Revisit when
Signal heads become objects with their own ids (the street furniture catalogue's resolved
records), carrying their approach from the source.

## History
- 2026-12-20: written with the fix.
