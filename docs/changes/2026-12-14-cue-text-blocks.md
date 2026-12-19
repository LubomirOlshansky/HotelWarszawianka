- The first-minute tips beside the controls now show their words on Android phones instead of white blocks.

## Backlog
- fixed: on the A56 (build 21 candidate 06bd927) the onboarding cue and its SKIP TIPS plate drew solid white blocks instead of letters. They were the only immediate-mode HUD text (`_pad.draw_string`) in the v2 font (UiKit.font_for, IBM Plex); every other draw_string (pedals, map labels) uses the engine font and Plex in Labels and Buttons (title tips, map chips) is fine there. The cue now uses the engine font; check_ui_kit fails on any function that draws immediate text with UiKit.font_for, directly or via a Font helper.
- found: reproduced in the cloud (Godot 4.7.2, OpenGL on llvmpipe) and on the Mac: an imported Plex FontFile drawn with CanvasItem.draw_string renders every glyph as a solid block, at any size and with or without UiKit.font_for's fallbacks, until some Label or Button in the tree uses that font; then the same draw_string is clean. The title and map use Plex only in Labels/Buttons, so they were fine; the HUD in a driving scene has no Plex Label. A likely engine cause (glyph cache / oversampling level registered only by controls) is not confirmed. To bring Plex back to the cue: draw it in a Label, or prove a warm-up on the phone, then lift check_ui_kit IMMEDIATE_FONT.

## Roadmap
- v1.0 checklist: "first minutes readable on every test phone" (adds)
