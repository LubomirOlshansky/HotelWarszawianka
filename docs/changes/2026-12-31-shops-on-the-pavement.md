- More shops, entrances and ground-floor windows stay above the pavement on sloping streets.

## Backlog
- fixed: buried ground-floor openings on sloping profiled street fronts
- fixed: buried legacy rows, punched shader windows, villa openings and automatic faces on houses with authored openings
- found: the original mesh probe also missed some villa door leaves and small panes. The expanded terrain guard samples their emitted openings directly.

## Roadmap
- added: "Street fronts: ground-floor openings meet the pavement on sloping streets"

## Evidence

- On real terrain, 101 houses had recorded ground openings more than 0.25 m below pavement before grading. With grading enabled, zero did.
- The wider survey found 131 houses before and 37 after, including buried shader rows, villa fronts, court windows and other faces on houses with authored openings.
- Across 1,138 houses, the real-terrain mesh dropped from 1,567,516 to 1,521,912 triangles. Every house fits its budget. All 1,138 flat-ground mesh streams match the baseline byte for byte.
- The terrain guard passed with 9,462 automatic units and took 20.71 s for the street-front pass. Forcing legacy placement made the guard report 263 problems.
- A fresh baseline at `ae8a9a8` reproduced the 37 houses. The supplied survey predates the ground-row change at Tamka 34 and already differs from the fresh baseline in 56 real-terrain hashes and one flat hash.
- The follow-up brought the survey from 37 houses to zero over 0.25 m. The largest remaining measured overlap is 0.248 m, within the mesh-opening tolerance. The 25 further changed houses are 18 villas with buried doors or small panes the survey missed and seven houses whose shader rows overlapped the pavement by less than 0.25 m.
- The paired real-terrain builds went from 1,521,836 to 1,519,822 triangles, a reduction of 2,014. Every house fits its budget. All 1,138 collider hashes and all 1,138 flat-ground mesh hashes match the fresh baseline.
- With the new placement disabled and k0 still active, `check_site_ground` exited 1 with 67 problems across 62 houses. It flagged legacy, shader, villa and court openings, and automatic faces on authored houses. The six requested `check_fronts` sets, the headless facade-kit sampler and `check_architecture` passed.
- With the fix restored, `check_site_ground` passed across 1,139 sites. The street-front pass checked 24,725 automatic units and 641 floor datums in 21.38 s.
