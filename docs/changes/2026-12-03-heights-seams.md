- Fewer drops through the bridges: the car no longer falls through the gaps between a bridge's lanes, tracks and footways, at its joints, or on the bend of Most Poniatowskiego's west approach.

## Backlog
- fixed: TD-31 kind A (docs/design/heights.md 4.6): the gaps between bridge pieces are seams made once at setup and saved in the prebuilt city, and the per-read searches (STRIP, FILL_SEAM, DECK_JOINT_SLACK) are deleted. Walk check: falls 2 to 0 (Most Poniatowskiego's 1.3 m bend wedge), hidden falls 1,390 to 0, the gaps across decks 14 (Andersa, a 2 mm crack at the deck's end) and 4 fixed, no new or worse finding anywhere
- found: the W-Z tunnel probe by Plac Zamkowy still drops at the portal (a tunnel level, for PR 4); Python's check_roads keeps the old approach-slit rule because bake_structures' walls read it

## Roadmap
- ticked: "TD-31 phase 1 PR 3: seams between level pieces, the strip search deleted"
