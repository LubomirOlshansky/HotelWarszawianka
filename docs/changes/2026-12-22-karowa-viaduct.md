- The Karowa bridge is remodelled from photos and a survey: an arched gallery between its two passages, carved balustrades, six lamp posts with hanging lanterns, taller statues and warm floodlight at night. Its roads are as wide as the real ones, cobbled across, with a double line, parked cars in front and the rally's tyre marks on the bend.

## Backlog
- fixed: Wiadukt Markiewicza's roadway was half its real width on both levels (survey: 11.2 m on the deck)
- fixed: a bake pier stood in the viaduct's east passage
- found: Karowa's north-west bend leans 0.9 m across its outer lane; the old terrain does that, the wider road only shows more of it (S3)

## Evidence
- `tools/karowa_road.py --check` holds the map, the model's kerbs and the ground shader's setts to one plan (verify step `karowaroad`).
- `check_walk` records 14 cells on Karowa: the ground mesh under the wider road stays on the bank (0.67 m at one, 0.27 m or less at the rest). The road's own surface covers it; the worst one was looked at from three sides.
- The bridge's sector (s_-1_-2) is about 7 % heavier in bytes, inside the recorded limit, with fewer nodes and pieces.
