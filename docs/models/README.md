# Models: the tracker and the 3D viewer

F (2026-12-03): one place that shows every building, monument and place we model, have modelled or
plan to, with the priority, to see the progress and pick what comes next; and a page to look at the
models on the map, turn them round in 3D, see how each was made and how it looks by day and at night.

## The files here

| File | What | Who writes it |
| --- | --- | --- |
| `queue/queue-*.md` | the modelling queue, one file a row: rows 1-102, towers T, paused rebuilds A, named landmarks B, main streets C, with lane (C Codex, G Gemini), district, `now` (state) and `claim` | the lane threads, each in its own pull request, only the rows it builds (moved here from the project files on 2026-12-03) |
| `queue/next-*.md` | the ranked next 100 places to rebuild (3 Dec 2026), with the reason, place and source row | the planning thread |
| `queue/README.md` | the file format and the queue's background (lanes, rules, what each lane skips) | rarely |
| `library.md`, `library.json` | the model library (props, instanced meshes, vehicles), not landmarks | `tools/model_library.py` |

One file a row, so two lanes never touch the same file (audit, 2026-12-03). The list of sites the
game builds is not kept in a file: the tracker asks the game each time (`game/tools/export_sites.gd
--list`, about ten seconds headless), so it can't fall behind and no model pull request has a list to
update.

The other sources the tracker reads: `docs/CITY_INVENTORY.md` Part 1 (the ranked places, tiers S, A,
B), `docs/landmarks/specs/*.md` (a spec with no model yet is work in progress), `game/data/photo_fronts.json`
(the names of the photo-front houses, sites `pf_*`) and the landmark scripts (`func _build_KEY`, and
the spec each function's doc comment names).

## The tracker

```zsh
python3 -I tools/model_tracker.py            # build/models/TRACKER.md: totals, "what next" by priority, built by district
python3 -I tools/model_tracker.py --check    # verify step `tracker`: every site, queue row, next-100 row and spec has a row
```

The table is generated, never committed: a committed table would change in every model's pull request
and conflict between them. Status is `done` (the game builds it), `partial` (some of the buildings a row
names are built, or it has only photo street fronts), `in_pr` (named in an open pull request, viewer with
`--prs` only), `in_progress` (claimed in the queue, or a spec without a model), `planned`, `parked`,
`skipped`. Priority P1 is next-100 rows 1-20 and inventory tier S; P2 next-100 21-60, tier A and the
towers T; P3 the queue rows, next-100 61-100 and tier B; P4 everything else.

A queue or list row is matched to the sites it names by name (whole words, accents ignored). When the
match misses (a site without a card name, a short name), write the site key in backticks in the row, for
example `` `radisson_coll` ``: that names it outright.

## The viewer

```zsh
python3 -I tools/model_tracker.py --viewer [--prs] [--blocks] [--text-packs]   # build/models/: index.html, data.json, glb/
cd build/models && python3 -m http.server 8000                   # then open http://localhost:8000
```

It runs Godot (`GODOT`, default `godot`) to build every site alone on flat ground
(`game/tools/export_sites.gd --dump`, about two minutes) with the LoD2 buildings the city shows for it
(a kept skin's buildings recoloured by the city's own `_skin_run`, the buildings a site keeps in its zone,
the measured roofs a block keeps; each on the flat ground at its lowest point, so `game/map/lod2.bin`
must be there: `tools/setup_map.sh`), turns each into a GLB (welded, quantized
positions, vertex colours with the glass flag in alpha, the game's wall UV in `TEXCOORD_0` and UV2, the
material code or style seed and the wall's top, in `TEXCOORD_1`) and packs them into
files of about 1 MB (`glb/pN-HASH.bin`, named by content so a cached pack never mixes with a newer list; an artifact holds at most 511 files). Street blocks get GLBs only
with `--blocks`. The page shows the map with a dot a place (colour = status, shape = kind), filters
(status, kind, district, priority, search, only with a 3D model), the list by priority, and a model
sheet: the model to turn round (drag, pinch, Spin), Day, Dusk and Night, the sun's direction, and the
status, approach, sources, spec and code links. The walls are drawn by the game's own building shader:
`game_shader()` turns `game/shaders/building.gdshader` (with `common.gdshaderinc`) into WebGL2 GLSL at
every build, so the windows, shop fronts, panes, glass, roofs, floodlit Palace and night windows are the
game's, not a copy that drifts. Left out: the street-lamp wash (the lamp maps are the map's, not the
model's), the ghost and tunnel cuts, and the game's lighting (the viewer lights with a plain sun). The port
(`game_shader()`) carries the game's `fragment()` too, up to its shadow-pass block, so a new
parameter there reaches the site; the viewer only lights its ALBEDO and EMISSION. Both shaders are
compiled as WebGL2 with `glslangValidator` (apt `glslang-tools`) at every build, and the build fails
when they don't compile or when the game adds a varying the port does not know (8 Dec: a new
argument to `facade()` emptied every model on the live site). Fine window patterns shimmer a
little zoomed out on a low-DPI screen (the game fades them through its own lighting); accepted. The GLB
packs have a ceiling, `MAX_GLB_BYTES` (220 MB; 154.5 MB on 24 Dec): the build fails over it, and
the site then stays on its last good build. The
turntable (`tools/turntable.sh KEY`) is still the check for a model.

## When you add or change a model

1. Mark its row in `queue/` (`claim:` when you start, `now: built, #N` in the pull request) in the same
   pull request. A place that has no row yet gets a new file with the next free number.
2. `python3 -I tools/model_tracker.py --check` (verify step `tracker`) must stay OK. The new site shows
   up in the tracker by itself.

## Where it lives

**https://models.aroundwarsaw.app**, public (F, 2026-12-04), kept out of search engines
(`site/models/_headers`, `robots.txt`). `.github/workflows/models.yml` builds it with `--viewer --prs`
on every merge to main that touches the queue rows, the specs or the tracker, every night (new models,
the map, the "In PR" marks) and by hand (Actions, "models", Run workflow), and deploys `build/models/` as the
Cloudflare Worker `aroundwarsaw-models` (`site/models/wrangler.jsonc`, the same Cloudflare secrets as
the landing page). It holds only the game's own geometry and the tracker's data: never put 3D Tiles,
Street View or reference photos in it: `python3 -I tools/model_tracker.py --guard=build/models` (run by
the viewer build and again before the deploy) fails on `refs/`, 3D Tiles or Street View names, home paths
and key-looking strings, and the build rewrites a note's `refs/...` folder as "reference photos".

The earlier copy, an artifact (https://claude.ai/artifact/5M4fXwnAJGZY5yvfWwTuiW), was built with
`--prs --text-packs` (an artifact serves no binary files, so the packs are gzip in base64 `.txt`).
