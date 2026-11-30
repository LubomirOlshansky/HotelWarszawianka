## Backlog
- fixed: the dusk row of every facade sheet was not the game's dusk: a fixed look started without --clock= pinned the Evening shares (offices 30 %, homes 55 %) for the Dusk and Dawn looks too; a fixed Dusk look now pins the game's dusk (NightLook DUSK: offices 60 %, homes 35 %) and a fixed Dawn look the dawn, Night and Day keep the Evening (night system audit PR 4). Only test runs see it (--time=dusk or --time=dawn, sheets, clips, eggs and photo spots that start in a fixed look): a normal launch runs the game clock
- fixed: tools/closeups.sh wrote the Dead of night as numbers (--night-share=0.125,0.0625,0.3), a copy every retune had to edit: its rows name their phase now (--night-phase=dusk, --night-phase=dead, NightLook.NAMES), and check_night_sync rule c fails on a numeric --night-share= in tools/*.sh (night system audit PR 4)
- found: switching a fixed look by hand (N in a test run without the game clock) changes the night clock's phase at once while the look blends over 2 s (Dusk to Night drops the offices at the blend's start); test runs only (docs/architecture/night.md section 4)
- found: on atrium2 about nine in ten office panes are lit on the sheet's dusk row at the dusk work share of 0.60: the `office_rows` night profile deals its ranks by floor, so whole floors come on together and a front reads fuller than 60 %; for the visuals lane to judge on the next office tower's sheet (facade_kit.gd kit_night)

## Roadmap
- ticked: "Night lighting: one table of numbers and shared globals (PRs 2 to 4 of the night system audit)"
