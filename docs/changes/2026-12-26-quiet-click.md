- Buttons answer with a quiet click, and long names of cars and places get smaller instead of ending in "…".

## Backlog
- fixed: most buttons gave no sound at all (map filters, garage tabs, settings). Every kit button now ticks once, unless the
  press has a sound of its own; Promo Mode stays silent because the player films there. Owner: `ui_kit.gd` `clicks`, the sound
  `tap` in `Sfx.UI`, so it follows the Effects slider
- fixed: the place sheet's title and the garage's car name shrink to fit (Godot 4.8's `resize_font_to_fit`,
  `ui_kit.gd` `shrinks`)
- found: Godot 4.8 has press sounds in the theme, but a theme set on the root does not reach menus under a CanvasLayer, and the
  engine's player ignores the Effects slider, so the kit's own `clicks` does it
