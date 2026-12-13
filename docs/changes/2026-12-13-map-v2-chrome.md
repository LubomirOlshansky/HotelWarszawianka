# 2026-12-13: the map screen in the new interface style (tabs, chips, place ticket, night look)

- The full map has MAPA / ZADANIA / KOLEKCJA tabs on top, filter chips (everything, questlines, side jobs) instead of the legend box, the tapped place as a ticket card with its buttons inside, and a sun / moon switch for a night map look (saved; the minimap follows).

## Backlog
- added: the night map look is a colour remap in the map's own shaders (map_art.gd NIGHT_REMAP + the WIDEN shader's `night`), no new meshes or draw calls (HUD 34, full map open 64, as before); saved as settings.gd `map_night` (display), default light; hud.gd `set_map_night` repaints the minimap and the full map; place names flip to light ink on a dark rim (built with Codex Sol)
- changed (design system v2 phase 3, slice 1; F 13 Dec "finish the map for tomorrow"): the big gold ZADANIA button and the legend card are gone; the "hold the map to jump" hint sits over the chips; DETAILS is a secondary button (one gold per card)
- found / later (build 22): the pin system (numbered chapter pins, owner rings, state), three zoom tiers, the stamps layer from the notebook, the NEXT line as a ticket

## Roadmap
- ticked: "Interface design system v2: map screen (tabs, chips, place ticket, light/night look)"
