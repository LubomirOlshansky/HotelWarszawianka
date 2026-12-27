# ADR-0020: The railway is one network that owns its height; the ground follows the track

- Status: proposed (lands with #1420)
- Date: 2026-12-06
- PRs: #1420 (step 0: the rail walk and its gate)
- Area: map
- Owner: docs/design/rail-network.md; game/scripts/map_builder.gd (`catenary_plan`, the rail layers), game/scripts/trains.gd
- Guards: game/tools/check_rail_network.gd (verify step `railnet`, per 50 m cell against tools/check_rail_network_baseline.json)

## Context
F (2026-12-06) saw the track texture break up like artifacts and suspected the height mapping.
The rail walk measured it on main b9a7dbd: 7 % of the trains' car-end samples sit more than 15 cm
off the rails (4.4 m at Ochota), a quarter of the catenary feet stand in a platform, under a deck
or a roof, and 33,000 m2 of gravel, 10,000 m2 of ballast and 1,600 m2 of rails lie under the drawn
ground. The cause: a track takes whatever the ground is under it (the 10 m DEM, which contains the
platforms, the station halls and bridges, composed with ten rules), it is drawn as flat strips on
that ground with a depth bias, and trains, wires and platforms each ask the height again.

## Decision
- The railway becomes one baked network (segments split at switches, a type per segment, one
  height profile solved from evidenced control points); the ground inside its corridor follows the
  track through the TD-31 height store (ADR-0018), never the other way round. This is how network
  games do it (Cities: Skylines, Transport Fever, Trainz, Outerra; plan section 3).
- From this PR: the rail walk is a gate per 50 m cell and kind, so a fix in one place can never
  hide a new break in another; coverage floors stop an empty run passing. Fixes lower the baseline
  with `--record`.
- The catenary's spots come from one function (`catenary_plan`) that the builder and the check share.

## Consequences
- Every map or rail change runs `railnet` (~1 min, runtime index).
- The baseline only goes down; a PR that raises a cell must fix it or explain it here.

## Revisit when
The network bake lands (step 1); this record then becomes accepted with its PRs.

## History
- 2026-12-06: plan v1, Codex Astra's critique, plan v2; step 0 written.
- 2026-12-06: Ochota slice (first part): on the cutting's floor the floor wins over a footbridge's
  landing and over the grid's ripples; masts never on a platform or under a deck, portals square to
  their tracks; train cars pitch with the line. A street landing or apron over the tracks still holds
  the ground (Plac Zawiszy's street is the cover there) until the network bake gives it a tunnel.
- 2026-12-10: Plac Zawiszy is a covered way (build 20, F's comments M4): the tracks are cut on the
  street slab's two outer edge lines (`Trains.COVERED`: nothing drawn, ground solid), each a mouth
  that stops under the slab (the slab is its roof and headwall); trains run through out of sight, so
  the network stays whole (Główna's terminus is served from the east). With the street's part
  covered, no apron or landing holds the ground over the tracks' own floor anywhere. Rule that
  must not return: a track drawn in the cutting more than 1 m over its floor (held up by a street)
  is a covered way, not a track under the paving (check_rail_network HELD).
