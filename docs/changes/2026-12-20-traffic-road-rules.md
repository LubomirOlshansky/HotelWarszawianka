- Groundwork for smarter lane changes: the city's road map now knows where zebras, cycle crossings, junctions, solid lines and bus lanes forbid a car from changing lane or overtaking. Drivers start using it in the next traffic update.

## Backlog

- Found: the shipped map graph drops its directional bus-lane indices after painting, so nothing could tell a bus lane from an ordinary one. The bake now keeps them as a bit mask (a Mac raw re-bake is owed).

## Roadmap

- added: "Living street S5m: road rules for lane changes and overtakes (lane graph queries)"

## Decisions

- ADR-0047

## Evidence

- `bm` (graph edge bus mask) and `road_rule_marks` (global stop/solid/bus/centre paint rows in the sector index) are new index content. No count recorded in `check_map_data.py` or the archive's "Map data" moves; the store chain re-bakes the sectors, and audit reads `sectorweight` + `check_map_data` from that run. The index JSON grows ~109 KB, parsed at startup (phone setup cost goes with the stack's bench round).
- City setup buckets road markings by cell and level. Exclusions and merge links are cached on
  first query for each edge. No driving code calls the queries yet, so S5m adds zero per-frame work.
- A Mac raw re-bake is owed for Aleje Jerozolimskie bus masks. Until then the fallback is unrestricted and bus lanes are not excluded.
- The traffic-bodies check compares lazy and eager tables on every edge, verifies global index
  parity, and measures setup, first-query and warmed-query costs.
