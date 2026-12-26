## Backlog
- fixed: from behind the car every wall and road pixel ran the tests for see-through holes that this view never opens
- found: on the Galaxy A56 (High, fresh install) the new shaders of the view from behind stopped the first switch for 7.7 s, once per install; with the old ones it doesn't stop. Fixed in 2026-12-25-view-behind-no-stop.md
- found: landmark walls with cut openings keep a `discard` in every house's shader from behind the car; a material of their own could give about 7 fps more on the A56

## Evidence

The view is a DEV switch, so players see nothing of this. Cloud, prebuilt city, 1266x585: the picture with the lean shaders equals the old one pixel for pixel
by day at High and with the old Adreno copies at Low; at night in rain only the radio card and the minimap differ.
Research and numbers: docs/research/2026-12-25-view-behind-speed.md.
Phones, car standing by day: A56 at High 49.8 -> 59.9 fps (from above 59.5), Nothing Phone 1 at Low 30.2 -> 39.8 fps (two runs, shorter sight included).
