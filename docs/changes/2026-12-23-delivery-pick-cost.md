## Backlog
- fixed: `check_delivery` held a scored order pick under 25 ms on the clock, so a busy CI machine could fail pull requests that never touched it; it now compares the pick with plainer work timed beside it in the same run
- fixed: `chair3dclock` held a chair race tick under 1.5 ms on the clock and failed the build 23 rehearsal at 1.68 ms on a shared CI machine; it now measures the tick in yardsticks, a fixed piece of script timed between the ticks
- fixed: `padel3dsim` held the p99.9 step of a padel match under 4 ms on the clock and read 5.5 ms on a busy machine; it uses the same yardstick (`game/tools/yardstick.gd`)
