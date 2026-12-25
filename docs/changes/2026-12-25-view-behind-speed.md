## Backlog
- fixed: from behind the car every wall and road pixel ran the tests for see-through holes that this view never opens
- found: the first switch to the view from behind compiles its shaders on the spot and can stop the picture; prepare them ahead before players get the view

## Evidence

The view is a DEV switch, so players see nothing of this. Cloud, prebuilt city, 1266x585: the picture with the lean shaders equals the old one pixel for pixel
by day at High and with the old Adreno copies at Low; at night in rain only the radio card and the minimap differ.
Research and numbers: docs/research/2026-12-25-view-behind-speed.md.
Phones: the first A56 runs with the lean shaders are void (their stills are black apart from the HUD); being repeated.
