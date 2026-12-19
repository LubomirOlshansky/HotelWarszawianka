- On the map, the place card has a ✕ and a tap on the map beside it closes it, the map no longer shows a dark band past the city's edge, and the clock's time no longer touches its pill's edge.

## Backlog
- fixed (F, iPhone 16 Pro Max, 14 Dec): the full map let the centre reach the city's bounds, so half a screen past the edge showed MapArt.OFF_MAP (dark navy) as a band or strip; `_place` now stops the view at the edge on any axis where the city is wider than the view, and OFF_MAP is a quiet warm paper beside LAND for what is left
- fixed: the place card could only time out; `close_card()` from its new ✕ (a sibling over the card's corner, 44 pt) or from a tap on the map that hits no mark
- fixed: the clock pill's words were right-aligned on a 4 pt margin; the box now keeps 34 pt for the sun / moon and 16 pt on the right
- guards: check_hud (zoomed-in pan past the city shows no off-map ground, clock margin, card ✕ inside the card and touch-sized, ✕ and a tap beside the card close it)
- next: map hub v3 (real tabs, side sheet, no top banner), F chose it 14 Dec; plan /mnt/project-files/ui-redesign/hub-v3/

## Roadmap
- v1.0 checklist: one interface design system (map v2 fixes)
