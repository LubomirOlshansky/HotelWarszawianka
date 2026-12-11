- Kebab orders are shorter (about 1.5 to 2.5 minutes, never the old 3-4 km slogs) and both kebab orders and ŁUBER rides now pick doors you reach through the best-built streets.

## Backlog
- note (audit #1497): pay and heat follow the road length already, so the longer legs need no rebalance: the fare is 12 zł + 1.5 zł per 100 m, the tip scales with road too, and the heat's fair time is 25 s + road / 8 m/s. The grid build (~70-110 ms on the Mac) runs once in `_build_side_jobs`, between loading-bar marks 0.53 and 0.66, behind the bar; the per-offer pick (~12 ms on the Mac) is measured on phones in row 21zzjobpick1.
- fixed: kebab orders up to 3.6 km across the river through unmodelled streets (F 2026-12-10)
- fixed (Codex Sol review of the discover-jobs stack): `--kebab=N` and `--first10` could start an order at a closed stand (the order start now refuses one, check_job_play P); a broken stands-file row now warns and is skipped; a ŁUBER drop-off the lane graph can't reach no longer wins the ranked pool and drops the whole offer; słoiki keep their first-fit pick (the discover rule is only kebab and ŁUBER); no graph leaves the score off.
