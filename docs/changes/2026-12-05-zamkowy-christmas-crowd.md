- Christmas evening on Plac Zamkowy: after dusk the square fills with a crowd in winter coats in front of the tree and a row of Santas by the stage; phones go up while the tree's lights climb to the star, and everyone cheers and hops when it lights. Over the castle, Santa flies round in his sleigh, pulled by four of our winged boars. At night the street trees along Krakowskie Przedmieście, Nowy Świat and the Old Town streets twinkle with strings of warm white lights.

## Backlog
- fixed: nothing; new content F asked for after the 2026 tree (PR #1374): Santa's sleigh with the flying dziki (modelled with Codex, the boar from the dzik reel's model), the tree-lighting crowd, from F's photos of the 4 Dec 2026 lighting (drone view: the square packed wall to wall, Santas at the stage).
- found: the green-glass chandeliers on Krakowskie Przedmieście's lamp posts were already built (map_builder `_kp_lamp_mesh`); they match this year's photo in shape (gold bead cone, two green drums).
- decision: owner plac_zamkowy_life.gd (the square's per-frame owner) with a helper zamkowy_christmas.gd; boar.gd (from the promo branch) joins main as the reusable dzik model, santa_sleigh.gd is the sleigh rig. Cost after dusk near the square: 3 MultiMeshes (crowd, phone arms, Santas) + 4 surfaces for the sleigh = 7 draws; per frame only the sleigh's pose, the crowd's transforms only for the 4.5 s cheer. Nothing by day, nothing beyond 190 m.
- decision: add-ons check: Beehave / Dialogue Manager not used, because nobody decides anything (a timed show keyed to the tree's ramp) and nothing is said.
- decision: the season question stays parked with the tree's (docs/questions/2026-12-05-choinka-season.md): the crowd and the sleigh follow whatever it decides.

- decision: the fairy lights are a flag on the tree's instance data (map_builder `_fairy_tree`, the Royal Route streets' reach) read by foliage.gdshader: +0 draw calls, a hash per lit tree pixel at night; prebuilt sectors need the usual re-bake to carry the flag.

## Roadmap
- ticks part of: "Plac Zamkowy at Christmas: the street garlands, the glass chandeliers, Santa's sleigh with the boars, the tree-lighting crowd" (the sleigh, the crowd, the tree garlands; chandeliers were already built).
