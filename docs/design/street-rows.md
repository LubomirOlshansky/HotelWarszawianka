# Street rows: real doors and shops on ordinary walls

F, 2026-12-31: look at a street from above, mark what stands where, where the entrances and shops must be, then add what is
missing. Ordinary houses (measured walls, map walls and modelled street blocks) have a painted ground floor that does not know the
real street. A street row puts the ground-floor kit (docs/design/shopfronts.md) on such a wall, with the real order of doors, gates and shops.
Upper floors stay as they are.

Which walls come first: how many simulated drives pass a wall times its bare length, 1 January 2027 (Wilcza, Żelazna, Koszykowa, Poznańska,
Aleja Solidarności, Jana Pawła II, Kopernika, Mokotowska).

## The data

`game/data/street_rows/STREET.json`:

    {"street": "Wilcza", "walls": [
      {"id": "wilcza_07", "a": [x, z], "b": [x, z], "len": 21.4, "kit": "kamienica", "seed": 7, "base": "#c9b79c", "plinth": "#8f867b",
       "frame": "#efe8da", "units": [...], "signs": [...], "awnings": [...], "src": "Mapillary 2025-06, photo 2", "sure": "high", "note": "..."}]}

- `a` is the left end as seen from the street, `b` the right end: the map's outline. One wall a line.
- `kit`: kamienica, mdm, pawilon, interwar, blok or biuro (docs/design/shopfronts.md says which house is which).
- `units`, left to right, each with `k` (shop, door, gate, window, garage), `at` (its middle, metres from `a`) and `w` (width, 0.9 or more).
  Between units is wall. At least 0.15 m between two units and 0.25 m to either end. A shop has a `trade` from shopfronts.json; it may have
  `sill` (a window's, metres over the pavement; else the kit's usual one), `name`, `band: [paint, WORD]`, `blade` (a hanging sign), `glazed`, `arch`, `paint`, `dark`, `closed`, `number`.
- `signs`: `{"over": [from, to], "text": "PIEKARNIA", "style": "red letters, lit"}`. `awnings`: `{"span": [from, to], "color": "#...", "text": "..."}`.
- Words are Polish, plain trades or our own jokes, never a real shop's name. At most one name sign a shop.
- The colour drawn is 65 % the wall over it and 35 % `base`: the game's houses have colours of their own, and a ground floor in the photo's colour
  read as a strip pasted in front. Tenement and MDM rows get beds of stone (`courses`) unless the data says otherwise.
- `sure`: high (seen in a photo), medium (part seen), low (only the map's points and the kind of house).

`tools/check_street_rows.py` checks the files without the game.

The drawn wall supplies the first-floor datum and the plane. A row needs the same facing, a line within 1.6 m, and at least 90% overlap.
Unit widths, centres and signs scale together to the fitted span. Each unit takes its own pavement height. The sector containing the survey midpoint
puts the whole row into an existing wall batch. Chain fronts, kebab stands and landmark sites keep their frontage.

Run `tools/verify.sh --only=streetrows` to check the survey and the triangles in the owning sector's wall mesh. With a baked city present, the
check compares those triangles against the saved sectors too.
