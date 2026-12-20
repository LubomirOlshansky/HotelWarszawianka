- 3D padel: menu and match letters are sharp on phones, and you choose Club, Tour or Elite before story and walk-in matches; the game remembers your pick.
- 3D padel: full matches show sets on the scoreboard, and story matches call the golden point instead of "deuce".
- Circle Back: the trays and wet-floor signs the other riders use are now visible, and floor 38's buttons stay clear of the phone's screen edges.

## Backlog
- fixed: every 3D padel story match was played on the easiest level with no way to change it; the first-time lesson also reset the level (Astra review PA1). Guard: check_padel_door plays a real story start through the picker and expects the chosen level, kept for the next visit and through the lesson.
- fixed: 3D padel menus and HUD were drawn at a third of the phone's size and stretched, so letters looked soft and square (PL01, PL02). Godot 4.7 scale-aware oversampling on the menu root and explicit oversampling on every HUD text draw. Guard: check_padel3d_menus at a forced 3x scale.
- fixed: 1v1 training changed the competitive level streak (PA8); full matches hid sets (PL04); story said "deuce" at 40-40 in a golden-point game (PA12); team names squeezed (PL03).
- fixed: Circle Back's trays and hazards were never drawn though the bots use them (CB01); the HUD target marker compared an id with a slot (CB02); the drift charge's second cell never filled (CB03); the after-hours trial and leaderboard buttons lost their hit areas (CB04); floor 38 ignored the safe area (CB05); the stunt toast showed on a crash (CB06). Guards: check_chair3d_flow, check_chair3d_sim.
- found: padel AI misreads, partner coverage and glass play (Astra PA2-PA7, round 2); padel grain texture rebuilt 2-3 times per visit and leaves without mipmaps (PL05, PL08, round 3). Plans in /mnt/project-files/codex/2026-12-20-minigames3d/.
