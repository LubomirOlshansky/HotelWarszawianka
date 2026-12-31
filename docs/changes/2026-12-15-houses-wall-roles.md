- Ordinary houses between Hoża and Wilcza get more honest walls: exposed courtyard and rear walls keep windows that can light up at night, party walls are plain stone, and service wings and garages read as such. Low coping finishes flat roofs, with a few chimney stacks at party walls.

## Backlog

- fixed: H01, the house-types census now shares the ordinary OSM eligibility rule and bounds centre.
- fixed: H02, the photo-front check scores overlapping host outlines and reports unmatched fronts.
- fixed: H03 inside the pilot polygon only, pitched fallback roofs fit the ridge to the footprint and a skewed four-sided plan gets a hip. Flat roof dressing there uses supported coping, and flat-roof chimney stacks require a mapped party wall.
- fixed: the pilot's roof changes had leaked into every sector. The ridge fit and the skewed-plan hip, the 0.18 m flat-roof rule, and the chimney change are now keyed to the building's centre standing in the pilot polygon. A merged LoD2 run centred outside it keeps its ordinary roof even when one of its walls takes a pilot role. The rest of the city takes main's code path.
- found: the footprint that H03 was reported on (2089, -94) stands outside the pilot, so its ridge still overhangs there until the fit is approved for the whole city.
- fixed: A01–A02, street dressing builds on both roofless map stand-ins and the covered-yard check uses the shared flat map.
- fixed: A03, photo-front accuracy uses exact ratios. The modern minimum is 64.70% against the audited baseline of 22/34 (64.7059%). The classic minimum stays at 60%.
- fixed: A04–A06, LoD2 courtyard walls face the traced courtyard and exposed rear walls retain shop-free windows.
- fixed: A07–A08, the bake checks the Marszałkowska 83 setback and Hoża return against the photo fronts. LoD2 roles require the wall to lie inside the district and match the host outline or one of its traced courts.
- fixed: The exposed walls of service wings use the courtyard window shader. A traced court on the measured side of a wall takes precedence over a conflicting outline role.
- dropped: district balcony, oriel, loggia and stair-strip relief on ordinary pilot houses (F, 19 Dec). The corner and neighbour margins left almost no relief visible on the block, and the merged relief mesh still cost +2 draw calls on the Poznańska probe. Street and corner walls keep the legacy window pattern, as outside the pilot; the sector weight record of s_-2_1 stays at 50 pieces. A future relief pass would need to merge into the wall tiles with zero extra draws.

## Roadmap

- added: Review the Hoża–Poznańska wall roles pilot on both city paths at driving zoom.

## Decisions

- none: yard props removed from the pilot (planters 22-55 m from mapped paths, not visible at driving zoom) and the district balcony relief dropped by F on 19 Dec (the corner rule left nothing visible and cost +2 draw calls); no global architecture change.
