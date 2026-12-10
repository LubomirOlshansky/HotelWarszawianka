- Warsaw's Christmas tree stands on Plac Zamkowy: a 27 m spruce on a lit stage in front of the Clock Tower, blue light strings, big white drop baubles and a gold star. When you first come near it after dusk, its lights switch on from the foot up to the star. A gold-lit basilisk with a red crest and wide wings stands beside it.

## Backlog
- fixed: nothing; new content from F's reels and photos of the 2026 tree (refs kept in the gitignored refs folder; the 2024 street-decoration reel was left out because it is last year's).
- found: the game has no season or date system (only the `tree_season` leaf colour global), and the Jarmark and Wiecha Christmas lights are always on, so the tree and the basilisk are always shown; the question is parked (docs/questions/2026-12-05-choinka-season.md).
- found: the street light garlands over Plac Zamkowy's streets, the green-glass chandeliers on Krakowskie Przedmieście and the cyan light arches at the square's south-west are not built; Santa's sleigh with the flying boars and a tree-lighting crowd scene are asked for and left for follow-ups.
- decision: the zamkowy site budget went 2,900 to 8,300 triangles (7,905 measured); +0 draw calls, the tree and basilisk are part of the city surface. Owner: landmarks/old_town.gd; the light-up animation is plac_zamkowy_life.gd with one new shader global `tree_light` read by building.gdshader's M_LAMP param 0.85.
- fixed: guard for the light-up (audit condition): `check_plac_zamkowy.gd` (verify `placzamkowy`) now runs the tree's ramp (rests lit, no start by day or from far, starts dark, passes through half-lit, ends fully lit, never reruns) and checks that building.gdshader still reads `tree_light` and project.godot still declares it; a deliberate break (ramp stuck at 0) fails it.
- decision: add-ons check: Beehave / Dialogue Manager not used, because nothing decides anything (a timed ramp of one shader value).

## Roadmap
- added: "Plac Zamkowy at Christmas: the street garlands, the glass chandeliers, Santa's sleigh with the boars, the tree-lighting crowd" (follow-ups to the tree).
