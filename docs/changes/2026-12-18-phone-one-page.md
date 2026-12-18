- The phone's home fits on one screen again: the story with CALL, your trip with its button and the apps are all in view, no scrolling.
- The order card's TAKE button keeps its size while the seconds count down, so the word is never cut.

## Backlog
- fixed: F's build 21 playtest (18 Dec): the phone home was cut off on the iPhone 16 Pro Max and did not scroll; TAKE shrank to "AKE" as the car drove up
- fixed: the phone gave way too early on smaller phones (smaller tiles, no home bar with room left): wrapped text was measured before layout; UiKit.layout_now lays a screen out before it is measured
- fixed: the D-pad could jump from the first app tile to the home bar instead of the next tile

## Decisions
- none: a layout rule written into docs/design/ui-kit.md (one-page action screens, buttons keep their share of a row)
