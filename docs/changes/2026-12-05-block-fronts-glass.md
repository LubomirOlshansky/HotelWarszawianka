- Kamienica Johna and Kamienica Prażmowskich by Zygmunt's Column are rebuilt whole: Johna's mansard with its row of dormers over the square, Prażmowskich's steep tiled roofs round the courtyard, and both roofs now meet their walls cleanly.
- Old modelled houses across the city no longer show two window grids on top of each other: their own window frames now hold real glass that lights up at night.

## Backlog
- fixed: F's Plac Zamkowy night shot (5 Dec): fronts "badly overlaid" and a hole by the roof on the houses by the column. Cause: street-block models' windows are frames without glass, so their facade walls also took the building shader's window grid, out of step; one block (30302033) had been listed by hand. tools/block_eaves.py now finds every model wall whose own frames cover it (75 blocks, about 18,700 panes), marks it plain and puts a lit pane in each frame (game/data/street_blocks/panes.json); verify step blockeaves fails when stale.
- found: kept LoD2 roofs on street blocks are lifted to the lowest wall top (_lift_block_roof), so a model's taller attic walls poke through the roof and the Krakowskie roof dress can drop dormers past the eave. Johna and Prażmowskich are rebuilt whole; the other kept-roof blocks need a roof-integrity check (fronts-skill lane).
- found: walls whose model frames cover less than 15 % of the wall keep the shader's grid (a tower's end wall, 32792751's long fronts): their frames still sit over the shader's windows.

## Roadmap
- added: "Street-block fronts: glass in every modelled window, no double grids (75 blocks done, the rest with the fronts pipeline)"
