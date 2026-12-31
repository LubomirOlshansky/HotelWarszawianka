# Street fronts: houses read from street photos, built whole, checked closed

F, 2026-12-05: "plan the next 100 buildings and fronts for the new city, maybe roofs; we need a
good agent approach to put fronts where they are needed", then, after the Old Town fronts seen from
below ("badly laid on, a hole by the roof"): "a skill that builds fronts well, integrates them and
the roofs correctly, and checks the integrity, that nothing sticks out".

Plan and the ranked list: the Claude Doc "Next 100 buildings and street fronts" (linked from the
change note). The skill that runs it: `.claude/skills/street-fronts/SKILL.md`.

## Why a new path (and not more photo fronts)

`game/data/photo_fronts.json` (424 houses, fronts.gd `_build_photo_fronts`) lays dressed slabs
over the map's own LoD2 mass. Two surfaces that were never made for each other meet at the eave and
the corners: where the slab ends under the LoD2 roof a strip of sky shows, where the LoD2 wall
leans the slab stands off it, and from below the slab's underside shows. That is the class of
defect F saw at Plac Zamkowy.

A street-front house is drawn **whole** instead: its mapped parts lofted to their heights, every
wall, the roof and the parapet from one builder (`_mf_site`, common.gd), the street faces dressed
with the lean kit (facade-kit.md section 9), the other faces the punched-window skin. The site's
zone replaces the map's building, so nothing is laid over anything. The geometry goes into the
shared building surface: no draw call of its own.

## The data

`game/data/street_fronts/SET.json`, one house a line (two pull requests on one set touch different
lines). Each house: `id` (`SET_<centrum building index>`), `rank` (front_needs.py), `street`,
`read`, `walls` (the street walls front_needs.py found, with the outward direction), `parts`
(outline `p`, height `h`, foot `mh`, copied from the map so both city paths find them), `look`,
`budget` (triangles), `note` (what the photos showed). Site key `sf_<id>`, quiet (no card).
When a dated 3D view shows an open plot where the map still supplies a building, `open_plot: true`
keeps the replacement outline quiet and emits no building mesh or collider. Name the evidence in `shape`.

The look's keys are `_mf_site`'s, listed in its doc comment in common.gd. The street-front keys
added on 2026-12-05: `win` (window size), `balc`/`balc_from`/`balc_to`/`balc_d` (balconies on
chosen bays of the unit), `roof_shape: "mansard"` with `roof_rise`/`roof_in` (the street fronts
slope in, the other walls rise straight, one ring to the next, so the roof meets every wall).
Without these keys a look builds exactly what it built before (pokorna2, slominskiego5/7 dumps
byte-identical).

Profiled fronts can specify `ribbon` ([start and end face fractions, pane height, bay pitch]) or
`stairs` ([[face fraction, half width]]) for the kit's ribbon windows and lit stair strips. A
`solar` rooftop row adds the photovoltaic panel count after its colour and sits on a flat roof.
The optional `night` key selects a kit room-lighting profile. Shop glass uses the lit pavilion mode.
Set `recess` on a balcony stack to use the lean loggia. A shop row with `flush` uses lean glazing
over the plinth. With `mesh_signs`, the words are kit letters on the shared building surface.

On a sloping street, a facade can use `openings` in place of its ordinary ground-floor bays.
Each row has `at` (fraction from the kit face's start), `half` (half width in metres), `kind`
(`shop`, `door`, `window` or `vent`), `sill` (metres above its pavement threshold, zero for
doors) and `head` (metres below the level first-floor line, or above the threshold for a vent).
Rows can share a bay at different heights. Optional fields include `transom`, `barred` (windows),
`hood` (doors), `plate` (blue address plaque), and `sign: {text, panel, letters}` with hex colours
(`tall` and `half` set the panel's height and half width when it is larger than its bay).
A face can set `opening_frame`, `base_color` and `plinth: [height, colour]`.
The threshold uses the highest terrain sample 0.5 m outside the left edge, centre and right edge.
Low pavement at a shop or door gets a dark stone tread. The plinth follows the pavement between
bays, and `check_site_ground` checks the recorded levels on the real terrain.
Ordinary profiled fronts share a level floor line set by their highest dressed pavement sample.
Shop sills and portal feet follow their own spans, and the lowest flat windows keep 0.45 m of clearance.
The mapped eaves set the upper limit on full storeys, and the ground check covers automatic units too.
Legacy dressed fronts use the same floor lift and sill rules with their existing bay layouts.
On houses with authored openings, automatic faces keep their authored floor lines and grade each
buried opening on its own. Villa and court openings also use their own pavement samples.
On a punched shader wall, plain wall fills the buried rows up to the first complete row above the
highest sampled pavement. The upper window rhythm stays in place on the shared building surface.
The terrain check verifies that shader rows clear their wall's pavement samples. The survey's
0.25 m burial tolerance applies to the added mesh-opening checks.

Use ordered face fractions in `axes` for measured upper window positions. A stack with `french: true`
uses a French window on its matching axis. A `loggias` row can set `french` to the number of French
windows behind its picket rail.

A shape that no other house has goes into the street's own part (`landmarks/street_<name>.gd`), not
into `front_profiles.gd`. The house's look names the function in `own`, and `landmarks.gd` runs it
with the site after the shell is built, so the walls behind it are closed already. Doors and shop
windows drawn there are added to `fp_openings`, so that `check_site_ground` reads them too. A house
row's `replaces_photo_fronts: ["b850"]` takes over an older front from `photo_fronts.json`.

For a corner with its own windows and balconies, `corners: [[x, z, tangent, "chamfer"]]`
clips a mapped corner to one straight face. Anchor a `facades` row to that face and give it
its own rhythm and stacks. A facade can carry a rusticated base (`grooves: [spacing, height]`)
and a lit stair strip (`stair: [fraction, half width]`). A bay can use `bowed: true` for three
casements on a curve, and a balcony stack can use `curved: true` for half-elliptic slabs. The
optional `night` profile also lights yard panes on its schedule. The third entry in a
`yard: [start, end, "bare"]` row selects bare panes for a court.

Set `stone: true` on a stack for the kit's bracketed stone balcony. The third entry of
`grooves: [spacing, height, true]` runs the courses above the shop floor. A face can set
`gate: [half width, spring height]` and `cornice_brackets` in metres between brackets.
On a `firewall`, a `patches` row `[left, right, bottom, top, colour]` describes repaired render
in fractions of the wall's width and height.

`attic.rise` and `attic.inset` describe a roof with a measured eave and a shallower pitch. A rise
of zero gives a flat deck at the eave. A face can set its `parapet` height in metres to hide the
eave from the street. `gable` accepts one crown or a list of crowns. Set `scrolled: true` for the
stepped shoulders of an ornate gable. A dormer row's `skip` lists zero-based positions reserved
for those larger crowns. `roof_panels: [[left, right, near, far, colour]]` places repair sheets
at fractions along the roof face and up its pitch.

## The steps

1. **Find**: `python3 -I tools/front_needs.py` scores every wall that faces a driving road (length x
   height x road weight, rays 45 m, party walls dropped) and leaves out what a site already covers
   (its outlines, `export_sites.gd --zones`) and what another lane claims
   (`docs/fronts/claims.json`). Output build/fronts/needs.json + needs.md: rows of touching houses
   on one street, street sets of up to 40 houses.
2. **Set**: `python3 -I tools/front_set.py init --set=NAME --rows=...` writes the set file with
   starting looks from the house-type zone. For a surveyed list, `--houses=ID,ID,...` uses the
   zero-based `centrum.json` building indexes, including claimed houses and yard parts.
2b. **Roofs**: `front_set.py roofs --set=NAME` reads each part's measured roof from the LoD2
   model: `eave` (where the walls stop), `ridge`, and `open` (the outline edges facing a street or
   court). A part with a 1.5-6 m rise gets `roof_shape: "pitched"`: slopes up from the open edges,
   straight gables on the party walls, built from the walls' own ring so the roof cannot gap or
   poke through. (Dobra's first build put flat boxes where LoD2 has pitched roofs: 14 of 15.)
   **The shape rule for street fronts** (CLAUDE.md, F 2026-11-28; audit 2026-12-05): these houses
   have no spec under docs/landmarks/specs, so their 3D check is the `shape` line `roofs` writes
   per house: LoD2's eave and ridge per part, from the same 1 m grid as `tools/massing_parts.py
   --heights`, dated. A part whose ridge stands more than 6 m over its eave is a block with a
   tower on it, marked SPLIT: `check_fronts.gd` fails the house until its look has `cuts`/`rest`
   (or it moves to the model queue). A house with no shape line fails too. Dobra's two towers on
   podiums (2355, 2341) left the set for that reason.
   Run the roof survey before splitting a solid mapped outline around a visible court. The
   wings inherit the measured levels and need their own open court edges and replacement probes.
3. **Look**: `front_set.py photos --set=NAME` takes one Street View image per 25 m of street wall
   (refs/fronts-NAME/, never committed; ~300 a day for the whole project; `--max` caps a set,
   default 60). Dobra used 49, Jagiellońska 46. F OK'd Street View for street fronts on
   2026-12-06 (the parked question, answered "yes"), inside the project's daily cap.
4. **Read**: an agent looks at each house's photos (`front_set.py brief`) and writes the look:
   colours, floor height, the shop floor, the bay rhythm (`unit`, `unit_w`), windows, balconies,
   roof. `front_set.py read --set=NAME --looks=FILE` merges it and marks the house read.
4b. **Old houses out**: `front_set.py old --set=NAME --write` names the LoD2 houses that would stay drawn
   inside ours (their box centre lies in a court or on a neighbour's plot; eight of 38 on Nowogrodzka).
5. **Build + budget**: `check_fronts.gd --set=NAME` once, then `front_set.py budget --set=NAME
   --log=LOG` sets each budget to the measured count + 20 %; later changes must fit it.
6. Run the full check with `tools/verify.sh --only=fronts1,fronts2,fronts3`. Each part must print
   `fronts: OK`. Part 1 runs the probe selftest.
7. **See**: `tools/closeups.sh sf_ID --rows=day,night` beside the street photo; a contact sheet
   for the set goes to the PR (our renders only, never the Google image).
8. **Land**: one PR per set, change note, phone check, audit GO.

## Lessons from the Old Town fronts (Kamienica Johna and Prażmowskich, 2026-12-05)

- Shader windows and modelled windows never share a wall. Old street-block models put glassless
  kit frames on walls that also drew the building shader's window grid, out of step: double
  fronts. Here a dressed face (`full`, `windows`) is plain stone (M_STONE) and an undressed face is
  the skin with no kit windows; only `stacks` puts loggias on a skin, by design.
- A kept LoD2 roof lifted to the lowest wall top lets taller attics poke through it. Here the roof
  is built from the walls' own top ring, so no wall top can stand above the roof over it.

## The integrity gate (check_fronts.gd)

Every house built alone on the flat stub map, its triangles probed:

| Probe | Fails when |
| --- | --- |
| HOLE | a ray from outside (level, from 45 degrees above, from 30 degrees below) reaches a point 0.4 m inside a wall unblocked, on a 1.2 m grid up every street and side wall and just under the eave |
| ROOF | a vertical ray over the inside of a part meets nothing at or above its eave |
| OUT | a vertex more than 1.6 m outside the outline, above the top + roof + plant room, or under the ground |
| ZFIGHT, FLOAT, DEGENERATE, BADNORMAL, plain | any (mesh_probe.gd's counts; no ratchet for new houses) |
| COVER | the plain map house under a part is still drawn: the map asks at one point (the vertex mean for an outline, the box centre for a LoD2 run), which a concave house (an L or U round a court) does not contain; `fronts.gd` adds a 0.65 m probe circle there, and the check also fails if a circle takes a neighbour's centre |
| BUDGET | missing, or exceeded |

A selftest breaks the first house three ways (the top 1.2 m of wall gone, the roof gone, a slab
3 m off the front), takes the probe circles off a concave house, and fails if any probe misses its break, so a change that blinds a probe fails
the step.

## Caps (set by the pilots)

Dobra pilot (13 houses, 2026-12-05): 300 to 4,700 triangles a house; all pass the gate. Sector triangle and build-time caps are set from the Dobra and Jagiellońska
pilots before the loop runs on more sets.
