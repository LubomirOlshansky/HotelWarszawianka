---
name: model-from-photos
description: How Around Warsaw builds a landmark or building model that reads as the real one - reference photos first (any photo from the internet, any licence, as reference only; Commons, Mapillary/Panoramax and the rest, kept in the gitignored refs/ and never shipped), a spec written from the photos at a set detail level, the build, and a side-by-side check of the game shot against the photo with a scored checklist. Use when writing a landmark spec, building or reworking a model (landmarks.gd, models.gd, props.gd, map_builder facades), and when accepting one.
---


# Models from photos: the detail bar and the photo check

Photos, then a spec from them, then the build, then a side-by-side check. Detail: `reference.md`, same section numbers.

## Gates every build and refit passes (moved from CLAUDE.md, 2026-12-10)

- Before the PR, run `tools/turntable.sh KEY` for every site built or changed. Look at the sheet (`shots/turntable_KEY/KEY_turntable.png`: all sides, lit, flat and silhouette, the top; a kept skin shows its LoD2 building) and say in the PR what it showed. City shots come after it, not instead of it. The "model done" reply to F opens with the sheet itself (attached, or on the lane's turntable page), never only its path.
- Then `tools/closeups.sh KEY`: the facade sheet shows windows, balconies and colours at the driving camera's zoom. A new building follows `docs/design/facade-kit.md` section 9 (lean kit parts, the real bay rhythm, three colours). Its PR shows that sheet too.
- Shape first, from the 3D view, every build and every refit. The spec's Massing section holds the `3D check` line and the volumes table (`tools/massing_parts.py` for the map side, 3D Tiles top and orbit views for the rest: storeys, setbacks, roof, which parts in the zone are a neighbour's). `tools/check_spec.py` fails without it (rule S5). Look at `tools/refs_compare.py KEY` before any facade work. The PR repeats the table with our own top render.
- Night: the spec's Night section (`check_spec.py` rule S6) names the night photo, the family, the profile and the light elements. The PR shows the facade sheet's dusk and night rows.
- **One build, one dedicated run, even inside another task** (2026-12-11, Kruczkowskiego houses: two inline Claude passes rejected, then one dedicated Gemini run accepted from the same kind of photos). A reel, area or fix thread that must change a building's look does not hand-edit it between its other items: it gathers the pack (section 1), writes the builder brief from the template (reference.md §6e) and gives the build to one run whose only goal is that model (`object-modeler`, or a fresh Opus run; Gemini only after F rejects a Claude version). Every gate here applies to it.
- **No reuse by analogy.** Parts of another site (`_pwt_tower`, a neighbour's arcade) are used only where that side's photo shows the same element. "Same architect", "same bridge" or "same family" is not a reason. When the photo shows a window, lattice, parapet or gable the kit lacks, add the kit style (`facade_kit.gd`, documented in facade-kit.md) instead of the nearest one: a nearest style that looks different in the side-by-side is a fail.
- **Close up before the scene.** The builder iterates on `turntable.sh` and `closeups.sh` tiles placed beside each side's photo (one sheet per building, `build/<KEY>/sheet_*.png`) until every face matches. A reel or city frame at 90 m cannot show windows and never stands in for that sheet. A code review (Codex or other) is not a look review.
- Every side, a photo: fetch a street-level photo of every side a street or square sees before the brief. The spec's Facade section holds the sides table with the hero sides (`check_spec.py` rule S7). Briefs name sources and never describe a facade from memory. A reviewer who did not build it reads `tools/refs_compare.py KEY --sides` (sections 6c-6d).

## 1. Reference photos (before any spec)

Order: (1) facts (Haiku `scout`); (2) 3D Tiles, started first in the background: `node tools/tiles3d/render.mjs --building="NAME" --slug=KEY --angles=8 --pitch=-25`; (3) Street View: `python3 -I tools/streetview_fetch.py --building="NAME" --slug=KEY --fov=100` (a building set back in a garden gets its faces from 3D Tiles); (4) Mapillary, Panoramax, Commons, F's photos for what is missing; (4b) a night photo ("NAME nocą", "NAME w nocy", "NAME night"); (5) GUGiK orthophoto, optional. Write no spec line before steps 2 and 3 are back.

- **Every side, a photo, before the spec** (S7). The lane session (not the sandboxed builder) fetches at least one street-level photo of every side a street, square or park sees into `refs/KEY/photos/` and checks the files are there. A side with no photo is a hole, not a side to invent; `none (WHY)` only for a non-hero side.
- **Google images stay local** (Street View, 3D Tiles, any sheet holding them, e.g. `refs/KEY/KEY_vs_refs.png`): in `refs/` only, never in a PR, artifact, post or attachment, never pushed to the shared store. Delete `refs/KEY/streetview` and `refs/KEY/3dtiles` when the model is accepted. Look by eye only; never export, cache, trace or import the mesh.
- **The shared folder holds our own pictures only**, never a Street View image, 3D Tiles render or compare sheet showing one. To hand Google references to another thread, give it the command that renders them.
- **The pack a builder gets, at least**: one `--area=R` 3D Tiles orbit round the whole group (a per-house `--radius` render under a bridge deck or arcade puts the camera inside it); Street View aimed at each building with `tools/streetview_fetch.py X Z --heading-to=LAT,LON` from three standpoints (one per street that sees it); F's photos. Two frames of one face is not a pack.
- A square, street front or block is one 3D Tiles run (`--area=R`), not one per house (one run is one billable request; fetch few Street View headings, images are the billable call). Look at one sheet per source, not twenty files. Open every photo before use; drop wrong buildings, crops, interiors.
- The spec may start while the render runs, but Roof and the roof rows say "pending top view" until it is back. Count roof elements and colour on the top view. OSM `h` is a guess: heights come from storeys x the photo and 3D Tiles side views.
- **Any photo from the internet is allowed** (F, 2026-11-08), any licence, reference only, kept in gitignored `refs/`, never shipped. Do not wait for the user for photos.
- Store `/mnt/project-files/refs/<slug>/`, working copy `refs/<slug>/`: `python3 -I tools/refs_store.py pull <slug>` before a spec, `push <slug>` after gathering. Every file gets a `SOURCES.md` line.
- Take 3-4 daylight photos a building (street front, elevated view with the roof, a detail) and one night photo for every L3 site and tower, in `refs/<slug>/night/<slug>_night_N.jpg`. With none, the spec writes `Night check: no night photo (WHY), family default` (L1 and L2 only; an L3 site waits for the photo).
- Street level: `python3 -I tools/street_photos.py X Z --r=40 --slug=<slug>` from 2-4 points. Car photos lean: read storeys and bays, not proportions. Never crop a person into a reference. Photos are never published, traced into textures or shipped. Apple 3D views: look only, never download or copy. Orthophoto towers lean: roof plans from low buildings, a tower's footprint from OSM.

Details: reference.md §1.

## 2. The spec (Opus, from the photos)

Self-contained, every value filled (the builder may have no photos):

1. **Identity**: the 3-5 features that make a passer-by say its name. Judged first.
2. **Massing**: OSM footprint, heights from LoD2 and photos (storeys x ~3.2 m), setbacks. **Check the shape against the 3D view volume by volume, for a new build and every refit** (S5). Run `python3 -I tools/massing_parts.py X0,Z0,X1,Z1`, then write the **volumes table** `volume | map | 3D view | verdict`, one row per mapped part and per volume the view shows (storeys counted on the view, x 3.2 m flats, x 3.7 m offices). Verdicts: `match`, `fixed: ...`, `differs: ...` (reason), `not ours: ...`. Above it: `3D check: refs/SLUG/3dtiles/SLUG_top.png YYYY-MM-DD`. **A refit never inherits the old spec's massing**: its spec comes off `tools/spec_massing_legacy.txt` in the same change.
3. **Facade, base to top**: base, middle (bays per face, storey bands, recess, piers), top.  Each street front's bays are a `kit_rhythm` list counted on Street View (`[2, 1, 1, -1, 1, 1, 2]`) with frame colour, glazing bars and where balconies stack; an even `width / 3.5` grid only on courtyard and back faces. **The sides table** (S7) opens the section: `side | faces | view | photo | hero | shows`, one row per side a street, square or park sees. `view` is the turntable yaw (0 = from the south). Hero sides (most seen by the reel camera, a busy road or a square) get the detail budget and the strictest look. `shows` is written from the photo, never from memory, and counts orders, columns, bays, openings.
4. **Roof**: shape, crown, skylights, plant, spire, counted from a top view (`*_top.png` or `ortho.jpg`), not guessed. Name the file read.
5. **Colour and material**: sampled from daylight photos, mapped to the art bible's palette, a material code per part. **Name three colours apart: wall, one accent, window frames.** A trim within 10 % of the wall's lightness is invisible.
6. **Ground**: what stands at its foot.
7. **Night and hours** (S6). Labelled lines: `Night check: refs/SLUG/night/SLUG_night_1.jpg YYYY-MM-DD` (or the no-photo form above); `Family:` one or two from the list in reference.md §2; `Profile:` one from that list (`flats_warm` is the housing default; until Part B the builder writes it beside the site's `kit_flat` call as a comment, nothing else); the **light elements table** `| element | where | colour | hours | kit call |` (elements: `crown`, `edges`, `flood`, `letters`, `lobby`, `aviation` = steady red lamps on anything over ~55 m, `screen`, `stairwells`; none: one row `| none | - | - | - | WHY |`; the kit call names the part even if it does not exist yet); `By day and in rain:` one line. **Ladder**: lamps and letters brightest, then lit windows, then floodlit wall, then lit ground. A floodlit wall never outshines a lit window. Family defaults and lists: reference.md §2.
8. **Detail level and budget** (section 3), and the shots to take.
9. **Parts table**: id, shape, size, position, material code, identity feature. The builder names functions after part ids. **Ordinary windows are `kit_casements`, balconies `kit_balcony_run`, loggias `kit_loggia`**; `kit_window` box styles only where real stone shows. Set the budget from `python3 -I tools/facade_budget.py` before the build (archetype rows: reference.md §2). Windows, balconies, ledges, cornices, pilasters, columns, pediments, porticos and lanterns are kit parts (`docs/design/facade-kit.md`): the shape cell names part and style, the material cell a palette name. A part the kit lacks is a new kit style, not a helper of the landmark.

Spec path: `docs/landmarks/specs/<slug>.md`. `tools/check_spec.py` FAILs a missing section, level, budget number, parts-table cell, 3D check (S5) or Night section (S6). A spec touched for any reason takes its Night section and leaves `tools/spec_night_legacy.txt` in the same change. Run it before handing the spec to the builder.

Details: reference.md §2.

## 3. Detail levels

L1 silhouette (background). L2 articulation (base/middle/top, real window rhythm, cornices, roof shape; every named landmark). L3 signature (L2 + every identity feature in 3D and its ground; hero landmarks).

Detail costs triangles, not draw calls: it goes into the one shared building material via the landmark material codes, merged into the site's mesh. Budget is a spec value by level, never raised after the build to pass the check (a site over its level says why in the spec): L2 up to ~3,000, L3 up to ~8,000 triangles. The budget goes into `BUDGET` in `game/tools/check_mesh_quality.gd` in the same change (no entry fails). No new material, light or MultiMesh without a measured before/after draw-call count. Window grids belong in `building.gdshader`, not one mesh per window.

## 4. The checks, in this order

1. **Automatic** (builder, before any review): the site's budget and mesh check (`godot --headless --path game --script res://tools/check_mesh_quality.gd -- --site=KEY`); the whole run is the gate once before the PR, with `tools/verify.sh --quick`. A FAIL goes to the builder, not the reviewer. A new site on an unnamed OSM outline needs its box in `tools/bake_sectors.py` `SITE_AREAS`. Another model may already stand in the outline: run `check_sites.gd` (fix: the block's id in `fronts.gd` `_find_blocks`' skip list) and take one city shot at the end.
2. **The builder's own look, in stages**: massing first (`python3 -I tools/refs_compare.py KEY`, compare every volume of the volumes table with the 3D view, top pair first; not optional, before any facade work), then facade, then roof and details, each rendered and compared before the next. Night last, on the facade sheet's dusk and night rows and the turntable's night row, against the night photo and the light elements table. Measurable gaps are fixed against the photo in the stage; what the photos don't settle goes to Escalate.
3. **The per-side review** (6c). A missing defining feature on a hero side fails the build.
4. **The reviewer** (`art-director`, Opus): section 5.
5. **At most two fix rounds.** Still failing: the spec is wrong or open, the lane session re-specs or asks the user. No third guess.

Detail without draw calls: cornices, pilasters, columns, battlements and lamps are triangles merged into the site's mesh with the shared material (no automatic instancing in Mobile); only a kind repeated across the map gets one MultiMesh. No new node, material or decal per detail.

## 5. The photo check (after the build)

- **Matched shots**: per silhouette photo, a game shot from the nearest angle (`--at=x,z`), 2532x1170, day; top view against the 3D Tiles top or `ortho.jpg`. Plus before/after.
- **Shots for the judge**: also one unlit (flat) and one silhouette shot per main angle.
- **One sheet**: after the turntable run `python3 -I tools/refs_compare.py KEY`. Builder looks and reviewer scores start from it. It holds Google imagery: `refs/` only.
- **Facade sheet second** (`--rain` for L3 sites and street fronts): put day tiles beside the Street View of that side, night tiles beside the night photo, and answer the seven questions of `docs/design/facade-kit.md` section 9. A "no" is fixed before the PR. The sheet goes into the PR and to F with the turntable (no Google imagery).
- A path in the shared folder alone is not showing the turntable to F.
- **Photo first**: the reviewer scores photos and shots before reading the spec. Scores 1-5: silhouette, proportions, colour, identity features (each named: there or missing), facade rhythm, roof (against the top view), ground, night identity. Every score cites what in the shot earns it. **Pass: every score >= 4 for L3, >= 3 for L2 (night identity too). A missing identity feature is a fail whatever the scores.** A one-point difference is noise: look again, do not argue. Anchors: reference.md §5.
- **Two builds**: compare pairwise twice with the order swapped; if the answers disagree, it is a tie.
- **Defects**, by eye always: z-fighting, a part inside another, floating or sunken parts, gaps at joins, faces vanishing at a zoom.
- **The user picks last**: the report shows photo, before and after per hero landmark; the user's "no" sends it back.
- `docs/LANDMARKS.md` holds each landmark's state: a thread that lands an item ticks its row. **A log per landmark**: `docs/landmarks/<slug>.md` (spec link, scores per pass, fixes, what still differs). The next thread reads it first.

## 6. Who does what

Facts: `scout` (Haiku). Tools, sheets, spec, street photos of every side (S7, the builder's sandbox may block downloads), city shots once at the end: the lane session (Opus; `scout` for the photo search). Build, mesh check, turntable: `object-modeler` (Sonnet). Fix rounds: the lane session, small edits itself, large ones back to the builder. Per-side review (6c): not the builder; `art-director` or a fresh run. Score (section 5): `art-director` for every L2 and L3 site, photo first, at most ~300 words, after the lane's first fix round. Final pick: the user. Fable only for a hero landmark's acceptance or a disputed look. Times: reference.md §6.

## 6a. The NIGHT paragraph for a lane brief

Every brief to a builder (Codex and Gemini lanes, `object-modeler`) carries, beside SHAPE FIRST, the NIGHT AND HOURS paragraph: the spec's Night section is part of the build; build every light-elements row the kit can make today (`M_LAMP` strips, `M_PAVILION` lobby glass, `FLOODLIT_SITES`, neon signs) in its colour and place; a row with no kit call yet is left for Part B and named in the report; write the `Profile:` beside `kit_flat` as a comment; run `closeups.sh` and `turntable.sh` and answer questions 5 to 7 of the kit doc's section 9 in the report. Verbatim text to paste: reference.md §6a.

## 6b. A place that is not a landmark site

Furniture, signs, standing people or a small structure at one spot is a **place script**, not a site in `landmarks.gd` and not a `_build_x` hook in `main.gd`: a script that `extends "res://scripts/place.gd"`, meshes through `pour(...)`, one row in `Places.TABLE` (`game/scripts/places.gd`) with its triangle budget. `check_place_scripts.gd` holds it (docs/architecture/extending.md).

## 6e. The builder brief (template)

Every builder run gets a written brief in this shape (reference.md §6e holds the template, taken from the accepted Kruczkowskiego brief): what and why, with F's rejection words quoted verbatim; the code to replace and what to keep; the reference pack by folder, with what each file shows and which side it faces; **"What the photos show"**, a per-face inventory written by the lane session from the photos (base to crown: plinth, window groups and their glazing, bands, the stage over, parapet, gables, lamps), ending "check it yourself against them"; the rules (kit, one surface, budget, colliders); the verify loop (turntable and closeups beside the photos, iterate); and the report (per house and face, the photo it was matched against, the side-by-side sheets). After F rejects a version, the next pass gets this brief with the new words added, never a quick fix.

## 6c. The per-side review (not by the builder)

The builder's own scores are not the acceptance. After the turntable and `tools/closeups.sh KEY`, the lane session runs `python3 -I tools/refs_compare.py KEY --sides` (row 1 each side's street photo, row 2 our model from that side) and gives only that sheet and the spec's sides table to a reviewer that did not build the model (`art-director`, or a fresh run with no build context). Per side ask **"What does the photo have that ours does not?"** as a list (orders, column groups, bays, openings, roof line, colour). A defining feature missing on a hero side is a FAIL back to the builder with that list; on a non-hero side a note. The sheet holds the photos: it stays in `refs/`. Details: reference.md §6c.

## 6d. The SOURCES paragraph for a lane brief

Every brief to a builder carries, beside SHAPE FIRST and NIGHT, the SOURCES, NOT MEMORY paragraph: the brief names the sources (3D Tiles folder, `refs/KEY/photos/`, addresses) and the hero sides, and never describes a facade. The builder's first output, before any code, is a side-by-side inventory from the photos, one entry per row of the sides table (orders, column groups and count, bays, openings, roof line). If the brief or spec disagrees with a photo, write the conflict at the top of the report and follow the photo. A side with no photo is not invented: say so and stop on it. Verbatim text to paste: reference.md §6d.

## 7. Evals (planned, not run yet)

Plan: build the Palace, the Rotunda and the Muzeum Sztuki Nowoczesnej with and without this skill, score both with `art-director` by section 5. Details: reference.md §7.
