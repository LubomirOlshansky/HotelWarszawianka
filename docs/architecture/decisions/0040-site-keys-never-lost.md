# ADR-0040: A modelled site key never leaves the code unless a record says why

- Status: proposed (lands with #1603)
- Date: 2026-12-14
- PRs: this PR
- Area: pipeline
- Owner: game/data/site_keys.txt (every site key ever committed), game/data/site_retired.json (key -> reason), game/tools/check_sites.gd (`_check_baseline`)
- Guards: verify step `sites` (check_sites: a baseline key that is gone and not retired fails; retired rows must have a reason and must not be live sites); check_house_types (keep_look houses keep their R4 type and bake colour, with a negative control)

## Context
F (2026-12-14): modelled houses must not get lost or overwritten by work in other threads. The
14 Dec audit (docs/changes, /lost-looks) replayed 30 daily snapshots of `export_sites.gd --list`
and found no modelled site lost between 14 Nov and 13 Dec; 263 gone keys were replaced by a
later model of the same house and four were removed on purpose, but only the audit's hand work
told them apart. The one real loss, Smolna 23, was a plain house repainted by a citywide palette
pass (#1085), not a site.

## Decision
- `site_keys.txt` is the baseline: one site key per line, sorted, only ever growing. A PR that
  removes or renames a site key must add the key to `site_retired.json` with the reason
  ("replaced by KEY", or "removed, F said so in PR N"). Otherwise `check_sites` fails.
- New keys do not fail the check (parallel PRs would conflict on one file); it prints a note, and
  `check_sites.gd -- --baseline-add` appends them. The PR that adds a site runs it; the daily review
  runs it for the rest.
- A citywide recolour, retype or house-style pass must name the houses F pinned
  (`keep_look`, tools/house_zones.py KEEP_LOOK) and the modelled sites in the area, and show
  before/after shots of them in its PR. Pinned houses are protected by `keep_look`, modelled ones
  by the baseline; a plain house F likes is pinned the day F says so.

## Consequences
- Renaming a site key costs one line in `site_retired.json`.
- A lost look of a site that keeps its key (a worse remodel) is still a review job.

## Revisit when
Site keys stop being the unit of a model (for instance a data-driven site registry replaces
landmarks.gd's list).

## History
- 2026-12-14: written with the baseline (from the lost-looks audit).
