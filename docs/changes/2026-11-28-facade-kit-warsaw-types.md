## Backlog
- fixed: the lean facade kit had no parts for tenements, socialist realism, panel blocks, offices and shop floors (F, 2026-11-28: "we had a window base, should it grow?"): 14 parts of 2 to 24 triangles each (`kit_tenement_window`, `kit_french_balcony`, `kit_oriel`, `kit_gateway`, `kit_arcade`, `kit_lesenes`, `kit_joints`, `kit_stair_strip`, `kit_ribbon`, `kit_curtain`, `kit_shopfront`, `kit_canopy`, `kit_balcony_cells`, `kit_chimney`), no shader, material or draw-call change; the sampler shows them (4585 triangles, budget 5600)
- fixed: budgets were set after the build: `tools/facade_budget.py` counts a facade plan before it, `check_facade_kit` fails on a lean part without a cost, and the kit doc has an archetype table (which parts make which kind of building) and the planning steps
- found: the heaviest existing buildings by box windows could move to the lean parts (10 sites to measure first; each needs its before/after sheet); historic stone fronts keep their box parts
- found: the modern-flats builder (`_mf_site`) is the first archetype as data; the tenement, the socialist-realist block and the panel block could follow the same way when the first building of each kind is modelled

## Roadmap
- added: "Landmarks: facade kit covers Warsaw's building types (lean parts II), budgets counted from the plan"
