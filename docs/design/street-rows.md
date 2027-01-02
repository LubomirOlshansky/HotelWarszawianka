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
- `units` run left to right. Each has `k` (shop, door, gate, window, garage or poster_case), `at` (its middle in metres from `a`), and `w` (width, 0.9 m or more).
  Between units is wall. At least 0.15 m between two units and 0.25 m to either end. A shop has a `trade` from shopfronts.json; it may have
  `sill` (a window's, metres over the pavement; else the kit's usual one), `name`, `band: [paint, WORD]`, `blade` (a hanging sign), `glazed`, `arch`, `paint`, `dark`, `closed`, `number`.
- `signs` entries look like `{"over": [from, to], "text": "PIEKARNIA", "style": "red letters, lit"}`. The span identifies a bay. Each shop has one board inside its own piers, with at least 0.5 m between boards on the fitted wall. Adjacent boards use different paints. The lettering must reach a 4.5:1 luminance contrast against the board. The kit picks a lighter or darker ink when the specified pair falls short.
- Lettering uses plain Polish trades or kind jokes, with at most 12 letters and no names from the brand denylist. Shops without a surveyed label take a short name from the trade catalogue.
- Trade emblems sit inside the sash, behind the plane of all boards on the row. This clears the lettering from either driving direction. Surveyed awnings stay within the signed bays and fit beneath the boards with clearance over the pavement.
- Shops display goods from their trade against coloured, lit interiors. Three shop treatments rotate through the bays. Flat windows alternate pale curtains or blinds with plants, and lit posters or lamps. The kit dresses `dark` glazing too.
- In each paint field, blend 65% of the wall above and 35% of `base`, then cap the result below the upper wall's luminance. The plinth also stays at or below the ground-floor paint. Tenement and MDM rows get beds of stone (`courses`) unless the data says otherwise.
- A commercial wall may have at most 4 m of blank masonry between details, including at each end. Use a plausible window, gate, poster case or downpipe where the survey allows one. Mark inferred details `"sure": "low"` on the unit.
- `sure`: high (seen in a photo), medium (part seen), low (only the map's points and the kind of house).

`tools/check_street_rows.py` checks the files without the game.

The drawn wall supplies the first-floor datum and the plane. The lowest first-floor line on the span caps the row.
A row needs the same facing, a line within 1.6 m, and at least 90% overlap.
Unit widths, centres and authored spans scale to the fit. Board spacing is measured after fitting. Each unit takes its own pavement height.
Rows with passage openings require 2.65 m above the pavement. Display-only rows can fit into 2.50 m beneath the first floor.
The sector containing the survey midpoint puts the whole row into the existing wall batch and material. The row has a citywide allowance of
25% more triangles, with all dressing built once. MapBuilder defers the painted floor's entrance props until the row resolves, then removes
whole awnings, door hoods and steps whose footprints cross its span. The same span clears the old ground-storey relief belt, including the
fallback above a reserved sign. A partly covered ordinary shop leaves plain painted wall outside the row. An opening clear at both piers
keeps its dressing even if the row occupies the blade's place. Chain fronts, kebab stands and landmark sites keep their frontage.

Run `tools/verify.sh --only=streetrows` to check survey gaps, board spacing and contrast, window treatments, and the triangles in the owning
sector's wall mesh. The Godot check also fits every row in memory and samples both sectors of a real crossing. With a baked city present,
the gate uses `--prebuilt --all` to compare triangles and venue transforms against every affected saved sector. Release sectors store the fitted
venue transforms. The audit keeps row counts and placement statuses during the check.
