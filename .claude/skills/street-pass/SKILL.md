---
name: street-pass
description: "Runs Operation Unslop on one street block of Around Warsaw (docs/design/operation-unslop.md): score the road surface, markings, lane splits, trees, props and barriers with tools/street_pass.py, classify every object and match it to a library model (tools/model_library.py), gather fresh evidence (Mapillary/Panoramax in the cloud, orthophoto on the Mac), fix, verify with before/after shots, and keep the street's record so. Use when asked to unslop, clean up, prettify or fix a street, its markings, lanes, trees, barriers or the buildings along it."
---

# Street pass: one street block at a time

The plan: docs/design/operation-unslop.md. It merges the earlier plans and does not replace them:
docs/design/roads-and-objects-plan.md (RS1-RS9 road shapes, the object budget, section 3a "log
everything, add only what earns its place") and docs/design/road-objects.md (verdicts, rules
B1-B15, collisions). One street block per thread and PR. The first street was Marszałkowska,
Rondo Dmowskiego to Świętokrzyska (`marszalkowska-centrum`, 70 → 83 on 2026-11-05).

## The pipeline at a glance (who does what, how long)

Quality comes from the gates (section 5), not from who types: every step below keeps its gate.
The coordinator picks the thread's model; only the main session spawns agents; a cheaper run that
fails its gate is fixed in the same thread; one that comes back with open questions sends them
to Opus (the task is not re-run a tier up).

| Step | Tool | Who |
| --- | --- | --- |
| 0-1 Claim, define, measure, baseline | streets.json, `street_pass.py --street=SLUG --write` | thread |
| 2 Evidence: photos, block probe | `--photos`, `--dump[=BLOCK]` | thread or `Explore` (Haiku) |
| 2 Orthophoto crops (Mac) | `overlay_ortho.py` | Sonnet |
| 2e Target image (optional, once per block) | Codex image from the block's shot | Sonnet runs, F may veto |
| 3 Audit: causes, verdicts, wanted models, look pass | reads the evidence, photos, shots | `street-unslopper` (Opus) |
| 4 Fix: bake rule / overrides and `--apply` / wanted model | `bake_roads.py`, `street_pass.py --apply --write`, `object-modeler` | Opus / Sonnet / Sonnet, Opus accepts |
| 5 Re-bake (Mac), checks, after shots | `bake_all.sh --roads`, `--spots=` | Sonnet runs, Opus judges a rising class |
| 6 The look, A/B calls | shot sheet, phone | Opus + F |

**Rounds, not tweaks.** A round is one defect list with `--at=X,Z` (flags), one batch of rule
changes, one bake, one shot run at the fixed cameras, one review. Iterate on the touched block
with `verify.sh --roads`; run `verify.sh --quick` and both city paths once at the end. One
thread per round: close it with a 15-line handoff note in the street's record. Every report
carries a time-per-step line. Details: reference.md.

Escalate Sonnet to Opus when a score class grows, a check fails twice, or a spec needs a choice
(a lane count, a verdict). Haiku never edits and never judges: it fetches, counts and tables.

## 0. Claim and define

Check open PRs and other threads for the same area; a place another thread models goes into the
street's `owned` list (listed, never scored or fixed by you). Add the street to
`docs/streets/streets.json`: frame (`o`, `s`, `t`), box, `street_t`, blocks, `owned`, `changed`
(places rebuilt after the data was drawn: a finding there is not fixed until a fresh photo shows
today's street) and `fresh_since` (older photos are history, not evidence).

## 1. Measure (cloud, seconds)

`python3 -I tools/street_pass.py --street=SLUG --write` (record and baseline) and
`python3 -I tools/model_library.py`. The record (`docs/streets/SLUG.json` and `.md`) holds the
score per block, the findings (L1-L4, T1, P1, O1), every object within 3 m of a lane with its
rule, verdict and model, and the history.

## 2. Evidence: one pack, newest first

- `street_pass.py --street=SLUG --photos` writes `docs/streets/SLUG-photos.md` (newest
  Mapillary and Panoramax photos per block side and CHECK object, with id, date, fresh yes/no)
  and prints the spots with no fresh photo (ask F for those). Fetch images only for rows you
  will look at: `street_photos.py X Z --r=25 --max=3 --slug=road-SLUG-<spot>`.
- `street_pass.py --street=SLUG --dump=B` prints ways, lines, zebras, objects with verdict and
  model, and findings with causes. Never load centrum.json by hand to find these.
- Orthophoto crops on the Mac (`tools/overlay_ortho.py`): the flight date is unknown, so say so
  and treat any `changed` zone as newer. Mapillary detections are 10-20 m off: evidence only.
- Google Street View is allowed as reference (F 2026-11-26). Nothing from a photo is traced or
  shipped.

## 2d-2e. Look pass, flags, target image

Every pass ends its evidence step with a look: the `--spots` shots next to fresh photos, by the
six classes in the agent file. Each item becomes a **flag** in streets.json (check F1). A target
image (optional, once per block, `refs/SLUG/target-BLOCK.png`) is a target, never evidence; a
built item no fact supports is a **guess**, tagged template-default. Recipes: reference.md.

## 3. Classify and match

Every object gets a verdict (KEEP, RETEXTURE, REPLACE, SOFTEN, REMOVE, CHECK, A/B) and a model
id from `docs/models/library.json`. Reuse a model before asking for a new one; when none fits
the id is a **wanted** model (`WANTED` in tools/model_library.py), built once by
`object-modeler` from a spec from photos. Hand calls go into the street's `decisions`; a call
made by hand twice becomes a rule in `classify()`. Signs, poles, junction boxes, cones and CCTV
are logged, never placed. A/B feel calls go to F on the phone.

## 3b. Wall sweeps: a line's type by id

A fence or wall whose `ty` the photos show to be wrong gets a TYPE decision in `decisions`, only
on a photo you looked at; no `looks` row fits: stop and ask. Then `street_pass.py --apply`, raise
`VERSION` in tools/object_types.py, `object_types.py apply`, `--check` and the map chain.
Full recipe: reference.md.

## 4. Fix, in this order

The cause map (L1 lane step, L2 loose line, L3 line on kerb, L4 line through zebra, T1 tree on
road, P1 prop on road, O1 solid near lane; cause and fix per check) is printed by `--dump` and by
a failing `--check`; the table is in reference.md.

1. **Lanes and markings**: fix at the source (a bake rule) when the cause is a rule, by a
   street override when the cause is outdated OSM. Never hand-edit centrum.json without a
   script that re-applies it after a re-bake.
2. **Trees and props on the drawn road**: a real median tree means the road surface is wrong.
3. **Objects**: verdicts by stable id; `street_pass.py --apply` writes game/data/road_objects.json.
4. **Buildings along the street**: landmarks the photo way, ordinary fronts by kit read from
   fresh photos, the rest keeps the data baseline.

**Batch the rule changes; one bake per batch.** A bake rule ships with its check change and a
tiny test in the same commit.

## 5. Re-bake, shots, gates

Before the PR: `docs/design/street-level-checklist.md`, rows 1 and 4 to 10. This pass owns lane to kerb.

Re-bake on the Mac: `zsh tools/bake_all.sh --roads` when only road or marking rules changed,
the full chain for new raw input. Bakes write only inside the worktree.

Shots, one run for all cameras: the cameras are fixed per street (`cameras` in streets.json);
`street_pass.py --street=SLUG --spots` prints the argument, so before and after use the same
views (command in reference.md). Open every shot you report: a shot nobody looked at is not
evidence.

The gates (none is skipped to save time):
- `python3 -I tools/street_pass.py --check`: no class may grow on any street with a record. **A
  class that rises after a re-bake is a rule bug until shown otherwise.** Re-record with
  `--write` only on purpose and say why in the PR.
- `check_map_data.py` and `check_roads.py` after any re-bake; `model_library.py --check`.
- While iterating `zsh tools/verify.sh --roads`; once per round and before the PR `--quick` and
  the checklist. The map jobs on CI must be green.
- A finding in a `changed` zone, or read off a crop with an unknown flight date, is listed,
  never called fixed.
- `python3 -I tools/shot_sheet.py BEFORE AFTER` as the PR's one review sheet.

## 6. Record and report

`--write` again (stage: `baseline` → `evidence` → `fixed` → `accepted` when F says so; set
`stage` in streets.json). The PR shows the score before and after per block, the verdict counts,
the wanted models, the CHECK and A/B list for F, the no-fresh-photo spots, and the shot sheet.
Name the street in the PR's change note (the ROADMAP line it ticks).
