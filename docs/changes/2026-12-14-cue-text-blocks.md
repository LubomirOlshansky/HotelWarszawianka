- The first-minute tips beside the controls now show their words on Android phones instead of white blocks.

## Backlog
- fixed: on the A56 (build 21 candidate 06bd927) the onboarding cue and its SKIP TIPS plate drew solid white blocks instead of letters. They were the only immediate-mode HUD text (`_pad.draw_string`) in the v2 font (UiKit.font_for, IBM Plex); every other draw_string (pedals, map labels) uses the engine font and Plex in Labels and Buttons (title tips, map chips) is fine there. The cue now uses the engine font; check_ui_kit fails on any function that draws immediate text with UiKit.font_for, directly or via a Font helper.
- found: why Plex through CanvasItem.draw_string breaks on the A56 (glyph cache vs the HUD canvas) is not pinned down; moving the cue to a Label (or proving the path on the phone) brings Plex back to it.

## Roadmap
- v1.0 checklist: "first minutes readable on every test phone" (adds)
