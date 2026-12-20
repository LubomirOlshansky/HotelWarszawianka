- Groundwork for smarter lane changes: the city's road map now knows where zebras, cycle crossings, junctions, solid lines and bus lanes forbid a car from changing lane or overtaking. Drivers start using it in the next traffic update.

## Fixed

- Found: the shipped map graph drops its directional bus-lane indices after painting, so nothing could tell a bus lane from an ordinary one. The bake now keeps them as a bit mask (a Mac raw re-bake is owed).

## Roadmap

- added: "Living street S5m: road rules for lane changes and overtakes (lane graph queries)"

## Decisions

- ADR-0047

## Evidence

- City setup buckets road markings by cell and level. Exclusions and merge links are cached on
  first query for each edge. No driving code calls the queries yet, so S5m adds zero per-frame work.
- A Mac raw re-bake is owed for Aleje Jerozolimskie bus masks. Until then the fallback is unrestricted and bus lanes are not excluded.
- The traffic-bodies check compares lazy and eager tables on every edge, verifies global index
  parity, and measures setup, first-query and warmed-query costs.
