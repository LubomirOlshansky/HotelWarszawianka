- Sun shadows no longer shimmer on Ultra: they move in rare small steps while parked or driving.

## Backlog
- fixed: Ultra shadows flickered on the iPhone 16 Pro Max after the smooth sun (#1641 turned the light every frame, so the shadow map was redrawn on a new grid every frame)
- found: every sun turn costs the same small shimmer in soft tree and pole shadows whatever the angle (0.45-0.65 mean frame difference at 1, 4 and 16 texels; Soft High only cuts it to 0.36), so SUN_HOLD_TEXELS (4, capped at 0.112 degrees so Medium/High maps don't hop) trades how often it twitches against how far a shadow edge hops; tune it only with parked Ultra frame differences
- found: the game clock's look colours still change once a second, a faint 1 Hz pulse at low sun (on main too)

## Decisions
- ADR-0035
