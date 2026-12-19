- At night the whole Palace of Culture glows warm gold again, tower included; its top no longer turns white.

## Backlog
- fixed: since #1622 the Palace tower's ordinary-night light was greyed and tinted blue (`palace_night` in building.gdshader), so the top read white on the phone (F, build 21 candidate 3ef60ab8, iPhone 16 Pro Max). The tower now uses the same warm gold as the wings; #1622's light shape (pools from the terraces, clock ivory, spire foot) is kept.
- fixed (guard): check_palace_lights.gd now fails if any colour in `palace_night` is not warm (red >= green >= blue) or the stone is mixed towards grey.

## Decisions
- none: a colour fix inside the existing per-landmark night light.
