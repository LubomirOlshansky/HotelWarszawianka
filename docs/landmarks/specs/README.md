# Landmark specs

One file per landmark, `<slug>.md`, written from the reference photos (model-from-photos skill,
section 2). `tools/check_spec.py` checks each one (sections, level, triangle budget, parts
table); it is a `tools/verify.sh` step, so an open spec fails CI. Start from this skeleton and
delete nothing; headings may be `##` or `###`, numbered or not.

**Rule S5, the 3D shape check (F, 2026-11-28).** The Massing section compares the map with the 3D
view volume by volume: `python3 -I tools/massing_parts.py X0,Z0,X1,Z1` prints the map rows, the
3D top and orbit views (tools/tiles3d/render.mjs) fill the `3D view` and `verdict` cells
(`match`, `fixed: ...`, `differs: ...`, `not ours: ...`). Specs older than the rule are listed
in `tools/spec_massing_legacy.txt`; the list only shrinks, and a rebuild or refit takes its
spec off it in the same change (`check_spec.py --changed=REF` fails otherwise).

```
## 1. Identity
## 2. Massing                      <- "3D check: refs/SLUG/3dtiles/SLUG_top.png YYYY-MM-DD" and the
                                      volumes table | volume | map | 3D view | verdict | (rule S5)
## 3. Facade, base to top
## 4. Roof
## 5. Colour and material
## 6. Ground and night
## 7. Detail level and budget      <- "L3, triangle budget 6000"
## 8. Parts table                  <- | id | shape | size | position | material | feature |
```
