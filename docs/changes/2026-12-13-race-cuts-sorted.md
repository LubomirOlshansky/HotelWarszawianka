- Rivals still take shortcuts through Warsaw. When a crossing is occupied, they take the road. If someone steps into a shortcut after entry, drivers brake and can back out if the crossing stays blocked.

## Backlog
- found: any later re-bake that changes centrum.json edges, footways, pedestrian zones, plazas, kerbs or steps fails check_race_cuts as stale until `tools/race_cuts.py --classify` is re-run (intended; map-bake owners add that step, docs/architecture/pipelines.md)

- fixed: R0b classifies every entry lane and exit with the Bézier the game drives. A direction is rejected if any variant fails. Of 600 legacy cuts, 474 have an approved direction and 126 are unavailable both ways. Of 1,200 directed entries, 731 are approved, including 470 with crossing spans. The bake rejects 39 for following a footway, 15 for pedestrian-zone incursions and four for mapped steps. A further 391 have no driven variant and 20 have unmatched endpoints. Ordinary kerbs remain traversable. The terrain file was unavailable, so the original slope and terrain step results were carried forward.
- fixed: Crossing spans cover all approved variants and merge when multiple IDs snap to the same pair. Regression fixtures cover cuts 106, 152, 284 and 364. Frozen fingerprints from the unclassified data verify the original ownership of all six ladder rungs. Viable cuts before and after are Janusz 263 to 238, Słoik 0 to 0, Bartek 207 to 196, Seba 300 to 277, Zbyszek 512 to 474 and Mike 287 to 261.
- fixed: A refusal picks a road immediately with road-only distances prepared before the approach. Traffic slices replanning and refreshes later legs. Racers with equivalent exclusions share shortcut tables and distance searches. Crazy Route invalidates prefetched fares and uses the filtered links to pick replacements.
- fixed: Drivers check approaching curves at staggered 10 Hz, when the trajectory changes and at commitment. The walker index reuses storage and tracks membership changes. Static crowd figures wait for committed corridors to clear. A racer blocked in a cut brakes each update, then backs out after a short wait if needed and checks walker clearance in reverse.
- found: In a 600-frame headless fixture with eight Street Meet drivers approaching the same mapped crossing, clearance averaged 0.276 ms per frame and index updates averaged 0.134 ms. Combined p95 was 0.615 ms and the maximum was 1.881 ms. All eight committing together took 1.616 ms. Eight simultaneous refusals took 1.311 ms, and the largest later refresh slice took 2.201 ms. These are Linux headless timings.
- found: The quick racebench passed, with all 44 race times matching the baseline. The clear-road matrix passed Route sense, Pack order and Ladder curve. All 67 comparable results matched the baseline for time, mean speed and cuts taken.
- found: A Mac re-bake of race cuts with terrain is still owed. Classify mode carried forward the legacy terrain slope and step results. `tools/race_cuts.py --classify` reproduces `race_cuts.json` byte for byte.

## Roadmap

- ticked: R0b, classify legacy race shortcuts and check live pavement crossings before committing.
