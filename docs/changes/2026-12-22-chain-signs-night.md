- At night the shop chains' signs keep their colours: BIEDRONIX is yellow again, not brown, and FROGS, MIDL, ROSOMAK and HEJ BEJBE no longer go dark. The cube sign no longer covers the end of a shop's name.

## Backlog
- fixed: V-3 (Opus second pass 2026-12-22, S2): the chain stores' sign faces, badges, lily pads and cubes were drawn with no glow, so at night BIEDRONIX's yellow went mud brown, FROGS' green near black and the white badge navy. They now use front_kit.gd SIGN_FACE, which chain_front.gdshader lights to 0.55 of its own colour. A word darker than its face (BIEDRONIX red on yellow) keeps its colour instead of glowing. Guard: check_chain_stores builds every chain's sign and fails if the face is not SIGN_FACE.
- fixed: V-4 (S3): the cube sign stood in front of the end of HEJ BEJBE on n3662130424. The word now leaves CUBE_ROOM free at that end on every front with a cube. Guard: check_chain_stores fails if a word reaches under the cube (8, 9 and 14 m fronts of all five chains).
- found: ROSOMAK n3690255690 stands behind a colonnade; from the driving camera only its cube sign shows, the sign box is hidden by the colonnade's slab.

## Roadmap
- added: "Chain store signs keep their colours at night"
