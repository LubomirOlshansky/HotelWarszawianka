---
name: model-from-photos
description: How Around Warsaw builds one building by hand so that it reads as the real one - a landmark, a famous place, a house on the first route, at a stop or a turn, or in a reel. Photos and the 3D view first (any source, reference only, kept in the gitignored refs/), a spec written from them, a closed build job, and a side-by-side check with a scored checklist. Use when writing a landmark spec, building or reworking a model (landmarks.gd, place scripts), and when accepting one. Ordinary houses along a street go through street-fronts.
---

# Models from photos

Photos, a spec from them, the build, a side-by-side check. Detail: `reference.md`, same section numbers; read only the section you are on.

**First ask whether this house needs a model at all.** `docs/design/street-rounds.md` sections 1 to 3: what the player sees from behind the car, the
cheaper means, and leave / type / model. A house by hand is the dearest way.

**See it without a bake.** `game/tools/front_stage.gd` draws named sites from behind the car, day and night, in about 25 s (skill `real-fronts`, step 4): use it for
today's state and for every try; bake when the model is right.

## Gates every model passes, new or refit

- **Identity pinned** (F, 2026-12-18). The spec's first line and the first reply give the address, game x,z, side of the street, facing, and a street
  photo with the house number or sign. A name from a song, a chat or a map label is not an identity. F's photo and the record disagree: ask before building.
- **Shape first, from the 3D view** (F, 2026-11-28). The spec's Massing holds the `3D check` line and the volumes table (rule S5), and the PR repeats the table with our
  own top render. This is for houses we model; an ordinary house dressed by a rule, a kit or data keeps its measured map shape (F, 2026-12-31). A check line for a view nobody looked at is
  never written: no view, and no honest line from the fallback in section 1, means the build waits. Exception: a building already built from photos where the tiles are outdated is not rebuilt.
- **A photo of every side** a street or square sees, before the brief (rule S7). A builder gets sources and measures, never a facade from memory.
- **Night**: the spec's Night section names the photo, family, profile and light elements (rule S6).
- **No reuse by analogy.** Another site's part only where this side's photo shows the same thing. What the kit lacks becomes a new kit style; the
  nearest one that looks different is a fail.
- **One build, one run** whose only goal is this model, also inside a reel, area or fix thread. No hand edits between other items.
- **Two looks, close and from the lane.** Close: `tools/turntable.sh KEY` (shape, roof, all sides), then `tools/closeups.sh KEY` (windows, colours, day to dead of
  night), each side beside its photo until it matches. From the lane, when a street passes it: Behind and Inside, both ways, day and night, with its neighbours
  (`docs/design/street-level-checklist.md`). A frame at 90 m or a code review replaces neither. The turntable opens the "model done" reply to F; both sheets go on the PR, which says what they showed.
- **A model for a reel is a game model** (F, 2026-12-18): built here, merged, then filmed. No film-only versions. Scope: what the shots show.

## 1. References

3D view first, in the background: `tools/tiles3d/render.mjs`, one run a place with every angle you need, saved views reused first (F, 2026-12-23: he pays, a full quota is
no reason to skip one). A refused run is said in the thread; then `tools/massing_parts.py`, the aerial photo and street photos. Street View (`tools/streetview_fetch.py`), Mapillary and
Panoramax (`tools/street_photos.py`), Commons, F's photos, a night photo. Any internet photo is allowed as reference, in `refs/` only. Store for the open ones:
`tools/refs_store.py pull|push SLUG`. Google's pictures are for Claude's eyes only (street-rounds.md section 5).

## 2. The spec (Opus)

`docs/landmarks/specs/<slug>.md`, self-contained, every value filled: Identity (3 to 5 features), Massing, Facade (sides table, `kit_rhythm` a front), Roof (from a top
view), Colour (wall, accent, frames apart), Ground, Night and hours, level and budget, Parts table. A refit never inherits the old massing. `tools/check_spec.py` gates it.

## 3. Detail levels

L1 silhouette, L2 articulation (named landmarks, about 3,000 triangles), L3 signature (hero landmarks, about 8,000). The budget is a spec value, in `BUDGET` in
`check_mesh_quality.gd`, never raised to pass. Spend it where it is seen: on a street face the ground floor and the first 10 m, then the roof and the one feature people name.
Detail is merged triangles in the shared material.

## 4. The checks, in this order

1. Automatic: mesh check, then `tools/verify.sh --quick` once before the PR. 2. The look in stages: massing (`refs_compare.py KEY`), ground floor and facade, roof, night.
3. Per-side review (6c). 4. `art-director` (section 5). 5. At most two fix rounds, then re-spec or ask F.

## 5. The photo check

The reviewer scores photos first, 1 to 5 on eight items; pass is at least 4 everywhere (L3) or 3 (L2), and a missing identity feature fails. Two builds: compare twice,
order swapped. F picks last. Log: `docs/landmarks/<slug>.md`.

## 6. Who does what

Facts: `Explore`. References, sheets, spec, renderer steps, acceptance: the thread (Opus). **Build: Codex** (F, 2026-12-26, for now; skill `codex`): Sol, Astra for a shape Sol failed;
the thread (Opus) when both failed; `object-modeler` when Codex has no limit left; Gemini when F asks. Gemini runs on the Mac, where `agy` is signed in (F, 2026-12-19). Review: never the builder.

- **6a. NIGHT** and **6d. SOURCES** paragraphs go into every builder brief; **6e** is the template. After F rejects a version, the next brief carries F's words.
- **6b.** Furniture, signs, people or a kiosk at one spot is a place script (`place.gd`, a row in `Places.TABLE`), never a site in `landmarks.gd`.
- **6c. Per-side review**: `refs_compare.py KEY --sides` to a Claude reviewer who did not build it: "What does the photo have that ours does not?" A missing defining
  feature on a hero side is a FAIL.
