# Review of the two modelling lanes, and what changes (2026-11-28)

F, 28 Nov: "analyse how to make the models look good without overloading the budget; the main
thing is that they are recognisable: windows, fronts, balconies, colours. Then review our
modelling with Gemini and ChatGPT, criticise it, do a code review, land the fixes". Reviewed: the
22 whole-building pull requests of 27-28 Nov (Gemini lane: Kino Muranów v2, Generation Park X/Z,
the Praga pair, Polskie Radio, Dom Poselski, the embassy rows, Prymasowski, Jabłonowskich,
Politechnika, Biskupów Krakowskich; Codex lane: Unique, Teatr Powszechny, Mostowskich, Sąd
Okręgowy, the Rondo Daszyńskiego offices, Hotel Saski), their code in `game/scripts/landmarks/`,
the mesh check's numbers and facade sheets rendered for this review.

## What is good (keep)

- **Massing and roofs are right.** Both lanes build from the 3D Tiles top view: courtyards, roof
  breaks, dormers and wings sit where they are. From the helicopter the buildings read.
- **The gates work.** Every site passed `check_mesh_quality` (no z-fighting, no floating parts),
  `check_sites` and its budget; every site builds in 0.15 to 0.3 s. No draw call was added: one
  mesh a site in the shared building material.
- **Kit parts only.** No new private window or balcony helper got past `check_facade_kit`.

## What is wrong (the look)

1. **Windows are flat dark stamps.** `kit_window`'s pane is a dark slab 5 cm proud of the wall,
   and half the windows are bare `kit_panes` quads. With the trim in a colour within a few
   percent of the wall (Hotel Saski: wall and trim both pale grey; Mostowskich: cream on cream)
   the sill and head disappear and what is left is a grid of dark rectangles. The sash cross
   exists in the kit and is used in 19 places out of about 320 window calls.
2. **Triangles go where nobody looks.** Mostowskich 6,782, Jabłonowskich 7,185, Gmach Chemii
   7,210, Generation Park 9,409, Kino Muranów 10,724: at or over the L3 budget meant for hero
   landmarks, and the fronts still read generic. A `kit_window FRAMED` is five boxes, 50
   triangles, 40 of them backs and sides of 6 cm boxes. The same read costs 12 as flat layers.
3. **Even grids instead of the real rhythm.** 136 `roundi(width / step)` or `_spread` bay
   counts against a handful of measured ones. The specs say "13 bays" but not which are paired,
   wider or blind; every floor then gets the same window.
4. **Colours are calmed until they merge.** Wall, trim and plinth are often three neighbours of
   one beige. The building's accent (a brick base, coloured loggia panels, dark frames) is what
   a passer-by remembers and is the first thing lost. 1,300 private hex colours in the area
   files against 350 palette uses: the palette is not the problem, the missing contrast is.
5. **Night is noise.** Every pane lights by its own chance, so a block of flats twinkles like
   an office. Flats light up by flat.
6. **The look was judged on the wrong picture.** The turntable shows the whole model 250 px
   wide: right for massing, blind to windows. Nobody looked at a front at the driving camera's
   zoom before the pull request, so 1 to 5 were never seen.

## What is wrong (the code)

1. **18 copies of two helpers.** `_xx_front_edge(a, b, out)` 13 times and `_xx_ccw(ring)` 5
   times, identical bodies, one set per building (Gemini's habit, then Codex copied it).
   Fixed: `kit_front_out` and `kit_ccw` in the kit; `check_facade_kit` now fails on a new copy
   and lists the 18 (they go when each building is next touched).
2. **Frames derived by guessing at vertices** (`_bk_frame`: "the vertex with the largest x is
   the corner", fallback constants `14.85`, `15.25` when the guess finds nothing). It works on
   today's outline and silently builds a wrong palace if the map's outline is re-baked. Rule
   from now: a site that reads its frame from an outline `push_error`s and returns when a
   measured value is missing; no silent fallback numbers.
3. **`kit_panes` goes through `_wall`** (the coplanar cut and the wall grid) for every pane.
   Harmless at today's sizes; the lean parts draw plain quads.
4. **Budgets set to the result.** `check_mesh_quality` BUDGET rows were written after the
   build, at the measured count plus a margin ("5000" for a 4,930 site). The budget is a spec
   value by level (L2 3,000, L3 8,000): a site over its level is a decision in the spec, with
   the reason, not a number raised until the check passes.
5. **Comments describe the building, not the decision.** Twenty-line doc comments restate the
   spec in prose; what the next reader needs (why this face is first, what was measured where)
   is rare. Keep one `##` line per function and the spec link.

## What changes

| Change | Where |
| --- | --- |
| Lean kit parts: `kit_casement(s)`, `kit_rhythm`, `kit_flat`, `kit_shade`, `kit_balcony_run`, `kit_loggia` | `game/scripts/facade_kit.gd`, `docs/design/facade-kit.md` section 3 |
| The recipe: what the eye reads, in order, with its cost; the budget by face; towers | `docs/design/facade-kit.md` section 9 |
| The facade sheet, `tools/closeups.sh KEY`: four sides at the driving zoom, day and night; five questions against Street View | section 9, the `model-from-photos` skill |
| The spec carries each street front's bay rhythm as a list, and three colours | the skill, section 2 |
| `kit_front_out`, `kit_ccw`; the check fails on a private copy | `tools/check_facade_kit.py` |

**Not done, on purpose.** No shader change (the building shader stands at its Adreno limit). No
facade texture atlas: it needs a phone performance check first and a second material path; the
flat layers get most of its look for free. No cut reveals: 8 more triangles a window for a line
the painted lip already draws. Buildings that exist are not rebuilt by this change; the lanes
refit windows building by building, each with its facade sheet.

## Numbers

| | Box parts (before) | Lean parts |
| --- | --- | --- |
| A framed window with glazing bars | 54 triangles | 12 |
| A 2.4 m balcony with a railing | about 110 | 20 |
| A loggia | not in the kit | 10 |
| A five-storey, eight-bay front fully dressed | about 2,400 | about 600 |
| Draw calls, materials, shader | unchanged | unchanged |
