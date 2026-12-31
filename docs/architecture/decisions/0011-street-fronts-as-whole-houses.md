# ADR-0011: Ordinary houses get fronts as whole houses from data, not slabs laid on the walls

- Status: accepted
- Date: 2026-12-06
- PRs: #1394 (pipeline + Dobra); #1412 (Jagiellońska, cover probe) open
- Area: map
- Owner: game/data/street_fronts/SET.json, game/scripts/landmarks/fronts.gd, `_mf_site` (landmarks/common.gd), tools/front_set.py, the street-fronts skill
- Guards: verify steps `fronts1` through `fronts3` (check_fronts.gd checks closed roofs and the COVER case from #1412 for plain houses inside dressed ones), plus `sectorweight` and `check_solids` re-recorded per set

## Context
Half the road-visible walls in the centre were generic (2,975 buildings, ~104 km of frontage,
measured 5 Dec on main 385dc97). The earlier photo fronts were slabs over the LoD2 walls and left
gaps at the eaves that F saw. One-off landmark code per house does not scale to thousands.

## Decision
- A street set is data: each house is a row (kit parts, bay rhythm, three colours, the LoD2 roof:
  eave, ridge, open edges, pitched where LoD2 is pitched), built whole by `_mf_site` as a quiet site
  `sf_<id>`.
- Houses whose roof rises more than 6 m across (SPLIT) are dropped until they have cuts.
- Photos: Street View one per 25 m inside the daily cap (F, 2026-12-06), Mapillary, Panoramax.
- Each set is its own PR with its sector weight and solids recorded.

## Consequences
- The plain house type still draws every undressed wall; a dressed house replaces it whole.
- A set adds triangles and bytes to its sectors; the sector weight ratchet (ADR-0015) sees it.

## Revisit when
The Muranów A/B (zone shader against kit) shows a cheaper way for estates.

## History
- 2026-12-06: #1394 merged; written (backfilled).
- 2026-12-31: The guard runs in three CI parts. Part 1 runs the probe selftest.
