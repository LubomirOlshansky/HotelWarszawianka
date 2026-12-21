- 3D padel: lighter and quicker on phones. Courts open faster, the Błonia crowd and the DESKA garden cost less, players wear the right colours again, and small text stays readable.

## Backlog
- fixed: every athlete rendered with the racket material (wrong GLB material ids); Kuba and Prezes get their story looks back (quiff, glasses). Guard: check_padel3d_athletes.
- fixed: sign SubViewports rendered every frame (10 to 0, now static textures from tools/make_padel3d_signs.py); grain texture and motion table rebuilt per match; leaves texture had no mips; the replay hid the wrong walls; the tally counted glass hits twice. Guard: check_padel3d_budget (draws, viewports, construction time, text minimums).
- found: warm construction DESKA 394 to 167 ms, PALETY 172 to 86 ms; crowd 116,860 to 90,708 triangles; practice CPU 606 to 175 µs a frame; play draws 141 (main 140) on High, cloud GL count, phone bench still owed.

## Decisions
- none: budgets and caches are padel's own scene, not a global-architecture choice.
