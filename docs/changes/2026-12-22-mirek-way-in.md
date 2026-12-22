- You can drive into Mirek's workshop on Grzybowska again: the fence across his forecourt is gone, and there is concrete where the mud was.
- Mirek's is easy to find now: a tall neon sign by the road, a spanner on the roof, lit arrows to the bay and a blue light over the forecourt when you are near.
- Both maps show his spanner bigger, and the full map has his name under it.

## Backlog
- fixed: F 2026-12-21: Mirek's workshop could not be entered. OpenStreetMap maps the plot as a fenced building site; its fence ran solid across the forecourt and its dirt covered the concrete. A landmark can now take its ground out of a mapped site (`site_free`), in both city builds.

## Evidence
`check_stuck_spots` drives in from the street, from F's spot on the pavement, and back out. All three fail with the fence, all three pass without it. `check_barrier_look` case 11 holds it for every `site_free` ground: no fence, collider, soft segment, panel or dirt inside, everything outside kept, a real map line cut. The map loses 34 fence panels (132,536 to 132,502 on the flat map). The marker is one draw call (ring and column in one mesh, `beacon.gd` `joined`), no light, off beyond 260 m.

`check_spec` now knows a building with no real counterpart (INVENTED, only this one): it can have no street, night or 3D photo, so those are not asked for; its sides and its night are still written out.

No decision record: `site_free` is a landmark's list like `tree_free` and `parked_free`, not a new owner or pattern.
