- The title screen no longer starts or cancels a game from a mouse wheel, the N key or a phone's doubled tap, and the map's place card, chips and NEW badge stop stealing or misplacing taps.

## Backlog
- fixed (Astra 6.3 UI review of 13 Dec, each finding verified by Opus): title 01 wheel confirms, 02 the engine's emulated copy of a tap toggled the queued start, 03 N / Esc while loading, 27 tip fade jumped on ready; map 05 a hold on the place card or a story dot jumped the car, 06 a second finger on a control kept the hold, 07 the side jobs' chip left questline dots tappable, 08 the look message kept the route buttons, 09 the card covered the clock picker, 11 a language change left freed chips, 12 / 25 the NEW badge reached over KOLEKCJA and its ink, 13 ZADANIA reopened Collection, 15 the hold coach sat on the chips and its ↑ pointed off the tab, 26 apply_look did not sync the switch, 28 map_look_chosen changed without a repaint, 29 the wheel over a control zoomed the map
- guards: check_hints (emulated copy, wheel, N while loading), check_hud (jobs chip leaves no dots, apply_look syncs the switch, controls own their presses, badge inside ZADANIA)
- open for build 22: the rest of the review (4:3 title layout, clock presets off-screen, pad focus, Large Text on the map, boot error language, EN district names, label reservation), listed in the UI redesign triage

## Roadmap
- v1.0 checklist: one interface design system (phase 1 follow-up)
