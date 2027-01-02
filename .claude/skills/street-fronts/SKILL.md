---
name: street-fronts
description: Makes ordinary Warsaw houses along driven streets (tenements, interwar and postwar blocks) good from behind the car - ground floors, shops, doors and walls by the cheapest means that reaches, and whole houses with fronts, balconies and roofs only where one is worth a model - and proves each front closed with check_fronts.gd. Use when asked for fronts, facades, shop fronts or ground floors on a street or area, to dress the new city, to work a street set, or when house fronts look laid on, gapped at the eaves or sticking out.
---

# Street fronts

**Start with `docs/design/street-rounds.md`**: what the player sees, the five means from cheap to dear, the plan from above with one word a house (leave, type, model), the
loop and its costs. A driven street that looks dull or generic is rebuilt from photos: skill `real-fronts` (F, 2027-01-02). Most other houses end at a rule, the wall drawing, or a row of ground-floor data. The steps below draw ordinary houses marked **model**, many at a
time; they need no landmark spec. A landmark, church, office or palace, or one house people know by name, goes to model-from-photos.

**Ground floors come first and come from the kit**: `docs/design/shopfronts.md` (`ground_kit.gd`, `shop_dress.gd`, `game/data/shopfronts.json`), as openings left
to right from a dated photo. On a house marked **type** nothing is modelled above 10 m.

Why whole houses are drawn this way: `docs/design/street-fronts.md`. Before the photos and again before the PR: `docs/design/street-level-checklist.md`.

**Hand or ordinary**: which shops and cafés earn handwork is the table "By hand or ordinary" in skill `real-fronts`. **Look before the bake** with
`game/tools/front_stage.gd` (the same skill, step 4).

## Rules

- A house is drawn **whole** by `_mf_site` (common.gd) from its `look`; never a slab over the map's
  LoD2 mass (that is what gaps at the eaves and stands off walls).
- Shape from the map parts; the look only dresses them. A house whose parts disagree with the 3D
  view (a tower on a block, a setback) gets `cuts`/`rest` from `tools/massing_parts.py --heights`.
- Only the street faces get kit parts (`fronts`); side and back faces stay the punched skin.
  Never kit windows on a skin wall (shader windows behind modelled ones = double fronts).
- Every set passes `check_fronts.gd` (verify steps `fronts1` through `fronts3`) before its PR. Never edit the check to
  pass a house; fix the look.
- Budgets come from the first build + 20 % (`front_set.py budget`) and are never raised to pass.
- On a slope `check_fronts.gd` can pass a buried door, because it builds on flat ground: checklist rows 2 and 3.
- Don't take a house another lane claims (`docs/fronts/claims.json`) or a site already built.

## Steps

1. `python3 -I tools/front_needs.py` (needs `export_sites.gd --zones`; it runs it) and pick the
   next street set from build/fronts/needs.md (or the plan from above).
2. `python3 -I tools/front_set.py init --set=NAME --rows=R1,R2`
3. `python3 -I tools/front_set.py roofs --set=NAME` (eave, ridge and open edges from LoD2: the
   measured roof shape; never build flat boxes where LoD2 is pitched), then
   `python3 -I tools/front_set.py photos --set=NAME` (one Street View per 25 m of wall; mind the
   ~300 a day cap shared by the project).
4. Read: `front_set.py brief --set=NAME`, look at each house's photos (contact sheets of 3-4
   images a house, small), and write `{id: {look keys..., "note": "what you saw"}}`:
   - colours `wall`, `frame`, `accent` (balcony fronts/rails), `roof` as #rrggbb;
   - `floor` (tenement 3.6, interwar 3.3, 1950s 3.0, 1960s+ 2.9), `ground` (shop floor height, 0
     for flats to the ground);
   - the bay rhythm: `unit` (relative widths of one repeat) and `unit_w` (metres it spans);
     count the windows across a measured wall (walls list in the brief);
   - `win` [half width, height, sill], `bars` (MULLION, TEE, CROSS...), `rail` (SCREEN for iron,
     SOLID for concrete/plate, GLASS);
   - `balc` (which bays of the unit carry balconies), `balc_from`;
   - `roof_shape: "mansard"` only where the photo shows one over the street front.
   Merge: `front_set.py read --set=NAME --looks=FILE`. A cheaper model may read; Opus accepts.
   Then `front_set.py old --set=NAME --write`: old LoD2 houses still drawn inside ours get their probe.
5. `godot --headless --path game --quit-after 60000 --script res://tools/check_fronts.gd -- --nosave --set=NAME > LOG`, then
   `front_set.py budget --set=NAME --log=LOG`, then the check again: `fronts: OK`.
6. `tools/closeups.sh sf_ID --rows=day,night` for the biggest houses; compare with the photo
   side by side; fix the look and repeat 5.
7. The checklist on the built street. Draw calls on the set's sector must not move.
8. PR: change note, phone check file, the contact sheet, the check line, the bench; audit GO.
