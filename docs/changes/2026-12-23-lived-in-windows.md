- At night the windows of ordinary homes, offices and towers show real rooms: lamps, curtains, furniture, TVs, office ceilings and desks (graphics High and up).

## Backlog
- fixed: at Low the building walls cost about 0.7 ms more GPU on the Samsung A56 than in build 22; Low now uses a plain copy of the shader without the glass, room and clutter code (guards: check_shader_budget, check_shader_ids, check_tiers)
- found: shop fronts, LED walls and signs are too bright beside the lived-in windows; needs its own small change judged by eye

## Evidence
Samsung A56, 9f76a46, night, clear, prebuilt, rooms off to on, GPU ms, 2 runs a side:

| View | High | Medium |
| --- | --- | --- |
| Old street | 20.66 to 20.60 | 11.82 to 12.07 |
| Offices | 16.10 to 16.38 | 9.84 to 9.94 |
| Shops by the LED wall | 15.35 to 15.36 | 10.86 to 10.85 |
| Helicopter, still | 14.46 to 14.54 | 9.38 to 9.48 |

Draws the same within 1. Low with the plain copy: 0 pixels differ from the full shader in three views;
the A56 number is still to come.
