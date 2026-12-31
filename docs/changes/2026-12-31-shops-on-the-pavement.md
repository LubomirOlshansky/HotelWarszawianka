- More shops, entrances and ground-floor windows stay above the pavement on sloping streets.

## Backlog
- fixed: buried ground-floor openings on sloping profiled street fronts
- found: some shader windows and villas still use the lowest corner for their ground-floor row

## Roadmap
- added: "Street fronts: ground-floor openings meet the pavement on sloping streets"

## Evidence

- On real terrain, 101 houses had recorded ground openings more than 0.25 m below pavement before grading. With grading enabled, zero did.
- The wider survey found 131 houses before and 37 after, including buried shader rows, villa fronts, court windows and other faces on houses with authored openings.
- Across 1,138 houses, the real-terrain mesh dropped from 1,567,516 to 1,521,912 triangles. Every house fits its budget. All 1,138 flat-ground mesh streams match the baseline byte for byte.
- The terrain guard passed with 9,462 automatic units and took 20.71 s for the street-front pass. Forcing legacy placement made the guard report 263 problems.
