# Models: the tracker and the 3D viewer

F (2026-12-03): one place that shows every building, monument and place we model, have modelled or
plan to, with the priority, to see the progress and pick what comes next; and a page to look at the
models on the map, turn them round in 3D, see how each was made and how it looks by day and at night.

## The files here

| File | What | Who writes it |
| --- | --- | --- |
| `sites.json` | every landmark site the game builds: key, card name, kind (`model`, `tower`, `skin`, `block`, `quiet`), box centre and size. One line a site, sorted by key | `game/tools/export_sites.gd --list` (below); verify step `sitelist` fails when it falls behind `landmarks.gd` |
| `queue.md` | the modelling queue: rows 1-102, towers T, paused rebuilds A, named landmarks B, main streets C, with lane (C Codex, G Gemini), district, state and claim | the lane threads, by hand, in their pull request (moved here from the project files on 2026-12-03) |
| `next-100.md` | the ranked next 100 places to rebuild (3 Dec 2026), with the reason and the source row | by hand |
| `library.md`, `library.json` | the model library (props, instanced meshes, vehicles), not landmarks | `tools/model_library.py` |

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
(`game/tools/export_sites.gd --dump`, about a minute), turns each into a GLB (welded, quantized
positions, vertex colours, the building shader's material code in `TEXCOORD_0`) and packs them into
files of about 1 MB (`glb/pN.bin`; an artifact holds at most 511 files). Street blocks get GLBs only
with `--blocks`. The page shows the map with a dot a place (colour = status, shape = kind), filters
(status, kind, district, priority, search, only with a 3D model), the list by priority, and a model
sheet: the model to turn round (drag, pinch, Spin), Day, Dusk and Night, the sun's direction, and the
status, approach, sources, spec and code links. The night look is the viewer's own sketch of the
game's (lamps, dials, lit glass pavilions, floodlit stone, a share of lit panes and windows), not the
game's shader; the turntable (`tools/turntable.sh KEY`) is still the check for a model.

## When you add or change a model

1. A new site (or a renamed card): `godot --headless --path game --script res://tools/export_sites.gd -- --list=../docs/models/sites.json`
   (verify step `sitelist` tells you when).
2. Mark its queue row in `queue.md` (state and claim columns) in the same pull request.
3. `python3 -I tools/model_tracker.py --check` must stay OK.

The published copy (an artifact F opens on the phone, https://claude.ai/artifact/5M4fXwnAJGZY5yvfWwTuiW) is built
with `--prs --text-packs` (an artifact serves no binary files, so the packs are gzip in base64 `.txt`,
22 MB for 817 models) and published again after a batch of models lands.
