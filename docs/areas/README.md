# Area records: one truth map per place

Each file here is one place rebuilt by the area pass (skill `.claude/skills/area-pass/SKILL.md`):
what the real place is, layer by layer, what the game drew, and what each pull request changed.
The record is written before the build (step 4) and its "Done" section is filled at the end.

Records: [centralna.md](centralna.md) (pilot), [plac_pilsudskiego.md](plac_pilsudskiego.md), [deska.md](deska.md), [norblin.md](norblin.md),
[mlotek_carpark.md](mlotek_carpark.md), [bulwar_syrenka.md](bulwar_syrenka.md), [plac_krasinskich.md](plac_krasinskich.md), [plac3krzyzy.md](plac3krzyzy.md), [radoslawa.md](radoslawa.md),
[plac_defilad.md](plac_defilad.md).

## Template

```markdown
# PLACE: area truth map

Claim: what the area covers, centre X,Z and radius R in game metres, its edges. Thread and the
date F asked. Evidence (local only, never committed): refs/SLUG/... (3D Tiles top and orbits,
Street View panoramas, photos with dates). Cameras: the `--cams` line for before and after.

## What the game draws today, and why it reads wrong
- `tools/area_pass.py --at=X,Z --r=R --check` flags and what each one is.

## Truth by layer
**(a) Levels and stairs.** what each stair connects, its height.
**(b) Edges.** | edge (line index, id) | today | truth (photo, date) | verdict |
**(c) Surfaces and kerbs.** | surface | truth | colours |
**(d) Structures.** **(e) Furniture.** **(f) Life** (who is there at which hour).
**(g) Night** (what is lit).

## Build
PR by PR: what, owner (docs/architecture/extending.md), budget.

## Done
PRs, drive tests, benches, phone checks owed, F's words on the result.
```
