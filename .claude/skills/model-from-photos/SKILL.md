---
name: model-from-photos
description: How Around Warsaw builds a landmark or building model that reads as the real one - reference photos first (any photo from the internet, any licence, as reference only; Commons, Mapillary/Panoramax and the rest, kept in the gitignored refs/ and never shipped), a spec written from the photos at a set detail level, the build, and a side-by-side check of the game shot against the photo with a scored checklist. Use when writing a landmark spec, building or reworking a model (landmarks.gd, models.gd, props.gd, map_builder facades), and when accepting one.
---


# Models from photos: the detail bar and the photo check

Photos, then a spec from them, then the build, then a side-by-side check. Detail: `reference.md`, same section numbers.

## Gates every build and refit passes (moved from CLAUDE.md, 2026-12-10)

- Before the PR, run `tools/turntable.sh KEY` for every site built or changed. Look at the sheet (`shots/turntable_KEY/KEY_turntable.png`: all sides, lit, flat and silhouette, the top; a kept skin shows its LoD2 building) and say in the PR what it showed. City shots come after it, not instead of it. The "model done" reply to F opens with the sheet itself (attached, or on the lane's turntable page), never only its path.
- A building on a driven street also goes through `docs/design/street-level-checklist.md`: its doors against the drawn pavement, its neighbours, and a drive past it in Behind and Inside.
- Then `tools/closeups.sh KEY`: the facade sheet shows windows, balconies and colours at the driving camera's zoom. A new building follows `docs/design/facade-kit.md` section 9 (lean kit parts, the real bay rhythm, three colours). Its PR shows that sheet too.
- Shape first, from the 3D view, every build and every refit. The spec's Massing section holds the `3D check` line and the volumes table (`tools/massing_parts.py` for the map side, 3D Tiles top and orbit views for the rest: storeys, setbacks, roof, which parts in the zone are a neighbour's). `tools/check_spec.py` fails without it (rule S5). Look at `tools/refs_compare.py KEY` before any facade work. The PR repeats the table with our own top render.
- **3D Tiles: render what the work needs, reuse what is saved** (F, 2026-12-23: he pays for them, so a full quota is no reason to skip a view). Look for a saved view first (`refs/`, and the reel places' `real-view/`, see skill `place-match`), then one run of `tools/tiles3d/render.mjs` per place with every angle you need. If a run is refused, say so in the thread; then shape comes from `tools/massing_parts.py`, the city's aerial photo and street photos. If the `3D check` line can't be filled honestly, the build waits; never write one for a view nobody looked at.
- Night: the spec's Night section (`check_spec.py` rule S6) names the night photo, the family, the profile and the light elements. The PR shows the facade sheet's dusk and night rows.
- **One build, one dedicated run, even inside another task** (2026-12-11, Kruczkowskiego houses: two inline Claude passes rejected, then one dedicated Gemini run accepted from the same kind of photos). A reel, area or fix thread that must change a building's look does not hand-edit it between its other items: it gathers the pack (section 1), writes the builder brief from the template (reference.md §6e) and gives the build to one run whose only goal is that model (`object-modeler`, or a fresh Opus run; Gemini only after F rejects a Claude version). Every gate here applies to it.
- **Gemini (`agy`) runs on the Mac** (F 2026-12-19): agy is signed in there; a cloud container has no login and asks for a sign-in each run. A Gemini modelling run is started on the Mac (Remote Control session or the thread's device), never in a cloud container, until a reusable login exists in the cloud environment.
- **A model for a reel is a game model** (F, 2026-12-18). It is built in its owner thread from start to finish by these gates, merged to main, and only then filmed (`docs/WORKFLOW.md` "Reels: model the place first, then shoot"). There are no film-only versions. The scope is what the reel's shots show: the hero building in full, and neighbours where the scout still shows them wrong.
- **Pin identity before the pack** (F, 2026-12-18, the Ujazdowskie 47 vs Pod Gigantami mix-up). The first line of the spec, and the first reply to the asking thread, gives the real address, the game x,z of the footprint, the side of the street and the direction it faces, and a street photo showing the house number or sign. A name from a song, a chat or a map label is not an identity. When F's photo and the record disagree (colour, side, house), say so and ask before building.
- **No reuse by analogy.** Parts of another site (`_pwt_tower`, a neighbour's arcade) are used only where that side's photo shows the same element. "Same architect", "same bridge" or "same family" is not a reason. When the photo shows a window, lattice, parapet or gable the kit lacks, add the kit style (`facade_kit.gd`, documented in facade-kit.md) instead of the nearest one: a nearest style that looks different in the side-by-side is a fail.
- **Close up before the scene.** The builder iterates on `turntable.sh` and `closeups.sh` tiles placed beside each side's photo (one sheet per building, `build/<KEY>/sheet_*.png`) until every face matches. A reel or city frame at 90 m cannot show windows and never stands in for that sheet. A code review (Codex or other) is not a look review.
- Every side, a photo: fetch a street-level photo of every side a street or square sees before the brief. The spec's Facade section holds the sides table with the hero sides (`check_spec.py` rule S7). Briefs name sources and never describe a facade from memory. A reviewer who did not build it reads `tools/refs_compare.py KEY --sides` (sections 6c-6d).

## The steps (full text of each: the same number in reference.md; read only that section)

## 1. Reference photos (before any spec)

Order: facts (`Explore`), 3D Tiles started first in the background (`tools/tiles3d/render.mjs`), Street View (`tools/streetview_fetch.py`), then Mapillary, Panoramax, Commons, F's photos, a night photo, optional orthophoto. No spec line before 3D Tiles and Street View are back. Every side gets a street-level photo in `refs/KEY/photos/` before the spec (S7). Any internet photo is allowed as reference only, in gitignored `refs/`, never shipped. Google images stay local: never in a PR, post, attachment or the shared store. A pack is an `--area=R` orbit plus Street View from three standpoints plus F's photos. Store: `tools/refs_store.py pull|push SLUG`. Details: reference.md §1.

## 2. The spec (Opus, from the photos)

Self-contained, every value filled: Identity (3-5 features), Massing (volumes table and `3D check` line, S5; a refit never inherits old massing), Facade (sides table S7, `kit_rhythm` per front), Roof (from a top view), Colour (wall, accent, frames apart), Ground, Night and hours (S6), detail level and budget, Parts table (kit parts, never helpers). Path `docs/landmarks/specs/<slug>.md`; `tools/check_spec.py` gates it. Details: reference.md §2.

## 3. Detail levels

L1 silhouette, L2 articulation (every named landmark), L3 signature (hero landmarks). Budget by level (L2 about 3,000, L3 about 8,000 triangles) is a spec value, set in `BUDGET` in `check_mesh_quality.gd`, never raised to pass. Detail is merged triangles in the shared material; no new material, light or MultiMesh without a measured draw-call count.

## 4. The checks, in this order

1. Automatic (builder): mesh check, then `tools/verify.sh --quick` once before the PR. 2. The builder's own look in stages: massing (`refs_compare.py KEY`), facade, roof and details, night. 3. Per-side review (6c). 4. `art-director` (section 5). 5. At most two fix rounds, then the lane session re-specs or asks F. Details: reference.md §4.

## 5. The photo check (after the build)

Matched shots per photo, flat and silhouette shots, one `refs_compare.py` sheet (Google imagery: `refs/` only), the facade sheet beside Street View and night photos. The reviewer scores photos first, 1-5 on eight items; pass is every score at least 4 (L3) or 3 (L2), and a missing identity feature fails. Two builds: compare twice, order swapped. The user picks last. Each landmark keeps a log `docs/landmarks/<slug>.md`. Details: reference.md §5.

## 6. Who does what

Facts: `Explore` (Haiku). Tools, sheets, spec, street photos, city shots: the lane session (Opus). Build, mesh check, turntable: `object-modeler` (Sonnet). Per-side review: not the builder (`art-director` or a fresh run). Score: `art-director` for every L2 and L3 site. Final pick: the user. Times: reference.md §6.

- **6a. NIGHT paragraph** in every builder brief (build every light row the kit can make; run `closeups.sh` and `turntable.sh`). Text: reference.md §6a.
- **6b. A place that is not a landmark** is a place script (`extends "res://scripts/place.gd"`, `pour(...)`, a row in `Places.TABLE` with a triangle budget), never a site in `landmarks.gd`. Checked by `check_place_scripts.gd`.
- **6c. Per-side review**: `refs_compare.py KEY --sides` goes to a reviewer who did not build it; per side ask "What does the photo have that ours does not?". A missing defining feature on a hero side is a FAIL. The sheet stays in `refs/`. Details: reference.md §6c.
- **6d. SOURCES paragraph** in every builder brief: the brief names sources and never describes a facade; the builder's first output is a side-by-side inventory from the photos. Text: reference.md §6d.
- **6e. Builder brief template**: reference.md §6e. After F rejects a version, the next pass gets the brief with F's words added, never a quick fix.

## 7. Evals (planned, not run yet)

Details: reference.md §7.
