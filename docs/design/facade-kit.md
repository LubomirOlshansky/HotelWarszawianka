# The facade kit and the palette

Item 4 of `docs/design/building-pipeline-review.md` (2026-11-13). Every landmark used to invent
its own windows, ledges, balconies and colours: 21 private window helpers, 1,852 different hex
colours. This is the shared set. A landmark is written in kit parts and palette names; what the
kit has no part for is built from the core as before, and becomes a kit part when a second
landmark needs it.

- Code: `game/scripts/facade_kit.gd`. `landmarks.gd` extends it, so a site calls everything here
  without a prefix. The split of `landmarks.gd` by site (item 5) moves sites, not the kit.
- No shader change: the kit is geometry in the materials that exist (`M_STONE`, `M_GLASS`,
  `M_PANE`, `M_LAMP`). The building shader stays at its Adreno budget.
- Proof tools: `game/tools/site_dump.gd` and `tools/site_parity.py` (below).

## 1. Layers of `facade_kit.gd`

| Layer | What | Names |
| --- | --- | --- |
| Core | material codes, one triangle / quad / wall / prism into the city surface, roof grid and picking grid | `M_*`, `S_*`, `_tri`, `_quad`, `_wall`, `_prism`, `_cap`, `_frustum`, `_pyramid` |
| Local frame | a front's own axes: u along the wall, v out of it, y up (absolute) | `_o`, `_a`, `_b`, `_w`, `_rect`, `_lbox`, `_column`, `_gable`, `_hip`, `_disc`, `_arch_panel` |
| Parts | whole facade elements with fixed proportions | `kit_*` |
| Palette | named colours | `PAL_*` |

## 2. Rules for a site

1. Set the frame once per front with `kit_front(from, to)`: u runs from `from` to `to`, v points
   out to the left of that direction (walk along the front with the street on your left). It
   returns the front's width. `kit_face(v)` says where the wall's surface is in v (0 by default);
   every part stands on that face.
   Walking a mapped outline whose winding is unknown: `kit_front_out(a, b, out)` starts the
   front along the edge with v pointing the way `out` does, and `kit_ccw(ring)` gives a ring
   wound the way `_prism`, `_cap` and the ring parts expect (no private `_xx_front_edge` or
   `_xx_ccw` copies: the check counts them).
2. Heights are absolute, as in `_lbox` and `_prism`: pass `g + 5.3`, not `5.3`.
3. Proportions belong to the kit. A part takes where it is, how big it is and its colours; sill
   depth, reveal, rail height and the night-light rule are not arguments. A front that needs
   another proportion needs a new style in the kit (one PR, with a look), not a private helper.
4. Colours come from the palette. A colour of the building's own (a brand red, a measured
   plaster from a photo) is a named constant of that site with a comment saying where it was
   measured; `lightened()` / `darkened()` of a palette colour are fine.
5. Parts first, walls after: a part stands a few centimetres proud of the face, so nothing
   z-fights; the kit's own parts never overlap each other in one plane.
6. No new `_xx_window`, `_xx_panes`, `_xx_balcony`, `_xx_ledge`, `_xx_cornice`, `_xx_pediment`,
   `_xx_column`, `_xx_pilaster` function in `landmarks.gd`: `tools/check_facade_kit.py` (verify
   step `facadekit`) counts them and fails when the count grows. The ones that exist are listed in
   its allowlist with what keeps each from the kit; the list only shrinks.

## 3. Parts

u, v in metres in the current frame; `f` is the face (`kit_face`). "Trim" is the pale stone or
plaster of sills, heads and frames; "glass" the pane. Triangles are per part, for the budget in
the spec.

### Walls and their horizontals

| Part | What it builds | Triangles |
| --- | --- | --- |
| `kit_wall(u0, u1, y0, y1, col, thickness := 0.4)` | the wall slab of a front, with its front on the face. Use zero thickness where adjacent geometry supplies the sides and top | 10, or 2 at zero thickness |
| `kit_wall_profile(u0, u1, low, high, col)` | a wall face with a raked top or bottom, with absolute heights at the two ends in each Vector2 | 1 to 2 |
| `kit_bands(u0, u1, y0, y1, step, col, flat := false)` | rustication at each `step` between y0 and y1. The flat joint suits a deep plinth | 10 each, 2 flat |
| `kit_faceted_ashlar(u0, u1, y0, y1, cell, stone)` | diamond-cut ashlar in two shaded facets per square, 2.5 cm above the wall and behind window layers (Moliera) | 2 per square |
| `kit_ledge(u0, u1, y, h, col, proud := 0.08, flash := none)` | a string course or sill band: a box `proud` out of the face, h tall, its foot at y; `flash` lays a dark metal flashing 7 cm thick on its top (renovated plaster cornices) | 10, 20 with `flash` |
| `kit_cornice(u0, u1, y, col, h := 0.5, proud := 1.0)` | the main cornice: a frieze band 0.14 m proud under y, the slab `proud` out and h tall on it, running 0.5 m past each end | 20 |
| `kit_ledge_ring(ring, y, h, col, proud := 0.08)` / `kit_cornice_ring(ring, y, col, h, proud)` | the same round a whole plan ring (free-standing blocks) | by edges |
| `kit_attic(u0, u1, y, col, h := 1.0, kind := Attic.BALUSTRADE)` | what stands on the cornice: `WALL` a plain parapet with a coping; `BALUSTRADE` plinth, shaded baluster field, rail, a pier every 3 m or so | 30 + 10 a pier |
| `kit_parapet_ring(ring, y, h, w, stone, coping)` | parapet on a simple roof outline with a mitred inner face and coping. Inset irregular outlines first to clear narrow steps | 6 an edge |
| `kit_roof_parapet(rect, base_y, deck_y, top_y, stone, coping, thickness := 0.55)` or `kit_roof_parapet_ring(outer, inner, base_y, deck_y, top_y, stone, coping, matched := false)` | upstand with a shaded inner face and a horizontal coping above the caller's recessed deck. The coping is clipped to the inner ring, or stripped between matching corners when `matched` is set | 6 per edge for rectangles, by triangulation for shaped roofs |
| `kit_shaded_parapet_ring(ring, y, height, width, stone)` | solid upstand following an irregular flat roof, with an inset inside face in shade and a pale coping | about 6 per edge |

### Verticals

| Part | What it builds | Triangles |
| --- | --- | --- |
| `kit_pilaster(u, y0, y1, col, w := 0.6, proud := 0.12)` | a flat pilaster on the face: shaft, a base and a capital block each a little wider and prouder | 30 |
| `kit_column(u, v, y0, y1, col, r := 0.4, order := Order.TUSCAN, capital := none)` | a free column: `TUSCAN` square plinth, 8-sided shaft, square capital (`_column`); `CORINTHIAN` 6-sided shaft with a flared capital; `DORIC` no base, a round 16-sided shaft tapering to 0.82 r in alternating light and shade faces (eight flutes), a flared 8-sided echinus, a square abacus 1.3 diameters wide (Targowa 74, 2026-12-19). `FLUTED_CORINTHIAN` has a plinth, twelve shaded flutes and a pleated bell under a square abacus (Senatorska 34). `ARCADE` uses a tapered six-sided round shaft. `BELL_CORINTHIAN` alternates shade on its tapered facets, with a bell capital that can take a contrasting colour and two extra facets on each ring (Teatr Wielki). `ROUND` is an eight-sided shaft without a base or capital | 34 to 60 (`DORIC` 58), 118 for `FLUTED_CORINTHIAN`, `ARCADE` 12, `BELL_CORINTHIAN` 20 or 28 |
| `kit_colonnade(u0, u1, n, v, y0, y1, col, r, order)` | n columns evenly from u0 to u1; returns their u | n columns |
| `kit_order(u0, u1, n, y0, y1, col, r := 0.32, proud := 0.18, free := false)` | a giant order across a front: n flat pilasters 2 r wide, or with `free` round Corinthian columns, evenly from u0 to u1 under one stone band 0.35 m high (Nowy Świat, 2026-12-27) | n pilasters or columns, +10 |
| `kit_pier_slots(axes, y0, y1, width, depth, stone, capped := true)` | square gallery piers standing in front of a backing wall, with room for recessed glass between them, under a roof or lintel | 6 per pier, +2 with a cap |

### Openings

| Part | What it builds | Triangles |
| --- | --- | --- |
| `kit_window(u, y, h, style, trim, glass := PAL_GLASS_DARK, hw := 0.7, sash := none)` | one window, sill at y, pane h tall and 2·hw wide. Styles below. The pane is `M_PANE`: lit whole, by chance, at night. An opaque `sash` adds the sash cross on the pane: a mullion 7 cm wide and a transom two thirds up, 6 cm out of the face (the castle's square front, 2026-11-26) | 10 to 60, +4 with a sash |
| `kit_round_window(at, along, out, y0, spring, hw, trim, glass := PAL_GLASS_DARK, band := 0.22, mode := -1.0, segments := 4)` | a round-headed window on any wall by plan point and directions, not a front's frame: a surround `band` m wider from 0.2 m under the sill, the glass to the spring and round the half disc, lit by chance unless `mode` names a glass (St Anne's, 2026-11-26; Hala Mirowska, 2026-12-24) | 4 + 2 per arch segment |
| `kit_fanlight(u, spring, radius, trim, frame, glass)` | Semicircular attic window with a stepped stone reveal, radial bars, a lower concentric arc and a projecting sill (Pałac Staszica). | 84 |
| `kit_oculus(u, y, r, trim, proud := 0.06, glass := PAL_GLASS_DARK)` | a small round window in a rim 0.10 m wider, twelve sides, dark at night (the pediments of Nowy Świat, 2026-12-27) | 24 |
| `kit_window_grid(u0, u1, bays, sills, h, style, trim, glass, hw, skip := [])` | a window in every bay (bay centres evenly between u0 and u1) on every sill height in `sills`; `h` a float or one per sill; `skip` holds `Vector2i(bay, floor)` to leave out. Returns the bay centres | bays × floors windows |
| `kit_panes(cols, rows, w, h, glass, proud := 0.05, lights := true)` | flat panes with no surround, one quad each (`cols` u centres, `rows` sill heights). Set `lights` false for glazing that stays dark at night | 2 each |
| `kit_split_panes(u0, u1, y0, y1, v, count, glass, gap, mode)` | one opening filled with `count` equal panes, `gap` apart, so the dark frame behind shows between them (Warszawa Śródmieście's iron bays) | 2 a pane |
| `kit_pavilion_pane(u0, u1, y0, y1, v, colour, mode)` | one pane that shows a single sample of the pavilion glass, with no mullion drawn across it (the stair towers of Domy Towarowe Centrum) | 2 |
| `kit_paired_panes(cols, rows, w, h, glass)` | two bare panes in each courtyard bay, with the same night rank for both leaves and grouping by `kit_flat` | 4 per bay and row |
| `kit_raked_pane(a, b, c, d, y0, y1, out, col)` | one leaning panel (`a`, `b` at the foot, `c`, `d` at the top) with the facade UVs, so raked pavilion glass and chamfered glass corners light up at night | 2 |
| `kit_shop_bay(u, y0, y1, hw, trim, glass)` | a ground-floor opening: dark glass from y0 to y1 and a lintel band over it | 20 |
| `kit_recessed_opening(span, sill, head, stone, frame, details)` | a 0.30 m reveal with a closed back, joinery and a sill or tread. Shop glass uses pavilion light. Details add a door handle, hood, transom or window bars. Returns the clear head beneath the joinery. | 18–30 before bars or hood |
| `kit_shop_awning(u, y, hw, cloth)` | the sloping blind from `kit_shopfront`, also available for standalone recessed or lit panes | 2 |
| `kit_shop_pane(u, y0, y1, hw, joinery, glass, room := none, transom := false)` | one shop window or glass door: flat joinery and one pane, dark inside at night; an opaque `room` glows behind it from dusk to dawn (a bar's amber, a club's violet). An optional transom sits across the upper third. | 4, +2 room, +2 transom |
| `kit_blind_lunette(u, spring, half_width, trim, stone)` | an opaque half-round stone panel in a pale arch with a raised keystone, above separate rectangular shop joinery | 24 |
| `kit_door(u, y, h, hw, trim, leaf, arched := false)` | a door leaf in a surround, a round head when `arched` | 20 to 30 |
| `kit_open_portal(u, y, spring, top, half_open, half_wall, depth, wall, trim := transparent, iron_fan := false)` | Two piers, two six-segment spandrels and an open barrel soffit. Opaque trim adds the archivolt, jambs and imposts. The iron fan fills just the curved head. Supply pier collision at the site. | 58, +36 with trim, +22 with fan |

Window styles (`Win`):

| Style | Surround | From |
| --- | --- | --- |
| `PLAIN` | none: the pane alone, 5 cm proud | |
| `SILL` | a sill | |
| `SILL_HEAD` | a sill and a flat head | Szpitalna 5, Kamienica Wedla |
| `FRAMED` | sill, head and two jambs | Kamienica pod Gigantami |
| `HOODED` | sill, and a deeper, wider head on the frame | pod Gigantami, first floor |
| `PEDIMENT` | sill, head and a small stepped pediment over it | Szpitalna 5, first floor |
| `ARCHED` | sill, head, and a stepped round head of glass and trim over the pane | Wedel, top storey |

Fixed proportions (all from the face f; hw the pane's half width; v ranges are out of the face):
pane box from f − 0.01 to f + 0.05. Sill: half width hw + 0.28, v from f − 0.09 to f + 0.21,
from y − 0.20 to y − 0.06. Head: half width hw + 0.20, v from f − 0.05 to f + 0.18, from
y + h + 0.05 to y + h + 0.22. Jambs: 0.10 square at hw + 0.08, centred on f + 0.02. Hood: half
width hw + 0.28, 0.18 half deep, to y + h + 0.30. Pediment: two more blocks on the head, half
widths hw + 0.12 and hw − 0.23, 0.12 and 0.16 tall. Arched: a pane hw·0.67 half wide and 0.30
tall on the pane, a trim block hw·0.86 half wide from y + h + 0.24 to y + h + 0.50. The code
(`kit_window`) is the reference; the boxes are drawn pane, jambs, sill, head, extras.

### Lean parts: the dressed window, the balcony run, the loggia (2026-11-28)

The box parts above spend 10 triangles a box, most of them on backs and sides nobody sees, and
the pane itself is a dark slab standing on the wall: from the driving camera a row of them reads
as flat dark stamps (the review of 2026-11-28, `docs/design/modelling-review-2026-11-28.md`).
The lean parts draw what the eye uses to read a window, as flat quads 2.5 cm apart, never through
`_wall` (no coplanar cut, no wall-grid cost at build time). **New buildings use these for every
ordinary window**; the box styles stay for the few windows that carry real stone (a pediment, a
hood, an arched head).

| Part | What it builds | Triangles |
| --- | --- | --- |
| `kit_casement(u, y, h, hw, frame, glass, bars := Bars.CROSS, sill := true, trim := none, lights := true)` | one dressed window, sill at y, glass h tall and 2·hw wide: a frame 7 cm round the glass in `frame` (white PVC, dark aluminium, brown wood: the building's own), a shaded lip under the head and down the left jamb (it reads as the reveal), the pane (`M_PANE`, with `lights = false` for permanently dark panes), glazing `bars`, a pale sill line, a flat surround band 0.16 m wide in `trim` when opaque | 6 bare, +2 sill, +2 surround, +2 to +6 bars (a `CROSS` window with its sill: 12; `kit_window FRAMED` with a sash: 54) |
| `kit_hooded_pane(u, y, h, hw, frame, glass, hood := none, mullion := false)` | a framed pane with an optional flat stone hood and its shade, with a central bar when requested | 4, +4 hood, +2 mullion |
| `kit_home_window(u, y, h, hw, sashes, frame, glass, rank := -1, light := HomeLight.AUTO, sill := false, seed := -1)` | a lived-in home's window: casements side by side of the relative widths in `sashes` (`[1, 2, 1, 2]`), each its own pane on one night rank, so the room comes on whole. The shader's `lived_in_room` draws the room across them: the lamp's pool, a bright ceiling, furniture on the sill, and nothing, side curtains, drawn curtains, a half-lowered blind, a TV or rarely a cool lamp, by hash or pinned with `light`. Cloth shows pale by day. Pass the same `rank` and `seed` for the windows of one flat (F, 2026-12-22: homes, not an office) | 4 + 2 a sash, +2 sill |
| `kit_proud_window(u, y, h, hw, sashes, frame, glass, trim, proud := 0.09, hood := 0.0, rank := -1)` | a `kit_home_window` in a surround of blocks `proud` out of the wall, with a cornice block `hood` deep when over 0: for street fronts seen from along the street, where a flat frame vanishes (Mokotowska, 2026-12-23) | 34 + 2 a sash, +8 with a hood |
| `kit_proud_block(u0, u1, proud, y0, y1, col, lid := 0)` | a block standing out of the face: front, both cheeks, and its top (`lid` 1) or underside (`lid` -1) | 6, 8 with a lid |
| `kit_reel_site(key)`, `kit_reel_tag(face, storey, flat)` | the light table for a filmed building. A builder opens with `kit_reel_site("KEY")`, closes with `kit_reel_site("")` and tags each group of panes. A reel sets `FacadeKit.reel_sites["KEY"] = []` before the city builds (runtime build, not `--prebuilt`): the site's windows, shop glass and letters are then built dark and every pane is listed in that array (kind, face, floor, flat, leaf, look, centre, right, up, out, w, h in world space, on the glass, so frames stay clear; a round letter is one row with `ring`, its stroke). In the game the table is empty and nothing changes. Guard: `check_night_kit.gd` | 0 |
| `kit_casements(cols, rows, h, hw, frame, glass, bars, sill, trim, skip := [])` | a `kit_casement` at every u in `cols` on every sill height in `rows`; `skip` holds `Vector2i(col, row)` | cols × rows windows |
| `kit_rhythm(u0, u1, widths)` | bay centres from a rhythm of relative widths (`[2, 1, 1, 2]`: the wide bays twice the narrow); a negative width is a blind gap (a stairwell, a pier) that takes room and gives no centre. The real front's grouping instead of an even grid | 0 |
| `kit_flat(width, warm_only := false)` | says how wide one flat is on the current front: the windows of one flat on one floor share their night light (on or off together, one room colour). 0, the default after `kit_front`, lights each window by itself. `warm_only` keeps the shared pale amber tone for a residential front | 0 |
| `kit_night(profile, top := 0.0)` | says how the panes placed until the next profile or site light up by the hour (night build plan B1): `flats_warm` (default: homes, random), `panel_estate` (homes; the top two floors go to bed later; `top` = the front's top over the ground), `office_rows` (work: whole floors share a rank, runs of three bays break out, one low floor of cleaners), `hotel_grid` (homes, an even spread, pale warm only), `public_dark` (work: only the ground floor), `retail_podium` (work: the two lowest floors, all evening), `glass_lantern` (lit all night), `palace_warm` (a floodlit museum or palace front: nearly every window lit, one warm pale tone), `industrial` (work: a few low windows), `office_panes` (work: independent panes), `flats_rooms` (homes: independent warm room glass), `office_late` (work: dark after hours but for a few runs of two or three windows scattered over the floors, Targowa 74). Work panes follow the office hours and empty at the weekend; homes follow the flats' hours. The spec's "Profile:" line names it | 0 |
| `kit_use(use)` | assigns flat, office, hotel, retail, lobby or service use to a group of physical fronts. The use persists across `kit_front` calls. Hotel rooms use room ranks and keep more windows lit late. Service faces emit opaque panels. Resolve each part of a mixed site separately. | 0 |
| `skin_use(skin, use)` | selects the existing skin and its occupancy schedule. Day glass and material are unchanged. | 0 |
| `kit_flood(preset := FLOOD_CREAM)` | washes the current site's stone and monument walls with floodlight at night, brightest low with the cornice caught (night build plan B2): `FLOOD_SOFT` (subdued wash), `FLOOD_RED` (nightclub stone), `FLOOD_CREAM` (Krakowskie's palaces), `FLOOD_WARM` (amber), `FLOOD_COOL` (LED white). Panes, skins and ordinary houses' walls don't take it | 0 |
| `kit_edge_line(a, b, colour, w := 0.25)` | an LED line on the current front from a to b (each `Vector2(u, y)`), proud of the panes; glows its colour at night (`M_LAMP`) | 2 tris |
| `kit_panel_screen_ring(centre, radius, y0, y1, sides, exterior, interior, post, rim)` | Solid circular screen with two faces, alternating panel shades, a 0.25 m post at each seam, and half-metre-wide top and foot rings. | 22 a facet |
| `kit_crown_band(y0, y1, colour, u0 := 0, u1 := -1, lamp := false)` | a lit band across the current front (lit glass, on all night; `lamp`: an LED band in its colour) | 2 tris |
| `kit_lobby(u0, u1, h, colour, closes := false)` | tall lit glass at the foot of the current front. A closing lobby is lit at dusk and in the evening, and dark by the dead-of-night phase | 2 tris |
| `kit_aviation(points, size := 0.5, colour := transparent)` | Steady lamps at world points. The default is aviation red. An opaque colour sets both the lamp and its halo in the existing city batch. | 10 per lamp |
| `kit_shade(u0, u1, y, h, wall, proud := 0.03)` | A band of shade with its top at y, as cast by a cornice, slab or overhang. Open picket runs use a shallower band set 5.5 cm proud so it clears the panel joints. | 2 |
| `kit_balcony_run(u0, u1, y, kind, rail, slab, depth := 1.2, wall := none)` | A balcony from u0 to u1 with a slab at y, an optional shade strip, and a 1.05 m rail with returns. `Rail.GLASS` has pale panels, `Rail.SOLID` has a top coping, `Rail.SCREEN` is a dark veil, and `Rail.PICKET` has open metal uprights at roughly 22 cm centres. | 20, plus up to 6 and 2 per picket for `Rail.PICKET` |
| `kit_shop_band(u0, u1, y0, y1, step, glass)` | a shop floor's glazing: a pane in every bay of about `step` m (lit by chance at night), 0.5 m of wall between panes as piers, a shade line under the lintel | 2 a bay + 2 |
| `kit_pier_windows(width, rows, h, glass, wide, narrow)` | tall windows between stone piers across a whole front: at each row a pane `h` tall, in the turn wide, narrow, narrow with 0.6 m piers (a stone-clad office whose windows run two floors high) | 2 a pane |
| `kit_loggia(u, y, h, hw, kind, rail, wall, glass, recess_shade := 0.42)` | a shaded opening with a glazed door lit by chance and a 1 m parapet across the front. Set `recess_shade` to deepen the shadow behind the parapet | 10 |
| `kit_deep_loggia(u0, u1, y0, y1, front, back, recess, frame, glass, pane)` | a real hole: the cheeks, back wall and a glazed door-window of a recess whose opening, floor and ceiling the caller draws; only where the dark gaps are the building's look from above (Karowa 18a) | 10 |
| `kit_framed_loggia(u, y, h, hw, lining, frame, rail, glass, panes := 2, kind := Rail.GLASS, lights := true)` | a warm-lined recessed loggia with a shaded top soffit, full-height glazing in `frame` divided into `panes` leaves (lit by flat after `kit_flat`), and a flush 1.02 m balustrade with its top rail (19. Dzielnica, 2026-12-20) | 12 + 2 a mullion |
| `kit_lattice_loggia(u, y, h, hw, reveal, frame, rail, glass, panes := 2, cheek := 0.3, soffit := 0.28, lights := true, depth := 0.0)` | a deep loggia in a stone lattice, one bay or a merged wide bay: `reveal` stone cheeks at both sides and a deep soffit band across the top (the `soffit` share of h, a shade darker), floor-to-ceiling glazing in pale `frame`s split into `panes` leaves (lit by flat after `kit_flat`), and a clear glass balustrade the full width (`rail`, pale) with a thin aluminium top rail. Use it where the photos show a light, warm, deep opening with a see-through balustrade, not a dark window in a niche (`kit_framed_loggia`); stagger merged wide bays floor to floor on `kit_rhythm` modules (Kolejowa 43, 2026-12-20). With positive depth, leave an opening in the wall for the kit’s recessed lining, jambs, floor and soffit | 12 + 2 a mullion, +8 with depth |
| `kit_fin_curtain(width, run, y0, y1, floors, pitch, glass, sky, granite, fascia, finned := true, corners := Vector2.ZERO)` | Office glazing in runs of up to three bays, staggered granite wedges every other floor, dark slab edges and soffits. Cumulative `run` holds the cadence around a curved plan. `corners` gives the slab mitres in u. | 4–5 a fin, 2 a glass run, 2–4 a floor edge |
| `kit_curtain_grid(u0, u1, cuts, bays, glass, frame, lit_cells, lit_mode, mullion := 0.084, transom := 0.11, all_lit := false, closed_mode := M_PAVILION + 0.96875, pane_gap := 0.025)` | Full-height curtain panes separated by mullions and transoms of the specified widths. The absolute Y cuts set the transom heights. Use `closed_mode` for cells outside the lit selection. Set `pane_gap` to control the separation from the frame | 2 for the backing, 2 per pane |
| `kit_grid_skin(u0, u1, y0, y1, bays, rows, crown, glass, top)` | Office tower skin with a measured bay count, regular rows and one taller top row. Set `crown` to zero for regular rows to the top. The existing silver grid and office glazing schedule run in the shared building material | 2 plus 2 for a taller top row |
| `kit_panel_loggias(width, base, floors, storey, bays, wall, rail, glass, side_windows)` | a panel slab front with 0.95 m recesses, full-height plaster piers and cheeks, solid coloured parapets, and panes lit by flat. `side_windows` adds an adjacent pane on alternating stacks | 4 + 6 per stack + 4 per floor band + 4 per cell (6 with a side window) |
| `kit_panel_loggia_stack(u0, u1, y0, floors, storey, depth, wall, frame, rail)` | one measured loggia column in a mixed window rhythm, with continuous cheeks, intermediate decks, solid coloured parapets and panes lit by flat | 8 + 10 per storey |

Glazing bars (`Bars`): `NONE`; `MULLION` (two leaves); `CROSS` (a mullion and a transom two
thirds up: the pre-war and post-war casement); `TEE` (a transom with a mullion under it); `THIRDS`
(three leaves: post-war blocks, offices); `QUARTERS` (four leaves: the wide Moliera sashes);
`GRID` (3 by 2 small panes: old tenements, factories);
`DIAMOND` (diagonal leaded lozenge lattice: neo-Renaissance and leaded arched windows).

Layers of `kit_casement`, out of the face f, 2.5 cm apart (the mesh check calls anything within
2 cm z-fighting): surround f + 0.03, frame f + 0.055, shade f + 0.08, pane f + 0.105 (short of the
head by the lip, 0.14 m or 12 % of h, and of the left jamb by 0.07), bars f + 0.13, sill line
f + 0.155. The lip stands in for a cut reveal: a real 15 cm recess costs
8 more triangles and a hole in the wall and shows as the same dark line at the game's zoom.

### Lean parts II: Warsaw's building types (2026-11-28)

`kit_plain_sides(ring, rows, look, done)` gives every wall of a house that has no front of its own
its ordinary windows, and with `every` a stack of balconies. A yard side without a street photo is
read from the 3D view and still gets its windows: from above, a blank wall reads as a mistake.

`kit_segmental_panel(u, y, spring, hw, rise, surround, infill, mullions)` draws an
unlit shallow-arched masonry opening. Use boards, brick or dark glazing as the infill.
It costs 12 triangles plus two per mullion.

F asked whether the window base should grow (windows, balconies and the rest). These are the
parts the first lean set lacked for the kinds of building Warsaw is made of. Same rules: flat
layers 2.5 cm apart, never through `_wall`, no new material, no draw call.

| call | what | triangles |
| --- | --- | --- |
| `kit_tenement_window(u, y, h, hw, frame, trim, head := Head.HOOD, glass, bars := Bars.TEE, cap)` | the tenement's window: a `kit_casement` in a surround band under a head: `Head.NONE`, `LINTEL` (a block), `HOOD` (a block under a cornice line with its shade), `GABLE` (the same under a triangular pediment), `SEGMENTAL` (the same under a shallow segmental arc, Pałac Kossakowskich's alternating hoods, +3 over HOOD), `ARCH` (a round head of glass in a round surround), `ARCH_HOOD` (a deeply recessed round arch with dark reveal, continuous arched glass, glazing bars into the arch and shadowed sill), `BRACKET_HOOD` (a projecting square hood on a pair of stone brackets, as at Al. Jerozolimskie 28), `METAL_HOOD` (a plain projecting hood under sheet metal in the colour `cap`, Zamek Ujazdowski), `LEAN_BRACKET_HOOD` (18 triangles: slot window and projecting hood with two shallow brackets, for the Academy of Fine Arts studio rows) | 14 to 30, 40 with `BRACKET_HOOD` and `Bars.NONE` (the box `kit_window` HOODED: 54) |
| `kit_french_balcony(u, y, h, hw, frame, rail, glass, trim := none)` | a glazed door from the floor with a flat iron rail across it: two rails, three uprights | 18 (20 with the surround) |
| `kit_french_balcony_glass(u, y, h, hw, frame, rail, glass, guard := PAL_GLASS_PALE, trim := none)` | a contemporary projecting glass-and-steel French balcony: 2-leaf casement in a reveal, 0.34 m steel shoe bar, pale glass guard with side glass returns, four brushed-steel horizontal rails and three vertical posts (Nowowiejska 37A Internat, 2026-12-20) | 38 (40 with the surround) |
| `kit_oriel(u, y0, y1, hw, wall, frame, glass, floor := 3.0, depth := 0.9)` | an oriel (wykusz): one box out of the face with a window on its front on every floor | 12 + 8 a floor |
| `kit_bowed_oriel(u, y0, y1, hw, depth, wall, frame, bars, first, last)` | one storey of a bowed oriel (Poznańska). Three casements follow the shallow curve between two stone returns. The first and last storey close the underside and crown. | 28 to 52 a floor, plus 4 per cap |
| `kit_gateway(u, y, h, hw, trim, arched := true)` | a gateway (brama): the dark passage in a surround band, round-headed when `arched` | 4 square, 12 arched |
| `kit_arcade(u0, u1, y0, y1, n, pier, wall, glass, arched := false, lights := true)` | `n` openings with a shaded back, panes, piers and a lintel. `arched` draws curved heads. Set `lights` false to keep the panes dark at night | 4 + 4 an opening (6 arched) |
| `kit_open_arcade(u0, u1, y0, y1, n, depth, pier_w, pier, back, trim := none, rusticated := false, warm_night := true)` | a deep 3D open round-arched arcade: real 3D piers, spandrel fascia, curved arch corners, recessed back wall with dark door niches, optional ashlar rustication and warm night vault glow (`M_PAVILION`) | 14 + 26 an opening |
| `kit_arcade_piers(u0, u1, n, depth, pier_w)` | the front piers of an open arcade as Vector4(u0, u1, v0, v1) footprints (a query, no geometry): the drawing reads it, and a street-level arcade a car can reach makes each one solid with `_collide(_rect(...))` | 0 |
| `kit_lesenes(u0, u1, y0, y1, n, col, w := 0.5)` | `n` flat vertical strips, one at each end: the order of a socialist-realist front, the piers of a 1960s office | 2 each (the box `kit_pilaster`: 10) |
| `kit_fluted_lesenes(cols, y0, y1, w, col, flutes := 3, proud := 0, flute_col := none)` | fluted pilasters at the u of `cols`: a flat strip, a capital band over its top 0.35 m, a shade line down its right edge and `flutes` dark lines (in `flute_col` when given): the giant order of an interwar classical front (Targowa 74, 2026-12-19). `proud` stands it out of the face with a cheek each side. A first layer like `kit_lesenes` | 6 + 2 a flute each (+4 `proud`) |
| `kit_proud_lesenes(cols, y0, y1, w, proud, col)` | piers `w` wide standing `proud` out of the face with a cheek each side, so the window columns between read set back (the upper storeys of an interwar office front) | 6 each |
| `kit_metope_frieze(u0, u1, y, h, step, col, relief)` | a Doric frieze: a band, a shade line along its foot and a square metope (a carved shield or panel) every `step` metres in `relief` (Targowa 74, 2026-12-19) | 4 + 2 a metope |
| `kit_shield_frieze(u0, u1, y, h, at, sw, col, relief, triglyphs := false)` | a Doric frieze of shields: a band, a shade line and at each u of `at` a carved shield `sw` wide (square top, pointed foot) in `relief`; a dark triglyph line between neighbours with `triglyphs` | 4 + 3 a shield (+2 a triglyph) |
| `kit_cartouche(u, y, w, h, col)` | a flat oval shield (the arms on a tympanum) `w` by `h` with a darker rim, on the face | 16 |
| `kit_railing(u0, u1, y0, y1, col, step := 0.25, bar := 0.05, continuous_wire := false)` | Open iron railing with bottom, middle and top rails. A continuous wire keeps the top rail and shares its last post with the next bay on a closed ring. | 6 + 2 a bar, wire 2 + 2 a post |
| `kit_stone_ball(u, v, y, r, col)` | a stone ball on the pavement at a local spot: one six-sided dome with a flat top (the balls along an interwar plinth) | 16 |
| `kit_joints(u0, u1, y0, y1, du, dy, wall)` | the joints of a panel block: a dark line every `du` across and `dy` up | 2 a line |
| `kit_stair_strip(u, y0, y1, hw, frame, glass, floor := 2.8, cool := false)` | a staircase's glazing: a frame strip and a pane a floor, each lit by its own chance. `cool` uses the steady blue-white pavilion tone | 2 + 2 a floor |
| `kit_ribbon(u0, u1, y, h, step, frame, glass)` | a ribbon window: a frame band, a pane a bay with the frame showing between as mullions, a shaded lip | 4 + 2 a bay |
| `kit_ribbon_ring(ring, first, top, pitch, h, glass)` | mitred dark office-glass ribbons on a curved stone wall, 6 cm proud of the backing. The window rhythm continues around the corners | 2 an edge per ribbon |
| `kit_curtain(u0, u1, y0, y1, bay, floor, glass, spandrel, mullion)` | a curtain wall: the spandrel field, a vision pane per bay and floor (lit pane by pane), a mullion line at every bay edge | 2 + 2 a pane + 2 a mullion |
| `kit_hotel_curtain(u0, u1, y0, y1, bays, glass, panel, frame)` | paired vision panes on the PLATER49 skin, with opaque mint piers and broad spandrels. Bay positions use the full front, including where a smaller span is clipped beside a void | 2 + 2 a pier + 4 a floor |
| `kit_slotted_wall(u0, u1, y0, y1, slots, wall, glass, glass_mode := M_GLASS, head_h := 3.0, sill_h := 0.0, depth := 0.45)` | a full-height architectural pier frame with 3D piers standing `depth` proud of recessed full-height glass slots (`slots`: `[s0, s1]` pairs), a top header band `head_h` tall, optional base band and reveal cheeks (Atlas Tower, 2026-12-20) | 12 + 10 a slot |
| `kit_ring_spandrels(arc, centre, y0, y1, bands, band_h, col, proud := 0.45, glass := PAL_GLASS_NAVY, glass_mode := M_SKIN + S_MIRROR / 16)` | `bands` overhanging horizontal ring spandrels along a curved `arc` with shaded soffits, top ledges, closed ends and recessed mirror-glass strips between them (Atlas Tower, 2026-12-20) | 12 + (6·bands + 2·(bands−1)) per arc segment |
| `kit_raked_curtain(foot_a, foot_b, head_a, head_b, cuts, bays, glass, frame, fin := 0, fin_w := 0.09, sky := none)` | a curtain wall that really leans: the foot line and the head line are different plan lines, the transoms are at the absolute heights in `cuts`, `glass` has a colour a row and `fin` stands the mullions out of the glass. An opaque `sky` clouds every pane with that colour, so tall glass mirrors a sky by day; the offices that light up at night match the closed panes by day, and the glass takes no street lamp wash (The Nest, 2026-12-24). It sets its own front | 2 + 2 a pane + 6 a fin |
| `kit_flagstones(u0, u1, y0, y1, tones)` | uneven stone strips with slanted joints and diagonal cuts, 35 mm off the wall, seeded by the current front (Warszawa Gdańska) | 2 per cell including split cells |
| `kit_slab_cladding(u0, u1, y0, y1, course, slab, tones)` | stone slabs of uneven length in courses, each in one of `tones` (the stair core of The Nest) | 2 a slab |
| `kit_check_film(u0, u1, y0, y1, cell, col)` | a coarse check stuck on shop glass, one layer over a pane | 1 a cell |
| `kit_louvre_curtain(u0, u1, cuts, bay, glass, mullion, louvre, accents := [], accent_rate := 0, top_band := true)` | a multi-storey glazed curtain wall with slim vertical mullions, projecting 3D horizontal louvre/catwalk bands at each floor cut, under-band shade lines and optional random coloured vertical glass panels (Dobra 55, 2026-12-20) | 2 a pane + 2 a mullion + 14 a louvre band |
| `kit_standing_seam(u0, u1, y0, y1, col, strip_w := 1.4, vary := 0.10)` | vertical standing-seam sheet cladding in random-width strips with subtle tonal variation and dark vertical seams between them (patinated copper on Dobra 55, 2026-12-20) | 2 + 2 a strip |
| `kit_deep_window(u, y, h, hw, reveal, glass, frame, depth := 0.24, accent := none, lights := true)` | a deep-reveal punched window with 3D framed rim, outer returns, four angled reveal cheeks back to the recessed pane, and optional bright coloured reveal lining (Dobra 55, 2026-12-20) | 26 |
| `kit_double_skin(u0, u1, cuts, bay, glass, spandrel, cage, solid_rows := [], top_band := true)` | a contemporary double-skin steel-exoskeleton curtain wall: pale spandrel backing, vision panes per bay and floor cut (with optional alternating opaque bays on `solid_rows`), projecting 3D horizontal steel deck/fascia bands and slim 3D vertical steel fins at every bay edge (Pracownia Przewrotu Kopernikańskiego, 2026-12-20) | 42 + 10 a bay |
| `kit_solar_rack(u0, u1, v0, v1, y, rows, panel_col, frame_col, height := 2.25, tilt := 0.45)` | a raised open steel roof gantry carrying `rows` parallel tilted photovoltaic (solar) panels sloping down toward +v (Pracownia Przewrotu Kopernikańskiego, 2026-12-20) | 88 + 12 a panel |
| `kit_display_window(u, y0, y1, hw, frame, glass, display, door)` | Tall framed shop pane with a high transom and optional door mullion. Selected lower displays take the shared golden pavilion tone from dusk to dawn. | 6–8 |
| `kit_display_shelves(u, sill, hw, shelf, goods)` | Two shelves with a box on each behind a display window's lower pane. | 8 |
| `kit_shopfront(u, y0, y1, hw, frame, glass, fascia, awning := none, independent := false)` | one shop: frame, window and door leaf (one chance each when independent), a fascia band for the sign, a sloped awning when `awning` is opaque | 8 (10 with the awning) |
| `kit_u_window(u, y0, y1, hw, frame, glass, motif := true)` | a tall dark ground-floor window with two thin upright bars and a transom; with `motif`, a U of two strips joined by a half round (Karowa 18) | 10, 22 with the U |
| `kit_letters(text, u, y, h, colour, mode := M_STONE, heavy := false)` | Centred sign lettering in the shared pixel font. Heavy strokes are 50% wider. The M_LAMP mode glows at night. | 2 per merged pixel rectangle |
| `kit_canopy(u, y, hw, depth, col, wall, thin := false, shade := true)` | An entrance slab and shade. Use `thin` for a 0.10 m metal hood with a shorter shade, and `shade` false for none. | 12 or 14 |
| `kit_pleated_canopy(u0, u1, y, bays, depth, rise, glass, frame)` | repeated saw-tooth folds, each with a long glass slope and a steep metal return above a closed soffit | 10 a fold + 4 ends |
| `kit_balcony_cells(u0, u1, y, n, kind, rail, slab, depth, wall)` | a `kit_balcony_run` split into `n` flats' balconies by partition screens (the panel block's gallery) | 20 + 4 a partition |
| `kit_balcony_flush(u0, u1, y, depth, rail, slab, under)` | one storey of a stack whose outer edge is the front and whose rooms stand `depth` behind it (Młotek's ends): slab edge, floor, underside and a low solid rail for a `kit_trough` | 8 |
| `kit_trough(u0, u1, y, h, col)` | a flower trough along a balcony's rail, 0.2 out from the face | 6 |
| `kit_chimney(u, v, y, h, col, w := 0.9, cap := none)` | a chimney stack on the roof, `v` behind the front's line; an opaque `cap` draws its top 0.35 m in that colour (a brick crown on a rendered stack) | 12 (20 with `cap`) |
| `kit_depot_bays(u0, u1, y0, y1, n, pier, door, dark, attic_top := 0, plaque := none, open_bays := [])` | a row of `n` tall rectangular tram/locomotive depot portals with folding doors, piers, projecting lintel cornice, optional bay-number plaques, recessed panelled attic parapet up to `attic_top`, and warm night interior glow (`M_PAVILION`) on `open_bays` | 14 + 16 a bay (+6 a bay with attic) |
| `kit_shed_lantern(cu, cv, hu, hv, y_base, rise, slope_u, slope_v, glass, metal)` | a lean pitched hipped industrial roof skylight lantern standing flush on a flat or sloped roof in the local frame (`_o, _a, _b`), with dark metal curb, glazed slopes and hips (`M_GLASS_ROOF`), and slim glazing ribs | 22 |

One layer rule to know: every lean part's first layer is 3 cm out of the wall (surrounds,
loggia recesses, shades, shop panes, ribbon and stair frames, lesenes, joints, the curtain
wall's field). Two first layers must not overlap: run `kit_joints` and `kit_lesenes` between
the stacks of loggias and stair strips, not across them, and give a balcony over joints no
`wall` (its shade is a first layer). `check_mesh_quality --site=KEY` says so as z-fights.

In `kit_balcony_run`, `Rail.IRON` adds open pickets (2 triangles each) and a returning
handrail. `Rail.RAKED_WIRE` uses the short pickets with an upper wire and angled supports
(8 triangles per support) for a tall safety screen. The slab and shade use the standard run.

A casement or casement grid can set `lights = false` to use dark night glass with its usual daylight frame and bars. Use this where a quiet building's dedicated stair lights provide the night read.

### Stone and curved rails

`kit_balcony_run` with `Rail.STONE_BALUSTERS` makes an open stone balustrade with a continuous coping, a low rail base and shaped supports on the front and both returns. Budget the supports with `balcony_balusters` in addition to the slab.

`kit_curved_balcony_run` makes a shallow half-elliptic slab and an open iron rail in five facets. Use it for a single shallow curved balcony, such as the upper outside bays on Smolna 32–34.

`kit_terrace_rail` wraps a continuous glass terrace balustrade (`M_GLASS`) under a slim metal cap rail around any plan ring, standing `inset` inboard of the ring edge (4 triangles per edge; The Form's stepped terraces).

### Balconies

`kit_balcony(u, y, hw, kind, rail, slab, depth := 1.0)`: floor level with the sill at y.

| Kind | What |
| --- | --- |
| `IRON` | slab 0.20 thick under y − 0.06; a top rail at y + 0.85..0.92 on the front edge and both sides; a bar every 0.42 m or closer |
| `STONE` | slab 0.28 thick; a solid balustrade 1.0 high, 0.14 thick, on the front and both sides; two brackets under it |
| `PARAPET` | slab; a solid front wall 0.86 high with a coping, no sides (between piers) |
| `ROUND` | a half-ellipse rim 0.28 thick, `depth` out and 2 × `hw` wide, over a dish 72 % its size and 0.46 deep, both with soffits; a solid rail 0.96 high round its curve (Niecała 7's stacks) |

### Entrances and crowns

- `kit_raked_lattice_canopy` frames an open entrance canopy with five steel longitudinals and
  six arched, blue-white luminous ribs. Its outer edge rises by half the projection.
- `kit_scalloped_line` draws a row of shallow neon loops under an eave.
- `kit_terrain_paving` covers a court with thin stone paving, in patches clipped to the local plan and draped over the terrain.
- `kit_paving_spill` follows the terrain with a feathered, night-only pool on paving beneath an entrance.
- `kit_paving_trace` lays night-only projected strokes over terrain with mitred joins between segments.
- `kit_roof_service_well(ring, well, top, depth, membrane, lining)` caps a flat roof in the current plan frame around an open rectangular service well. It adds a lower floor and four lining walls inside the opening.
- `kit_cooling_row(u, v, y, count, spacing, size, metal)` puts square cooling units with dark fan lids on a continuous rooftop service curb in the current plan frame (10 triangles plus 16 per unit).
- `kit_hedge_planter(u, v, y, size, wall, leaves)` makes a low rectangular container with a clipped hedge in the current plan frame (20 triangles).
- `kit_play_deck(at, y)` is a compact playground on a roof deck with an impact mat, steel posts, timber platform and chute.
- `kit_bent_duct` draws a round silver wall duct with a quarter bend from upright to horizontal.

| Part | What it builds | Triangles |
| --- | --- | --- |
| `kit_tensile_bay(a, b, inner_a, inner_b, rows, band, cloth, glazing)` | Two world-space valley cables from outer to inner endpoints, with raised cross-bows, 1.1 m pillows and a scalloped glazed strip. Only the fabric takes the dim navy night wash. Returns the outer bow crest for the soffit. | 6 a row + 4 |
| `kit_stay(a, b, facing, width, metal)` | Two-sided tension ribbon between world points, facing the given direction projected perpendicular to the wire. Excluded from the roof grid. For a solid prop use `_beam` with optional final width `end_w` for taper. | 2, solid prop 8 |
| `kit_bicolour_flag(hoist, fly, height, upper, lower)` | A folded horizontal bicolour from the top of the pole in the plan direction and length of `fly`. | 12 |
| `kit_pediment(u, hw, y, h, col, roof, depth := 0.45, relief := none, frame := 0)` | a triangular gable standing `depth` out of the face over u ± hw, its two roof slopes running back into the wall; a darker relief triangle inside when `relief` is opaque; with `frame` (m) that triangle is the tympanum inside a cornice band of that width along the foot and both rakes | 6 to 7 |
| `kit_portico(u, hw, y0, y1, n, col, roof, depth := 3.0, steps := 3, order := Order.TUSCAN)` | steps, n columns `depth` out, an entablature on them back to the wall, a pediment a quarter of the width tall | about 60 a column + 60 |
| `kit_lantern(u, v, y, h, r, wall, roof, glass := PAL_GLASS_DARK, sides := 8)` | a roof lantern: a `sides`-sided drum with a pane in each face, a ledge, a pointed cap and a finial | about 12 a side |
| `kit_intake(u0, u1, y0, y1, blades, steel)` | Blind grille with horizontal metal blades over a dark backing | 2 + 2 per blade |
| `kit_cafe_awning(u, y, width, cloth)` | Sloping café shade projecting 3 m with a 0.9 m drop and 0.4 m valance | 6 |
| `kit_glass_vault(start, end, y, half_width, rise, ribs, glass, trim, gabled := false)` | Warm glazed barrel on a straight world-plan axis, six facets, closed cheeks and raised transverse strips. The gabled option has two pitches. | 24 + 12 per rib, or 8 + 4 per rib gabled |
| `kit_rooflight(path, y, half_width, rise, rib_pitch, glass, metal)` | a glazed ridge over a straight or bent plan path, with hip ends, mitred bends, and metal ribs on both slopes. The glass takes the dark gallery roof mode | 28 per run + 4 per rib pair + 50 for the two hips |
| `kit_glazed_barrel(plan, spring, rise, glass, frame)` | Shallow six-facet glass conservatory roof, barrel running along u, with glazed gables and a white rib at both ends and every 1.15 m. The existing gallery roof mode sets the daytime glass hue. | 24 + 12 per rib |
| `kit_pergola(plan, y, height, colour, rafters := 0)` | Open rectangular deck or crown frame with four square posts, a continuous header and optional intermediate crossbars. `plan` is local u/v. | 80 + 10 per rafter |
| `kit_round_sconce(u, y, radius, metal, bulb)` | Round wall lamp with dark backing and a steady dusk-to-dawn lamp face 9 cm out of the wall. | 16 |
| `kit_stair_flight(foot, top, y0, y1, width, risers, stone, left, right, parapet_h, parapet_col, base, rails, rail_h, cheek_w, channel, land)` | a straight stone flight in world plan from `foot` to `top`, ground `y0` to landing `y1` in equal risers: one quad per tread and per riser (no boxes to the ground), sides `StairSide` NONE, CLOSED (stone face from `base` to each tread) or PARAPET (a solid wall outside the treads, its top `parapet_h` over the nosing line, level along the landing strip), optional tube rails on posts that stand on the treads (`rails` bits 1 left, 2 right, 4 middle), a pram ramp's channel. Returns its record (treads, nosings, parapet and rail heights, posts, plan) and keeps it in the kit's list of flights (kit_flights) for the checks (check_mesh_quality `_judge_flights`, check_site_ground). Kino Muranów, 2026-12-20; map_builder's OSM flights still use their own (tech-debt) | 4 a riser + 10 a parapet + 2 a closed side a riser + 12 a post |
| `kit_pitch_polygon(points, copper)` | A sloping roof face bounded by explicit eave, ridge and valley points in the local plan, at absolute heights. | vertices minus 2 |
| `kit_corbel_run(cols, y, depth, col)` | Tapering brackets below a projecting cornice or canopy. | 4 a bracket |
| `kit_sloped_canopy(u0, u1, y, depth, col, wall, fascia := none)` | Shallow raked entrance canopy with a fascia, soffit, cheeks and a shade line. An opaque fascia colour adds a pale cap band. | 12 to 14 |
| `kit_seamed_pitch(eave_a, eave_b, ridge_a, ridge_b, copper, spacing)` | Local roof plane with folded seams running up the pitch. Repeat the ridge point for a hip. | 1–2 per plane and 4 per seam |
| `kit_pitch_rooflight(centre, size, gradient, frame, glass)` | Framed rectangular skylight raised off a slope, matching its rise in u and v | 4 |
| `kit_barrel_roof(plan, base, rise, shoulder, wall, roof)` | Shallow six-strip barrel roof along local u, with closed ends and an optional shoulder above the host wall. Used by the Przyokopowa works hall. | 32–40 |
| `kit_rooflight_grid(rect, y, cells, frame, glass)` | Rows of staggered raised and low glazed panels over one metal curb in the local frame | 10 for the curb, 2 per pane and 10 per raised panel |
| `kit_small_barrel_dormer(at, out, y, pitch, roof, face, glass)` | A round-topped dormer with a four-segment barrel dying into the pitch, two cheeks and an arched pane (Kozia) | 22 |
| `kit_moulded_cornice_ring(ring, y0, h, proud, bed, fascia, top, inset := 0.05)` | a moulded cornice round a whole plan: sloping bed, fascia, weathered top running back under the next stage | 6 a corner |
| `kit_slot_window(u, y0, y1, hw, trim, glass, lights := false)` | a compact square-headed window: flat surround, sill strip and dark glass. Set lights for a pane on the current night profile | 6 |
| `kit_archivolt(u, y0, spring, rad, w, proud, col, segs := 6)` | raised stone band around a round arch; start at the spring for the head alone | 2 a segment, 4 for the straight legs |
| `kit_arch_jambs(u, hw, y0, y1, depth, col)` | two reveal cheeks below a cut arch | 4 |
| `kit_arch_glass(u, y0, spring, hw, proud, col, mode := M_STONE)` | an arched pane in a prepared opening; use a negative projection for glazing behind the lattice | 6 |
| `kit_hex_oculus(u, y, r, trim, glass)` | small hexagonal oculus with separate stone surround and glass | 12 |
| `kit_bracket_lantern(at, out, y, glass, glass_base := 0.60)` | iron wall ties, wrought arm and scrolls, with a hood over warm hanging lamp glass. An optional glass base lets a deeper head meet the same hood. Leaves the bracket frame for light registration | 111 |
| `kit_arch_wall(centres, u0, u1, spring, top, rad, depth, col, soffit, segs := 4, back := false)` | the wall over a row of really cut round arches, with their soffits; `back` draws the rear face too (an open gallery). Piers and columns are the caller's | 24 an arch (40 with `back`) |
| `kit_arch_lattice(u, y0, spring, hw, step, rise, bar, proud, col)` | iron or leaded lozenges filling a round-headed opening | 2 a bar |
| `kit_blind_arch(u, y0, spring, hw, field, trim, band)` | a limestone infill with a round head and a narrow archivolt on a solid wall | 28 |
| `kit_figure_relief(figures, stone)` | shallow draped figures on a frieze or pediment. Each `Vector4` gives u, sill, height and lean | 3 a figure |
| `kit_night_pane(u, y0, spring, hw, proud, col, arched := true)` | a pane of light that exists only at night, over the dark glass of an opening (M_NIGHT_LAMP multiplies the colour by 2.4: give a dim one) | 6 (2 square) |
| `kit_silhouette(pts, y0, thick, col, coping)` | a parapet cut to an outline: a scrolled gable, a volute, a carved crown | 6 a segment + 4 |
| `kit_scroll_crest(u0, u1, y, n, h, thick, col, trim, every := 0)` | Szyller's scrolled merlons on a low wall, a stone ball on every `every`-th | 18 a merlon + 10 (+ 25 a ball) |
| `kit_finial_ball(u, v, y, r, col)` | a stone ball on a post or parapet, round from every side | 25 |
| `kit_flood_wall(top)` | says the floodlit wall being drawn is one wall `top` m over the ground however many pieces it has, so `kit_flood`'s cornice glow falls once; 0 ends it | 0 |
| `kit_light(stem, u, y0, y1, hw, proud, arched := false)` | lists one light in `site_lights` (id, place, facing, size) for a reel to play or a check to count | 0 |
| `kit_lights_reset(key)` | forgets a site's listed lights before it is built again | 0 |
| `kit_dormer(at, out, y, body, trim, glass := PAL_GLASS_DARK, style := Dormer.HIP, cover := PAL_ROOF_DARK)` | a dormer on a roof slope: a box 1.3 m wide, 1.5 m over the slope at its front `at` (`out` the plan step down the slope, `y` the slope's height there), base 0.8 m under it, 1.8 m deep, a small hip cap, a framed 0.8 x 1.0 m window lit by chance; takes its own frame and gives the caller's back (the Royal Castle, 2026-11-26). `Dormer.SEGMENT` gives a 1.68 m body, a shallow three-facet hood and a cross sash (Senatorska 34) | about 60, 34 segmental |
| `kit_barrel_dormer(at, out, y, width, rise, pitch, metal, glass)` | round zinc dormer with an eight-facet barrel and a matching arched pane. The front stands at the tile slope's height `y` and the metal closes into the slope at `pitch` rise per plan metre (Oboźna, 2026-12-26). | 40 |
| `kit_peak_dormer(at, out, y, w, h, pitch, roof, glass := PAL_GLASS_DARK, face := none)` | a pointed dormer: a vertical triangle `w` wide and `h` tall on the slope at `at` (`out` down the slope, `pitch` its rise per plan metre), two roof faces back into the slope and a small lit window. Optional contrasting front (white at the Kozia garden). Keeps the caller's frame | 5 |
| `kit_gabled_dormer(at, out, y, width, height, pitch, body, roof, frame)` | A gabled dormer with upright cheeks, a two-leaf casement and a cap that meets the parent pitch. The height is measured to the dormer's eaves (Krakowskie Przedmieście 1, 2026-12-26). | 19 |

`kit_dormer` also takes `style := Dormer.HIP` and `cover := PAL_ROOF_DARK`. The
`Dormer.GABLE` style has a pale triangular face and two pitched cheeks in the chosen
cover, as on Krakowskie Przedmieście 41.

## 4. The palette

Thirty-three names. Each value is the most typical of the colours `landmarks.gd` already used for
that role (clustered in Lab over its 1,278 named colours, 2026-11-13), so taking a palette name
moves an existing model least.

| Name | Hex | For |
| --- | --- | --- |
| `PAL_WHITE_STONE` | `#ebe8df` | white plaster, pale stone, columns, trim |
| `PAL_CREAM_STONE` | `#e2d8c4` | cream plaster and stone |
| `PAL_SANDSTONE` | `#d9c3a0` | sandstone, warm plaster |
| `PAL_OCHRE` | `#d8b67a` | ochre plaster, yellow brick |
| `PAL_GREY_STONE` | `#a8a49c` | grey stone and render |
| `PAL_PALE_CONCRETE` | `#d4d0c6` | copings, pale concrete, paving stone |
| `PAL_WARM_GRANITE` | `#b9b2a2` | plinths and bases |
| `PAL_GREY_GRANITE` | `#8e8a82` | granite, grey bases |
| `PAL_DARK_GRANITE` | `#4a4744` | dark plinths, polished stone |
| `PAL_RED_BRICK` | `#a1503a` | red brick |
| `PAL_DARK_BRICK` | `#8a3a28` | dark and burnt brick |
| `PAL_BROWN_RENDER` | `#7a4a3d` | brown render and piers |
| `PAL_ROOF_GREY` | `#6d7470` | zinc and sheet roofs |
| `PAL_ROOF_PALE` | `#9a9c9c` | lead, pale sheet, flat roofs |
| `PAL_ROOF_DARK` | `#4d5256` | slate, tar, dark zinc |
| `PAL_ROOF_TILE` | `#a8503c` | red tile |
| `PAL_ROOF_GRAVEL` | `#b9b7b1` | gravel and pale membrane |
| `PAL_PATINA_COPPER` | `#6f9a8a` | green copper |
| `PAL_NEW_COPPER` | `#b26a3a` | brown copper |
| `PAL_IRON` | `#2a2c2f` | wrought iron, dark frames |
| `PAL_DARK_STEEL` | `#4a4e52` | steel, dark metal |
| `PAL_ALUMINIUM` | `#c3c7ca` | aluminium, pale rails and frames |
| `PAL_BRONZE` | `#4f4a40` | bronze statues, doors |
| `PAL_GOLD` | `#c9a24c` | gilding |
| `PAL_GLASS_DARK` | `#323a40` | windows of old houses |
| `PAL_GLASS_NAVY` | `#3e4d5a` | office glass, dark |
| `PAL_GLASS_STEEL` | `#5d717c` | office glass, mid |
| `PAL_GLASS_PALE` | `#8fa9b6` | pale curtain wall |
| `PAL_GLASS_BLUE` | `#4a74a6` | blue glass |
| `PAL_DARK_DOOR` | `#34393d` | painted doors and gates |
| `PAL_OAK` | `#5e432f` | wooden doors |
| `PAL_TIMBER` | `#a37a52` | decks, planks, pale wood |
| `PAL_SIGNAL_RED` | `#c8322e` | red paint |

The first kit PR adds the names and uses them in the kit's own defaults. The landmarks that
exist keep their colours (their look does not change in that PR); a landmark takes palette names
the next time it is reworked, with its look check.

## 5. Proving a change did nothing

`game/tools/site_dump.gd` builds every site alone, on flat ground from the committed map only,
and writes every vertex (position, normal, colour, uv, material code) to a folder.
`tools/site_parity.py BEFORE AFTER` compares two folders site by site:

- `same`: bit for bit. A move of code (the kit's core, the split by site) must give this for all
  1,212 sites.
- `near`: the same triangles in the same order, every number within `--eps`.
- `--unordered`: each triangle of one folder has a twin in the other (same colour, normal and
  material, corners within `--eps`), in any order. For a private helper replaced by a kit part:
  the part may draw its boxes in another order and move a sill a few centimetres (under the
  phone's pixel at any zoom), but may not add, drop or recolour anything.

```
mkdir -p /tmp/before /tmp/after
godot --headless --path game --script res://tools/site_dump.gd -- --out=/tmp/before
# ... change ...
godot --headless --path game --script res://tools/site_dump.gd -- --out=/tmp/after
python3 -I tools/site_parity.py /tmp/before /tmp/after
```

## 6. The sampler

`kit_sampler()` builds one street front, one free-standing pavilion, a modern apartment front
and a row of sample fronts, including the panel loggias and flat-roof parapet
(6689 triangles, budget 6755). `check_mesh_quality` examines it like a site (z-fighting, floating parts, normals,
a triangle budget), so a kit part that flickers or hangs in the air fails CI. To look at it:

```
godot --path game -- --nosave --solo=kit_sampler --solo-look=lit --at=... --shots=30 --out=DIR
```

## 7. How the kit grows

The steps are in `docs/architecture/extending.md` ("Extending the facade kit") and the decision
in `docs/architecture/decisions.md`. In short: a missing part or style is added to the kit in the
landmark's own PR, with fixed proportions, a place in the sampler and a row in this file, and the
parity tools show that no other site moved. Changing an existing proportion or a palette value
moves every landmark that uses it, so it is a decision with before and after shots and F's look.
The shader gets no new look.

## 8. What comes next

- Landmarks move to the kit one by one, each when it is next reworked; the allowlist in
  `tools/check_facade_kit.py` is the worklist.
- New styles (a loggia, a bay window, a mansard with dormers, a shop front with an awning) join
  when a second landmark needs them.
- Item 5, the split of `landmarks.gd` by site, uses the same proof tools.

## 9. What makes a building recognisable, and where the triangles go (2026-11-28)

For a building **modelled by hand** (when that is worth it: `street-rounds.md` section 2; an ordinary house gets its ground floor and the shared
wall drawing instead). From the lane the street side's ground floor and first 10 m come first, so spend there before the rest. The whole model is then
read in this order:

| # | What the eye reads | How to get it | Cost |
| --- | --- | --- | --- |
| 1 | **Silhouette and roof** (from afar, from above, from the helicopter) | massing from the outline **checked volume by volume against the 3D Tiles top view (the spec's volumes table, check_spec S5; a refit redoes it)**; the real roof shape, its colour, lift houses and plant as plain boxes | 100 to 600 |
| 2 | **Three colours**: wall, accent, frame | sampled from the daylight photo and kept apart: the wall's plaster or stone, ONE accent (the balcony panels, a brick base, a coloured stair bay), and the window frames (white, dark grey or brown). A trim within 10 % of the wall's lightness is invisible: move it or drop it | 0 |
| 3 | **The bay rhythm** | count the bays of each street front on Street View and write them as a `kit_rhythm` list in the spec (paired windows, a wide living-room bay, a blind stair bay). Never `roundi(width / 3.5)` on a street front: that is the generic grid. Storeys differ too: shop glass at the foot, a taller first floor, a smaller top floor | 0 |
| 4 | **Dressed windows** | `kit_casements` with the building's frame colour and bars. A bare `kit_panes` quad only on courtyard and back faces and on towers over 12 storeys | 12 a window |
| 5 | **Balconies and loggias** | they are what makes a block of flats a block of flats: `kit_balcony_run` and `kit_loggia` in the real stack positions, in the accent colour | 10 to 20 each |
| 6 | **Shade** | `kit_shade` under the main cornice, under every balcony band and over the ground-floor glass; a plinth band (`kit_ledge` in a darker tone) so the building stands on the ground | 2 each |
| 7 | **Night and hours** | the spec's "Night and hours" section (skill section 2, check_spec S6): the family, the profile and the light elements table. `kit_flat(6.0)` on housing so flats light up as flats, `kit_night(...)` with the spec's profile (offices `office_rows`); a lit entrance (`M_PAVILION`) and the stair bay's column of small panes; crowns, edges, floodlight and letters from the table | 0 to 200 |
| 8 | **The one thing people name** | the feature a passer-by would describe (a slanted crown, a red mast, a corner turret, a mural gable) modelled in 3D, never left to a skin | 100 to 500 |

**The budget by face.** Street fronts the player drives past get rows 3 to 6 in full up to 10 m, and above that what makes the building known. Side
faces get dressed windows without balconies unless the photo shows them. Courtyard and back
faces get `kit_panes` in the same rhythm and the wall colour: no trim, no ledges. Count before
building: `bays × storeys × 12` for each street front must leave a third of the site's budget for
the roof and the feature; when it does not, drop the bars (`Bars.NONE`, 8 a window), then the
sill line (6), before dropping a window.

**Towers and long slabs** (more than 12 storeys or more than 300 windows on a face) keep a tower
skin (`M_SKIN`) for the shaft, in the wall colour of the photo, and take real parts only where
the eye lands: the bottom four storeys on the street, the crown, loggia stacks and balcony bands
as `kit_balcony_run` every floor or every second floor. Draw calls do not change: everything is
one mesh in the shared building material.

**The facade sheet is the close look; the pictures from the lane (`street-level-checklist.md` row 7) are the other.** `tools/closeups.sh KEY` renders the four sides at the
driving camera's zoom, by day, at dusk, at night (Evening) and in the dead of night, on one sheet
(`shots/closeups_KEY/KEY_closeups.png`, about two minutes; `--rain` adds a wet night row). Put
each day tile beside the Street View of the same side and each night tile beside the night photo
(or the spec's family when there is none), and answer seven questions; a "no" is fixed before
the pull request:

1. Do the windows read as windows (frame, bars, shade), not dark stamps?
2. Is the bay count and grouping of each street front the photo's?
3. Are wall, accent and frame three clearly different colours, and are they the photo's?
4. Are the balconies or loggias where the photo has them?
5. From the night tile alone, at the driving zoom, could you name the building, or at least its
   kind (offices by floor, flats by flat, a dark museum with a lit entrance)?
6. Does every row of the spec's light elements table show, in its colour and its place?
7. Is the ladder kept (lamps and letters brightest, then lit windows, then floodlit wall, then
   lit ground), and does the dusk row show what the spec's "By day and in rain" line says (the
   face that goes gold, the glass that mirrors the sky)?

The turntable stays the first look for massing and the roof; the facade sheet is the second
look and goes into the pull request with it; the turntable's night row shows the light elements
from every side. Neither holds Google imagery, so both may be posted.

### Which parts make which building (the archetypes, 2026-11-28)

Pick the row, then count the plan with `python3 -I tools/facade_budget.py` before building.

| building | the parts that say so | colours | about, for a 30 m front of 5 floors |
| --- | --- | --- | --- |
| tenement (kamienica), 1880-1914 | `kit_tenement_window` with a different `Head` per floor (GABLE on the piano nobile, HOOD, LINTEL, ARCH or NONE at the top), `kit_gateway`, `kit_shopfront` at the pavement, one or two `kit_oriel` or `kit_french_balcony`, a box `kit_cornice`, `kit_chimney` on the party walls | plaster, a paler trim, wood or white frames | 900 |
| socialist realism (MDM, Muranów), 1950-55 | `kit_arcade` at the pavement, `kit_lesenes` between window columns, `kit_casement` with `Bars.TEE` in a strict grid, a box `kit_cornice` and `kit_attic` | sandstone or pale plaster, white trim | 600 |
| panel block (PRL), 1960-89 | `kit_joints`, `kit_casement` bare or `Bars.MULLION`, `kit_balcony_cells` (SOLID rail in the block's one colour) or `kit_loggia` stacks, `kit_stair_strip` over each entrance, `kit_canopy` | grey or painted panels, one accent | 700 |
| flats of 1995-2015 | `kit_rhythm` units, `kit_loggia` or `kit_balcony_run`, `kit_casement`, `kit_shop_band`; as data: a `look` for `_mf_site` (landmarks/muranow.gd) | white or pale, one accent, dark or white frames | 800 |
| office of the 1960s-70s | `kit_ribbon` on every floor, `kit_lesenes` as piers, `kit_canopy` | pale concrete, dark glass | 250 |
| glass office under 12 storeys | `kit_curtain`, or a frame wall with `kit_panes`; a dark top floor, a plant box | glass, spandrel, mullion | 300 |
| tower | a tower skin on the shaft; real parts only at the base and where the eye lands | the skin's | 100 + base |

### Planning a facade before building it (2026-11-28)

1. From the square-on reference of each street face, count: floors, bays, the unit that
   repeats (window, window, loggia), what the ground floor is.
2. Write that as the spec's facade section and count it: `python3 -I tools/facade_budget.py
   casement:120 loggia:40 shop_band:4:6 --base=500`. The total, rounded up about a tenth, is the
   site's BUDGET, set before the build and not raised after it.
3. Over the level's range? Thin first what the camera loses first: glazing bars, then sills,
   then the faces off the street (a tower skin), then wider bays. Never the rhythm or the colours.
4. Build, `check_mesh_quality --site=KEY`, the turntable, the facade sheet.

For open steelwork, `kit_profile_tube` draws a capped tube along a planar
profile. Its joints share vertices and the caller supplies the section diameter.
